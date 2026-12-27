{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
  "slang": "glsl430",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6839;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _6839 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6839 = uv;\n    }\n    return _6839;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1642 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1649;\n    if (!_1642)\n    {\n        _1649 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1649 = _1642;\n    }\n    bool _1657;\n    if (!_1649)\n    {\n        _1657 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1657 = _1649;\n    }\n    bool _1664;\n    if (!_1657)\n    {\n        _1664 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1664 = _1657;\n    }\n    bool _1671;\n    if (!_1664)\n    {\n        _1671 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1681 = vec4(world_pos, 1.0);\n    float _1687 = dot(fa_mesh_fs_params[16], _1681);\n    if (!(_1687 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1709 = vec2(dot(fa_mesh_fs_params[14], _1681), dot(fa_mesh_fs_params[15], _1681)) / vec2(_1687);\n    int _1713 = int(fa_mesh_fs_params[18].x);\n    int _1717 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1717) + clamp(int(floor(((_1709.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1717 - 1)) * _1713)) + clamp(int(floor(((_1709.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1713 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1793 = fa_cluster_texel(param);\n    return ivec2(int(_1793.x), int(_1793.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6129 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6132 = fwidth(_6129);\n    bool _6135 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6142;\n    if (!_6135)\n    {\n        _6142 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6142 = _6135;\n    }\n    if (_6142)\n    {\n        fa_rt_slope = min(1.5 * _6132, 0.100000001490116119384765625 * _6129);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6157 = fa_cluster_lookup(param);\n    fa_cl_slot = _6157.x;\n    fa_cl_local = _6157.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6416;\n    if (info.x < 0.0)\n    {\n        _6416 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6416 = info.x;\n    }\n    int _6427 = int(_6416);\n    int param = _6427 + (level >> 1);\n    vec4 _6434 = fa_vt_texel(param);\n    vec2 _6439;\n    if ((level & 1) == 0)\n    {\n        _6439 = _6434.xy;\n    }\n    else\n    {\n        _6439 = _6434.zw;\n    }\n    vec2 _6457 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6460 = fract(uv);\n    vec2 _6474 = min(floor((_6460 * _6457) * vec2(0.0078125)), ceil(_6457 * vec2(0.0078125)) - vec2(1.0));\n    int _6490 = (int(_6439.x) + (int(_6474.y) * int(_6439.y))) + int(_6474.x);\n    int param_1 = (_6427 + 8) + (_6490 >> 2);\n    vec4 _6498 = fa_vt_texel(param_1);\n    int _6501 = _6490 & 3;\n    float _6505;\n    if (_6501 == 0)\n    {\n        _6505 = _6498.x;\n    }\n    else\n    {\n        float _6513;\n        if (_6501 == 1)\n        {\n            _6513 = _6498.y;\n        }\n        else\n        {\n            float _6521;\n            if (_6501 == 2)\n            {\n                _6521 = _6498.z;\n            }\n            else\n            {\n                _6521 = _6498.w;\n            }\n            _6513 = _6521;\n        }\n        _6505 = _6513;\n    }\n    float _6535 = max(_6505 - 1.0, 0.0);\n    float _6540 = floor(_6535 * 0.000244140625);\n    float _6545 = _6535 - (_6540 * 4096.0);\n    float _6549 = floor(_6545 * 0.015625);\n    vec2 _6565 = max(floor(info.yz * exp2(-_6540)), vec2(1.0));\n    return vec4((((vec2(_6545 - (_6549 * 64.0), _6549) * 136.0) + vec2(4.0)) + clamp((_6460 * _6565) - (min(floor(_6474 * exp2(float(level) - _6540)), ceil(_6565 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6565 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _6618 = dx * info.yz;\n    vec2 _6623 = dy * info.yz;\n    float _6627 = dot(_6618, _6618);\n    float _6631 = dot(_6623, _6623);\n    float _6652 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6661 = clamp((0.5 * log2(max(max(min(_6627, _6631), max(_6627, _6631) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _6652);\n    float _6664 = floor(_6661);\n    weight = _6661 - _6664;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_6664);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_6664 + 1.0, _6652));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _6691 = dx * tap.zw;\n    vec2 _6696 = dy * tap.zw;\n    float _6704 = max(length(_6691), length(_6696)) * side;\n    float _6708;\n    if (_6704 > 4.0)\n    {\n        _6708 = 4.0 / _6704;\n    }\n    else\n    {\n        _6708 = 1.0;\n    }\n    return vec4(_6691 * _6708, _6696 * _6708);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _6750 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _6756 = min(_6750, vec2(128.0) - _6750);\n    vec3 _6770 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _6778 = bvec3(min(_6756.x, _6756.y) < 2.0);\n    return vec4(vec3(_6778.x ? vec3(0.0).x : _6770.x, _6778.y ? vec3(0.0).y : _6770.y, _6778.z ? vec3(0.0).z : _6770.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6823 = fa_linear_to_srgb(param);\n        c = _6823;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6831 = fa_srgb_to_linear(param_1);\n            c = _6831;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _512;\n    if (i.front_facing)\n    {\n        _512 = i.world_normal;\n    }\n    else\n    {\n        _512 = -i.world_normal;\n    }\n    vec3 _536 = normalize(i.world_tangent.xyz - (_512 * dot(_512, i.world_tangent.xyz)));\n    vec3 _563 = normalize(((_536 * m.x) + ((cross(_512, _536) * i.world_tangent.w) * m.y)) + (_512 * m.z));\n    vec3 _566;\n    if (i.front_facing)\n    {\n        _566 = _563;\n    }\n    else\n    {\n        _566 = -_563;\n    }\n    return _566;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _6968 = dFdx(i.uv);\n    vec2 _6972 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _6968;\n        vec2 param_3 = _6972;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _6968;\n        vec2 param_9 = _6972;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7012 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _6968;\n        vec2 param_13 = _6972;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7023 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7012.xy, _7012.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7023.xy, _7023.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7082 = fa_tex_fix(param_21, param_22);\n    vec4 _11648 = base_t;\n    _11648.x = _7082.x;\n    _11648.y = _7082.y;\n    _11648.z = _7082.z;\n    base_t = _11648;\n    vec4 _7096 = (_11648 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11373 = i.world_normal;\n    vec2 _11396 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7116 = dFdx(i.uv);\n        vec2 _7120 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7116;\n            vec2 param_26 = _7120;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7116;\n            vec2 param_32 = _7120;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7159 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7116;\n            vec2 param_36 = _7120;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7170 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7159.xy, _7159.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7170.xy, _7170.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7229 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7229 * 2.0) - vec3(1.0);\n        bool _7236 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7243;\n        if (_7236)\n        {\n            _7243 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7243 = _7236;\n        }\n        if (_7243)\n        {\n            _11396 = m.xy;\n        }\n        else\n        {\n            vec3 _7252 = m;\n            vec2 _7254 = _7252.xy * fa_mesh_fs_params[6].x;\n            vec3 _11657 = _7252;\n            _11657.x = _7254.x;\n            _11657.y = _7254.y;\n            m = _11657;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _11657;\n            _11373 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7268 = dFdx(i.uv);\n    vec2 _7272 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7268;\n        vec2 param_51 = _7272;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7268;\n        vec2 param_57 = _7272;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7311 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7268;\n        vec2 param_61 = _7272;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7322 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7311.xy, _7311.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7322.xy, _7322.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7380 = fa_tex_fix(param_69, param_70);\n    vec4 _11661 = mrt;\n    _11661.x = _7380.x;\n    _11661.y = _7380.y;\n    _11661.z = _7380.z;\n    mrt = _11661;\n    vec2 _7404 = dFdx(i.uv);\n    vec2 _7408 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7404;\n        vec2 param_74 = _7408;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7404;\n        vec2 param_80 = _7408;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7447 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7404;\n        vec2 param_84 = _7408;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7458 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7447.xy, _7447.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7458.xy, _7458.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7517 = fa_tex_fix(param_92, param_93);\n    vec2 _7529 = dFdx(i.uv);\n    vec2 _7533 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7529;\n        vec2 param_97 = _7533;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7529;\n        vec2 param_103 = _7533;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _7572 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7529;\n        vec2 param_107 = _7533;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _7583 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7572.xy, _7572.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7583.xy, _7583.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _7647 = fa_tex_fix(param_115, param_116);\n    float _11378 = fa_mesh_fs_params[20].x;\n    float _11379 = fa_mesh_fs_params[20].y;\n    float _11382 = fa_mesh_fs_params[20].z;\n    float _11381 = fa_mesh_fs_params[21].w;\n    float _11384 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11378 *= _7517.y;\n            _11379 *= _7517.z;\n            _11381 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11382 *= mrt.x;\n            _11384 *= mrt.w;\n        }\n    }\n    return Surface(_7096.xyz, _7096.w, _11373, clamp(fa_mesh_fs_params[5].x * _7380.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7380.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7517.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7647), _11378, _11379, fa_mesh_fs_params[21].xyz, _11381, _11382, fa_mesh_fs_params[20].w, _11384, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _11396);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1873 = rect.zw - rect.xy;\n    vec2 _1877 = _1873 * atlas;\n    vec2 _1881 = ddx * _1877;\n    vec2 _1885 = ddy * _1877;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1873), clamp(0.5 * log2(max(max(dot(_1881, _1881), dot(_1885, _1885)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1918 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1925;\n    if (!_1918)\n    {\n        _1925 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1925 = _1918;\n    }\n    if (_1925)\n    {\n        return;\n    }\n    vec3 _1931 = dFdx(world_pos);\n    vec3 _1934 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1938 = fa_cluster_texel(param);\n    int _1942 = int(_1938.w);\n    if (_1942 < 1)\n    {\n        return;\n    }\n    int _1952 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1952;\n    vec4 _1956 = fa_light_texel(param_1);\n    vec2 _1959 = _1956.yz;\n    int _1963 = int(_1956.w);\n    int param_2 = _1952 + 1;\n    vec4 _1968 = fa_light_texel(param_2);\n    float _1969 = _1968.x;\n    int _1975 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1979 = int(_1938.z);\n    vec3 _2244;\n    for (int k = 0; k < _1942; k++)\n    {\n        int _1992 = _1979 + k;\n        int param_3 = _1963 + (_1992 >> 2);\n        int _2009 = (_1952 + 2) + (int(fa_light_texel(param_3)[_1992 & 3]) * 7);\n        int param_4 = _2009 + 6;\n        vec4 _2014 = fa_light_texel(param_4);\n        if (((int(_2014.w + 0.5) >> _1975) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2009;\n        vec4 _2029 = fa_light_texel(param_5);\n        int param_6 = _2009 + 1;\n        vec4 _2034 = fa_light_texel(param_6);\n        int param_7 = _2009 + 2;\n        vec4 _2039 = fa_light_texel(param_7);\n        vec3 _2042 = _2029.xyz;\n        float _2047 = dot(_2042, world_pos) + _2029.w;\n        vec3 _2049 = _2034.xyz;\n        float _2054 = dot(_2049, world_pos) + _2034.w;\n        vec3 _2056 = _2039.xyz;\n        float _2061 = dot(_2056, world_pos) + _2039.w;\n        bool _2066 = abs(_2047) > 0.5;\n        bool _2074;\n        if (!_2066)\n        {\n            _2074 = abs(_2054) > 0.5;\n        }\n        else\n        {\n            _2074 = _2066;\n        }\n        bool _2082;\n        if (!_2074)\n        {\n            _2082 = abs(_2061) > 0.5;\n        }\n        else\n        {\n            _2082 = _2074;\n        }\n        if (_2082)\n        {\n            continue;\n        }\n        float _2097 = clamp(dot(geo_normal, normalize(_2056)) * _2014.z, 0.0, 1.0);\n        if (_2097 <= 0.0)\n        {\n            continue;\n        }\n        float _2117 = (clamp((0.5 - abs(_2061)) * 10.0, 0.0, 1.0) * _2097) * _2014.x;\n        vec2 _2125 = vec2(_2047 + 0.5, 0.5 - _2054);\n        vec2 _2135 = vec2(dot(_2042, _1931), dot(_2049, _1931));\n        vec2 _2145 = vec2(dot(_2042, _1934), dot(_2049, _1934));\n        int param_8 = _2009 + 5;\n        vec4 _2150 = fa_light_texel(param_8);\n        int param_9 = _2009 + 3;\n        vec4 _2155 = fa_light_texel(param_9);\n        int param_10 = _2009 + 4;\n        vec4 _2160 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2150.xyz;\n        bool _2170 = _2155.z > _2155.x;\n        if (_2170)\n        {\n            vec4 param_11 = _2155;\n            vec2 param_12 = _2125;\n            vec2 param_13 = _1959;\n            vec2 param_14 = _2135;\n            vec2 param_15 = _2145;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1969 > 0.5) && (_1969 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2196 = fa_dc_to_linear(param_16);\n                vec4 _11474 = tx;\n                _11474.x = _2196.x;\n                _11474.y = _2196.y;\n                _11474.z = _2196.z;\n                tx = _11474;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2117 * tex_a) * _2150.w, 0.0, 1.0)));\n        if (_2160.z > _2160.x)\n        {\n            vec4 param_17 = _2160;\n            vec2 param_18 = _2125;\n            vec2 param_19 = _1959;\n            vec2 param_20 = _2135;\n            vec2 param_21 = _2145;\n            vec4 _2240 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1969 > 1.5)\n            {\n                vec3 param_22 = _2240.xyz;\n                vec3 _2250 = fa_dc_to_srgb(param_22);\n                _2244 = _2250;\n            }\n            else\n            {\n                _2244 = _2240.xyz;\n            }\n            vec3 _2259 = (_2244 * 2.0) - vec3(1.0);\n            vec2 _2264 = _2259.xy * _2014.y;\n            vec3 _2286 = (normalize(_2042) * _2264.x) + (normalize(_2049) * _2264.y);\n            vec3 _2289 = normalize(normal);\n            normal = normalize(mix(_2289, normalize((_2289 * max(_2259.z, 0.0500000007450580596923828125)) + (_2286 - (_2289 * dot(_2289, _2286)))), vec3(clamp(_2117 * (_2170 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _7982 = ix < org.x;\n    bool _7991;\n    if (!_7982)\n    {\n        _7991 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7991 = _7982;\n    }\n    bool _7999;\n    if (!_7991)\n    {\n        _7999 = iz < org.y;\n    }\n    else\n    {\n        _7999 = _7991;\n    }\n    bool _8008;\n    if (!_7999)\n    {\n        _8008 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8008 = _7999;\n    }\n    if (_8008)\n    {\n        return 0.0;\n    }\n    int _8018 = ((ix & 31) * 32) + (iz & 31);\n    int _8023 = base + (_8018 >> 2);\n    vec4 _8034 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8023 & 1023, _8023 >> 10), 0);\n    int _8037 = _8018 & 3;\n    float _8041;\n    if (_8037 == 0)\n    {\n        _8041 = _8034.x;\n    }\n    else\n    {\n        float _8049;\n        if (_8037 == 1)\n        {\n            _8049 = _8034.y;\n        }\n        else\n        {\n            float _8057;\n            if (_8037 == 2)\n            {\n                _8057 = _8034.z;\n            }\n            else\n            {\n                _8057 = _8034.w;\n            }\n            _8049 = _8057;\n        }\n        _8041 = _8049;\n    }\n    return float(y < (_8041 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8087 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8092 = _8087.xz - vec2(0.5);\n    vec2 _8095 = floor(_8092);\n    vec2 _8099 = _8092 - _8095;\n    int _8103 = int(_8095.x);\n    int _8107 = int(_8095.y);\n    int _8111 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8119 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8103;\n    int param_1 = _8107;\n    float _8127 = _8087.y;\n    float param_2 = _8127;\n    int param_3 = _8111;\n    ivec2 param_4 = _8119;\n    int _8135 = _8103 + 1;\n    int param_5 = _8135;\n    int param_6 = _8107;\n    float param_7 = _8127;\n    int param_8 = _8111;\n    ivec2 param_9 = _8119;\n    int _8149 = _8107 + 1;\n    int param_10 = _8103;\n    int param_11 = _8149;\n    float param_12 = _8127;\n    int param_13 = _8111;\n    ivec2 param_14 = _8119;\n    int param_15 = _8135;\n    int param_16 = _8149;\n    float param_17 = _8127;\n    int param_18 = _8111;\n    ivec2 param_19 = _8119;\n    float _8179 = _8099.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8179), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8179), _8099.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7769 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7779 = _7769 + vec3(dot(_7769, _7769.yzx + vec3(33.3300018310546875)));\n    return fract((_7779.x + _7779.y) * _7779.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _7793 = floor(p);\n    vec2 _7796 = fract(p);\n    vec2 _7804 = (_7796 * _7796) * (vec2(3.0) - (_7796 * 2.0));\n    vec2 _7809 = mod(_7793, vec2(period));\n    vec2 _7816 = mod(_7793 + vec2(1.0), vec2(period));\n    vec2 param = _7809;\n    vec2 param_1 = vec2(_7816.x, _7809.y);\n    float _7828 = _7804.x;\n    vec2 param_2 = vec2(_7809.x, _7816.y);\n    vec2 param_3 = _7816;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7828), mix(fa_hash21(param_2), fa_hash21(param_3), _7828), _7804.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _7871 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7871 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _7879 = xz * 3.0;\n    vec2 _7885 = mod(floor(_7879), vec2(3840.0));\n    vec2 param = _7885 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _7903 = fract(_7879) - vec2(0.5);\n    vec2 param_1 = _7885 + vec2(3.0);\n    vec2 param_2 = _7885 + vec2(29.0);\n    vec2 _7921 = _7903 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _7885 + vec2(17.0);\n    float _7933 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7936 = length(_7921);\n    float _7941 = _7936 - (_7933 * 0.3499999940395355224609375);\n    return (_7921 / vec2(max(_7936, 9.9999997473787516355514526367188e-05))) * ((sin(_7941 * 70.0) * (((1.0 - _7933) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7941)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_7903.x), abs(_7903.y))))) * _7871);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8195 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8195;\n    float _8199 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8199;\n    float _8203 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8203;\n    if (((_8195 <= 0.0) && (_8199 <= 0.0)) && (_8203 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8221 = 1.0 - fa_shelter(param);\n    float _8223 = wet;\n    float _8224 = _8223 * _8221;\n    wet = _8224;\n    float _8226 = snow;\n    float _8227 = _8226 * _8221;\n    snow = _8227;\n    float _8229 = pud;\n    float _8230 = _8229 * _8221;\n    pud = _8230;\n    if (((_8224 <= 0.0) && (_8227 <= 0.0)) && (_8230 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8245 = s.normal;\n    float _8249 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8245).y);\n    float _8252 = s.metallic;\n    float _8254 = 1.0 - clamp(_8252, 0.0, 1.0);\n    float _8258 = 1.0 - _8249;\n    float _8259 = wet * _8258;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8259) * _8254));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8259);\n    float _8282 = (0.300000011920928955078125 * _8259) * _8254;\n    if (_8282 > s.clearcoat)\n    {\n        s.clearcoat = _8282;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8295;\n    if (pud > 0.0)\n    {\n        _8295 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8295 = 0.0;\n    }\n    if (_8295 > 0.0)\n    {\n        vec2 _8313 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8313 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8313 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8347 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8295) * _8258;\n        if (_8347 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8347));\n            float _8362 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8362 > 0.0)\n            {\n                vec2 param_5 = _8313;\n                float param_6 = _8362;\n                float param_7 = fa_footprint;\n                vec2 _8374 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8374.x, 0.0, _8374.y) * _8347);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8347));\n            s.metallic *= (1.0 - _8347);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8347);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8347);\n            s.clearcoat = max(s.clearcoat, _8347);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8249 * 0.949999988079071044921875));\n    s.metallic *= _8258;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8249);\n    s.clearcoat *= _8258;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9082 = float(3 << rootLevel);\n    float span = _9082;\n    vec3 _9088 = floor(rel / vec3(_9082));\n    bool _9091 = any(lessThan(_9088, vec3(0.0)));\n    bool _9099;\n    if (!_9091)\n    {\n        _9099 = any(greaterThanEqual(_9088, dims));\n    }\n    else\n    {\n        _9099 = _9091;\n    }\n    if (_9099)\n    {\n        return 0;\n    }\n    int _9119 = int((_9088.x + (dims.x * (_9088.y + (dims.y * _9088.z)))) + 0.5);\n    int param = base + (_9119 / 4);\n    int code = int(fa_light_texel(param)[_9119 & 3]);\n    vec3 org = _9088 * span;\n    int _9137 = rootLevel + 2;\n    for (int k = 0; (k < _9137) && (code > 0); k++)\n    {\n        float _9150 = span;\n        float _9151 = _9150 * 0.5;\n        span = _9151;\n        vec3 _9153 = org;\n        vec3 _9158 = step(_9153 + vec3(_9151), rel);\n        org = _9153 + (_9158 * _9151);\n        int _9176 = int(((_9158.x + (2.0 * _9158.y)) + (4.0 * _9158.z)) + 0.5);\n        int param_1 = (base + code) + (_9176 / 4);\n        code = int(fa_light_texel(param_1)[_9176 & 3]);\n    }\n    int _9193;\n    if (code < 0)\n    {\n        _9193 = -code;\n    }\n    else\n    {\n        _9193 = 0;\n    }\n    return _9193;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5549 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5552 = _5549.x;\n    float _5554 = _5549.z;\n    vec2 e = vec2(_5552, _5554);\n    if (_5549.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5554)) * ((_5552 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5552)) * ((_5554 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9208 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9216 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9224 = fa_light_texel(param_2);\n    float _9228 = max(_9208.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9236 = (fa_world_pos - _9208.xyz) / vec3(_9228);\n    int _9243 = region + int(_9224.x + 0.5);\n    int param_3 = _9243;\n    vec3 param_4 = _9236;\n    vec3 param_5 = _9216.xyz;\n    int param_6 = int(_9216.w + 0.5);\n    int _9257 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9257 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9271 = _9236 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9275 = _9243 + _9257;\n    int param_7 = _9275;\n    vec4 _9277 = fa_light_texel(param_7);\n    bool _9281 = _9277.x < 0.0;\n    int _9284;\n    if (_9281)\n    {\n        _9284 = min(int(_9277.y + 0.5), 8);\n    }\n    else\n    {\n        _9284 = 1;\n    }\n    float _9298 = 0.3257350027561187744140625 * n.y;\n    float _9302 = 0.3257350027561187744140625 * n.z;\n    float _9306 = 0.3257350027561187744140625 * n.x;\n    float _9313 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9320 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9329 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9336 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9349 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9359 = 8 + int(_9224.w);\n    int _9371;\n    float _9527;\n    float _9540;\n    float _9554;\n    for (int i = 0; i < _9284; i++)\n    {\n        if (_9281)\n        {\n            int param_8 = (_9275 + 1) + (i / 4);\n            _9371 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9371 = _9257;\n        }\n        vec4 brick = _9277;\n        if (_9281)\n        {\n            int param_9 = _9243 + _9371;\n            brick = fa_light_texel(param_9);\n        }\n        int _9404 = int(brick.x + 0.5);\n        int _9407 = _9404 & 15;\n        float _9411 = float(1 << _9407);\n        bool _9414 = !_9281;\n        bool _9420;\n        if (_9414)\n        {\n            _9420 = (_9404 & 16) != 0;\n        }\n        else\n        {\n            _9420 = _9414;\n        }\n        bool _9424 = (_9404 & 32) != 0;\n        vec3 spot = _9236;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9281)\n        {\n            vec3 _9433 = spot;\n            vec3 _9442 = clamp(_9433, brick.yzw, brick.yzw + vec3(3.0 * _9411));\n            float _9449 = 1.0 - (length(_9433 - _9442) / _9411);\n            within = _9449;\n            spot = _9442;\n            if (!(_9449 > 0.0))\n            {\n                continue;\n            }\n            float _9459 = 1.0 - within;\n            pull = within / max(_9459 * _9459, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9228 * _9411;\n            info.x = float(_9407);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9486 = (spot - brick.yzw) / vec3(_9411);\n        vec3 _9489 = floor(_9486);\n        vec3 _9490 = clamp(_9489, vec3(0.0), vec3(2.0));\n        vec3 _9495 = clamp(_9486 - _9490, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9359; k++)\n        {\n            float _9513 = float(k & 1);\n            float _9517 = float((k >> 1) & 1);\n            float _9521 = float((k >> 2) & 1);\n            if (_9513 > 0.5)\n            {\n                _9527 = _9495.x;\n            }\n            else\n            {\n                _9527 = 1.0 - _9495.x;\n            }\n            if (_9517 > 0.5)\n            {\n                _9540 = _9495.y;\n            }\n            else\n            {\n                _9540 = 1.0 - _9495.y;\n            }\n            if (_9521 > 0.5)\n            {\n                _9554 = _9495.z;\n            }\n            else\n            {\n                _9554 = 1.0 - _9495.z;\n            }\n            float w = (_9527 * _9540) * _9554;\n            vec3 _9568 = _9490 + vec3(_9513, _9517, _9521);\n            int _9581 = int(((_9568.x + (4.0 * _9568.y)) + (16.0 * _9568.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9243 + _9371) + 1) + (_9581 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9601 = int(blocks[_9581 & 3]);\n            if (_9601 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9601 < 0))\n            {\n                continue;\n            }\n            vec2 _9628 = vec2(float(_9601 % 102) * 10.0, 1024.0 + (float(_9601 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9424)\n            {\n                vec2 param_11 = _9628 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9651 = ((_9271 - (brick.yzw + (_9568 * _9411))) * _9228) - moved;\n            float _9654 = length(_9651);\n            if (_9654 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9663 = _9651 / vec3(_9654);\n                float _9670 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9663, n)) * 0.5);\n                w *= (_9670 * _9670);\n                if (!_9420)\n                {\n                    vec3 param_12 = _9663;\n                    vec2 param_13 = (_9628 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9691 = fa_gi_fetch(param_13);\n                    float _9698 = min(_9654 / _9224.y, 1.0);\n                    float _9701 = _9691.x;\n                    if (_9698 > _9701)\n                    {\n                        float _9714 = max(_9691.y - (_9701 * _9701), 0.0);\n                        float _9719 = _9698 - _9701;\n                        float _9728 = _9714 / max(_9714 + (_9719 * _9719), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9728 * _9728) * _9728);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9628 + vec2(0.5, 10.5);\n            vec4 _9748 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9628 + vec2(1.5, 10.5);\n            vec4 _9753 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9628 + vec2(2.5, 10.5);\n            vec4 _9758 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9628 + vec2(3.5, 10.5);\n            vec4 _9763 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9628 + vec2(4.5, 10.5);\n            vec4 _9768 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9628 + vec2(5.5, 10.5);\n            vec4 _9773 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9628 + vec2(6.5, 10.5);\n            here += ((((((((((_9748.xyz * 0.2820948064327239990234375) + (vec3(_9748.w, _9753.xy) * _9298)) + (vec3(_9753.zw, _9758.x) * _9302)) + (_9758.yzw * _9306)) + (_9763.xyz * _9313)) + (vec3(_9763.w, _9768.xy) * _9320)) + (vec3(_9768.zw, _9773.x) * _9329)) + (_9773.yzw * _9336)) + (fa_gi_fetch(param_20).xyz * _9349)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9864 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9864 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9864 / total));\n        weights += _9864;\n        if (_9414 || (_9864 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9489, vec3(1.0)), 2.0);\n        }\n        if (_9281 && (_9864 > strongest))\n        {\n            strongest = _9864;\n            spacing = _9228 * _9411;\n            info.x = float(_9407);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9224.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9938 = !moving;\n    bool _9945;\n    if (_9938)\n    {\n        _9945 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9945 = _9938;\n    }\n    if (_9945)\n    {\n        return;\n    }\n    vec4 _9950 = slot;\n    float _9952 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9950;\n    spacing = _9952;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9961 = left * layer.w;\n    bool _9964 = !(left > 0.001000000047497451305389404296875);\n    bool _9971;\n    if (!_9964)\n    {\n        _9971 = !(_9961 > 0.0);\n    }\n    else\n    {\n        _9971 = _9964;\n    }\n    if (_9971)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9961);\n    left -= _9961;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9989 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _9994 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9994) && (i < 8); i++)\n    {\n        int param = _9989;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10037 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10037;\n        if (!(_10037.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9994 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5529 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5529;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5645 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5650 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5645 > 0.0005000000237487256526947021484375)\n    {\n        if (_5650)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5645;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5645;\n        }\n    }\n    bool _5701 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5701)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5732 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5732)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5650 || _5701) || _5732)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8463 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8468 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8473 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8478 = fa_light_texel(param_3);\n    bool _8481 = _8478.z < 0.5;\n    bool _8489;\n    if (!_8481)\n    {\n        _8489 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8489 = _8481;\n    }\n    if (_8489)\n    {\n        return vec3(0.0);\n    }\n    float _8496 = max(_8463.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8499 = _8468.xyz;\n    vec3 _8503 = _8463.xyz;\n    vec3 _8507 = (fa_world_pos - _8503) / vec3(_8496);\n    vec3 _8516 = min(_8507 + vec3(0.5), (_8499 - vec3(0.5)) - _8507);\n    float _8525 = min(_8516.x, min(_8516.y, _8516.z));\n    if (!(_8525 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8540 = _8499 - vec3(1.0);\n    vec3 _8541 = clamp(_8507, vec3(0.0), _8540);\n    vec3 _8549 = min(floor(_8541), max(_8499 - vec3(2.0), vec3(0.0)));\n    vec3 _8553 = _8541 - _8549;\n    vec3 _8565 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8496));\n    int _8570 = int(_8473.y + 0.5);\n    float _8575 = 0.3257350027561187744140625 * n.y;\n    float _8579 = 0.3257350027561187744140625 * n.z;\n    float _8583 = 0.3257350027561187744140625 * n.x;\n    float _8590 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8597 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8606 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8613 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8626 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8633 = 8 + int(_8478.w);\n    float _8660;\n    float _8673;\n    float _8687;\n    for (int k = 0; k < _8633; k++)\n    {\n        float _8646 = float(k & 1);\n        float _8650 = float((k >> 1) & 1);\n        float _8654 = float((k >> 2) & 1);\n        if (_8646 > 0.5)\n        {\n            _8660 = _8553.x;\n        }\n        else\n        {\n            _8660 = 1.0 - _8553.x;\n        }\n        if (_8650 > 0.5)\n        {\n            _8673 = _8553.y;\n        }\n        else\n        {\n            _8673 = 1.0 - _8553.y;\n        }\n        if (_8654 > 0.5)\n        {\n            _8687 = _8553.z;\n        }\n        else\n        {\n            _8687 = 1.0 - _8553.z;\n        }\n        float _8697 = (_8660 * _8673) * _8687;\n        if (!(_8697 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8710 = min(_8549 + vec3(_8646, _8650, _8654), _8540);\n        int _8730 = int(((_8473.x + _8710.x) + (_8468.x * (_8710.y + (_8468.y * _8710.z)))) + 0.5);\n        vec2 _8744 = vec2(float(_8730 % _8570) * 10.0, 1024.0 + (float(_8730 / _8570) * 11.0));\n        vec2 param_4 = _8744 + vec2(9.5, 10.5);\n        vec4 _8752 = fa_gi_fetch(param_4);\n        bool _8755 = _8752.y < 0.5;\n        bool _8764;\n        if (!_8755)\n        {\n            _8764 = _8752.x > _8478.y;\n        }\n        else\n        {\n            _8764 = _8755;\n        }\n        if (_8764)\n        {\n            continue;\n        }\n        vec3 _8776 = _8565 - (_8503 + (_8710 * _8496));\n        float _8779 = length(_8776);\n        vec3 _8785 = _8776 / vec3(max(_8779, 9.9999997473787516355514526367188e-05));\n        float _8795 = max(9.9999997473787516355514526367188e-05, (dot(-_8785, n) + 1.0) * 0.5);\n        float w = _8697 * (_8795 * _8795);\n        vec3 param_5 = _8785;\n        vec2 param_6 = (_8744 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8815 = fa_gi_fetch(param_6);\n        float _8822 = _8779 / max(_8473.z, 9.9999997473787516355514526367188e-05);\n        float _8825 = _8815.x;\n        if (_8822 > _8825)\n        {\n            float _8838 = max(_8815.y - (_8825 * _8825), 0.0);\n            float _8843 = _8822 - _8825;\n            float _8852 = _8838 / max(_8838 + (_8843 * _8843), 9.9999999600419720025001879548654e-13);\n            w *= ((_8852 * _8852) * _8852);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8744 + vec2(0.5, 10.5);\n        vec2 param_8 = _8744 + vec2(1.5, 10.5);\n        vec2 param_9 = _8744 + vec2(2.5, 10.5);\n        vec2 param_10 = _8744 + vec2(3.5, 10.5);\n        vec2 param_11 = _8744 + vec2(4.5, 10.5);\n        vec2 param_12 = _8744 + vec2(5.5, 10.5);\n        vec2 param_13 = _8744 + vec2(6.5, 10.5);\n        vec2 param_14 = _8744 + vec2(7.5, 10.5);\n        vec2 param_15 = _8744 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8575)) + (fa_gi_fetch(param_9).xyz * _8579)) + (fa_gi_fetch(param_10).xyz * _8583)) + (fa_gi_fetch(param_11).xyz * _8590)) + (fa_gi_fetch(param_12).xyz * _8597)) + (fa_gi_fetch(param_13).xyz * _8606)) + (fa_gi_fetch(param_14).xyz * _8613)) + (fa_gi_fetch(param_15).xyz * _8626)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8525 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8979;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8979 = _8478.x;\n    }\n    else\n    {\n        _8979 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8473.w * _8979);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _8999 = fa_mesh_fs_params[71].x > 0.0;\n    bool _9007;\n    if (_8999)\n    {\n        _9007 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _9007 = _8999;\n    }\n    vec4 _9008;\n    if (_9007)\n    {\n        _9008 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _9008 = fa_mesh_fs_params[0];\n    }\n    vec3 _9020 = normalize(_9008.xyz - fa_world_pos);\n    int _9025 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9030 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9030) && (k < 8); k++)\n    {\n        int param = _9025 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9020;\n        vec3 _9055 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9060 = param_3 * left;\n        acc += (_9055 * _9060);\n        left -= _9060;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10338 = 1.0 - fa_pv_cover;\n    float left = _10338;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10338 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10353 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10353;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10394 = vec4(fa_world_pos, 1.0);\n        vec2 _10413 = vec2(dot(fa_mesh_fs_params[26], _10394), dot(fa_mesh_fs_params[27], _10394)) / vec2(max(dot(fa_mesh_fs_params[28], _10394), 9.9999997473787516355514526367188e-05));\n        float _10422;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10422 = (_10413.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10422 = 0.5 - (_10413.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10413.x * 0.5) + 0.5, _10422) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6059;\n    if (fa_lm.z > 0.5)\n    {\n        _6059 = 0.0;\n    }\n    else\n    {\n        _6059 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6075 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6059 >= 1.0) && (!_6075))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6090 = fa_light_texel(param_1);\n    bool _6105;\n    if (_6075)\n    {\n        _6105 = (int(_6090.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6105 = _6075;\n    }\n    if (_6105)\n    {\n        return 0.0;\n    }\n    bool _6110 = _6059 < 1.0;\n    bool _6116;\n    if (_6110)\n    {\n        _6116 = _6090.w > 0.5;\n    }\n    else\n    {\n        _6116 = _6110;\n    }\n    return _6116 ? _6059 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _872 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _885 = (c - (ru * hx)) - p;\n        vec3 _891 = ru * (2.0 * hx);\n        float _897 = max(dot(_891, _891), 9.9999999392252902907785028219223e-09);\n        float _901 = dot(_885, _891);\n        float t = clamp((-_901) / _897, 0.0, 1.0);\n        if (_872)\n        {\n            float _916 = dot(r, _891);\n            float _922 = _897 - (_916 * _916);\n            if (abs(_922) > (9.9999997473787516355514526367188e-06 * _897))\n            {\n                t = clamp(((dot(r, _885) * _916) - _901) / _922, 0.0, 1.0);\n            }\n        }\n        return (p + _885) + (_891 * t);\n    }\n    vec3 q = p;\n    float _954 = dot(r, axis);\n    bool _962;\n    if (_872)\n    {\n        _962 = abs(_954) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _962 = _872;\n    }\n    if (_962)\n    {\n        float _972 = dot(c - p, axis) / _954;\n        if (_972 > 0.0)\n        {\n            q = p + (r * _972);\n        }\n    }\n    vec3 _985 = q - c;\n    vec2 xy = vec2(dot(_985, ru), dot(_985, uu));\n    if (shape > 0.5)\n    {\n        float _1000 = length(xy);\n        if (_1000 > hx)\n        {\n            xy *= (hx / _1000);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _791 = dot(d, right);\n    float _795 = dot(d, up);\n    float _806;\n    if (((_791 * _791) + (_795 * _795)) > 1.0000000133514319600180897396058e-10)\n    {\n        _806 = atan(_795, _791) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _806 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_806 - floor(_806)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _578 = abs(d);\n    float _580 = _578.x;\n    float _582 = _578.y;\n    bool _583 = _580 >= _582;\n    bool _591;\n    if (_583)\n    {\n        _591 = _580 >= _578.z;\n    }\n    else\n    {\n        _591 = _583;\n    }\n    int _592;\n    if (_591)\n    {\n        _592 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _605;\n        if (_582 >= _578.z)\n        {\n            _605 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _605 = (d.z > 0.0) ? 4 : 5;\n        }\n        _592 = _605;\n    }\n    return _592;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1038 = fa_light_base(param);\n    bool _1042 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1038;\n    vec4 _1046 = fa_light_texel(param_1);\n    int param_2 = _1038 + 1;\n    vec4 _1051 = fa_light_texel(param_2);\n    float _1054 = _1051.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1064 = _1042 && (_1054 > 2.5);\n    fa_light_is_area = _1064;\n    bool _1066 = _1054 < 0.5;\n    vec3 l;\n    if (_1066)\n    {\n        l = normalize(_1046.xyz);\n        if (_1042)\n        {\n            int param_3 = _1038 + 6;\n            vec4 _1080 = fa_light_texel(param_3);\n            if (_1080.z > 0.5)\n            {\n                int param_4 = _1038 + 4;\n                vec4 _1090 = fa_light_texel(param_4);\n                int param_5 = _1038 + 5;\n                vec4 _1095 = fa_light_texel(param_5);\n                vec2 param_6 = _1080.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1090.xyz) * _1090.w, (-dot(world_pos, _1095.xyz)) * _1095.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1125 = _1046.xyz;\n        vec3 _1127 = _1125 - world_pos;\n        vec3 to_light = _1127;\n        float _1130 = length(_1127);\n        float reach = _1130;\n        bool front = true;\n        if (_1064)\n        {\n            int param_8 = _1038 + 7;\n            reach = max(_1130 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1038 + 4;\n            vec4 _1154 = fa_light_texel(param_9);\n            int param_10 = _1038 + 5;\n            vec4 _1159 = fa_light_texel(param_10);\n            int param_11 = _1038 + 6;\n            vec4 _1164 = fa_light_texel(param_11);\n            float _1165 = _1164.w;\n            int param_12 = _1038 + 2;\n            vec3 _1172 = normalize(fa_light_texel(param_12).xyz);\n            bool _1174 = _1165 > 1.5;\n            bool _1182;\n            if (!_1174)\n            {\n                _1182 = dot(_1172, to_light) < 0.0;\n            }\n            else\n            {\n                _1182 = _1174;\n            }\n            front = _1182;\n            vec3 r = vec3(0.0);\n            bool _1188 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1199;\n            if (_1188)\n            {\n                _1199 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1199 = _1188;\n            }\n            vec4 _1200;\n            if (_1199)\n            {\n                _1200 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1200 = fa_mesh_fs_params[0];\n            }\n            vec3 _1213 = _1200.xyz - world_pos;\n            bool _1217 = dot(n, n) > 0.5;\n            bool _1225;\n            if (_1217)\n            {\n                _1225 = dot(_1213, _1213) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1225 = _1217;\n            }\n            if (_1225)\n            {\n                r = reflect(-normalize(_1213), normalize(n));\n            }\n            vec3 param_13 = _1125;\n            vec3 param_14 = _1172;\n            vec3 param_15 = _1154.xyz;\n            vec3 param_16 = _1159.xyz;\n            float param_17 = _1154.w;\n            float param_18 = _1159.w;\n            float param_19 = _1165;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1261 = length(to_light);\n        dist = _1261;\n        l = to_light / vec3(max(_1261, 9.9999997473787516355514526367188e-05));\n        float _1275 = reach / max(_1046.w, 0.001000000047497451305389404296875);\n        float _1281 = clamp(1.0 - (_1275 * _1275), 0.0, 1.0);\n        float _1283;\n        if (front)\n        {\n            _1283 = _1281 * _1281;\n        }\n        else\n        {\n            _1283 = 0.0;\n        }\n        atten = _1283;\n        bool _1294 = _1054 < 2.5;\n        if ((_1054 > 1.5) && _1294)\n        {\n            int param_22 = _1038 + 2;\n            vec4 _1302 = fa_light_texel(param_22);\n            float _1312 = _1302.w;\n            int param_23 = _1038 + 3;\n            vec4 _1317 = fa_light_texel(param_23);\n            float _1318 = _1317.x;\n            float cos_inner = _1318;\n            if (_1318 > 1.5)\n            {\n                cos_inner = mix(_1312, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1312, cos_inner, dot(-l, normalize(_1302.xyz)));\n        }\n        if (_1042 && (_1054 < 1.5))\n        {\n            int param_24 = _1038 + 6;\n            vec4 _1342 = fa_light_texel(param_24);\n            if (_1342.z > 0.5)\n            {\n                vec3 _1350 = -to_light;\n                int param_25 = _1038 + 4;\n                int param_26 = _1038 + 5;\n                vec3 _1364 = fa_light_texel(param_25).xyz;\n                vec3 _1368 = fa_light_texel(param_26).xyz;\n                vec3 _1377 = vec3(dot(_1350, _1364), dot(_1350, _1368), dot(_1350, cross(_1364, _1368)));\n                vec3 param_27 = _1377;\n                int _1381 = fa_cube_face(param_27);\n                int param_28 = _1381;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1408 = vec2(dot(_1377, cross(param_29, param_30)), dot(_1377, param_30)) / vec2(max(dot(_1377, param_29), 9.9999997473787516355514526367188e-05));\n                int _1412 = _1381 / 3;\n                vec2 param_31 = _1342.xy + (vec2(float(_1381 - (_1412 * 3)), float(_1412)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1408.x), 0.5 - (0.5 * _1408.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1038 + 7;\n            vec4 _1442 = fa_light_texel(param_33);\n            if (_1442.z > 0.5)\n            {\n                int param_34 = _1038 + 2;\n                int param_35 = _1038 + 4;\n                int param_36 = _1038 + 5;\n                vec2 param_37 = _1442.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1042 && _1294)\n            {\n                int param_42 = _1038 + 6;\n                vec4 _1489 = fa_light_texel(param_42);\n                int param_43 = _1038 + 7;\n                vec4 _1494 = fa_light_texel(param_43);\n                bool _1497 = _1489.z > 0.5;\n                bool _1504;\n                if (!_1497)\n                {\n                    _1504 = _1494.z > 0.5;\n                }\n                else\n                {\n                    _1504 = _1497;\n                }\n                if (_1504)\n                {\n                    int param_44 = _1038 + 2;\n                    vec4 _1511 = fa_light_texel(param_44);\n                    vec3 _1515 = normalize(_1511.xyz);\n                    int param_45 = _1038 + 4;\n                    vec4 _1520 = fa_light_texel(param_45);\n                    int param_46 = _1038 + 5;\n                    vec4 _1525 = fa_light_texel(param_46);\n                    if (_1497)\n                    {\n                        vec3 _1533 = -to_light;\n                        float _1540 = _1511.w;\n                        float _1556 = 0.5 / max(dot(_1533, _1515) * (sqrt(max(1.0 - (_1540 * _1540), 0.0)) / max(_1540, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1489.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1533, _1520.xyz) * _1556), 0.5 - (dot(_1533, _1525.xyz) * _1556));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1494.z > 0.5)\n                    {\n                        vec2 param_49 = _1494.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1515;\n                        vec3 param_52 = _1520.xyz;\n                        vec3 param_53 = _1525.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11327 = _1051.xyz * atten;\n    if (_1042)\n    {\n        _11327 *= fa_light_tint;\n    }\n    int _1624;\n    if (_1066)\n    {\n        _1624 = 0;\n    }\n    else\n    {\n        _1624 = ((_1054 > 1.5) && (_1054 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11327, atten, 1.0, dist, _1624);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5019 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5026 = texelFetch(fa_screen_tex_fa_shadow_smp, _5019, 0);\n    bool _5029 = _5026.w > 0.5;\n    bool _5039;\n    if (_5029)\n    {\n        _5039 = abs(d - _5026.x) <= tol;\n    }\n    else\n    {\n        _5039 = _5029;\n    }\n    if (_5039)\n    {\n        best = min(best, mod(floor(_5026.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5019;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3215 = int(face.y + 0.5);\n    int _3226 = 32 >> _3215;\n    int _3229 = 32 >> ((want < _3215) ? _3215 : want);\n    int n = _3229;\n    vec2 _3241 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3253 = ivec2(clamp(floor(_3241 * float(_3229)), vec2(0.0), vec2(float(_3229 - 1))));\n    ivec2 page = _3253;\n    int _3271 = (((((_3226 * _3226) - (_3229 * _3229)) * 4) / 3) + (_3253.y * _3229)) + _3253.x;\n    int param = int(face.x + 0.5) + (_3271 >> 2);\n    vec4 _3281 = fa_light_texel(param);\n    int _3284 = _3271 & 3;\n    float _3288;\n    if (_3284 == 0)\n    {\n        _3288 = _3281.x;\n    }\n    else\n    {\n        float _3296;\n        if (_3284 == 1)\n        {\n            _3296 = _3281.y;\n        }\n        else\n        {\n            float _3304;\n            if (_3284 == 2)\n            {\n                _3304 = _3281.z;\n            }\n            else\n            {\n                _3304 = _3281.w;\n            }\n            _3296 = _3304;\n        }\n        _3288 = _3296;\n    }\n    if (_3288 < 0.5)\n    {\n        return -1;\n    }\n    int _3323 = int(_3288 + 0.5);\n    int _3327 = (_3323 >> 14) & 15;\n    int _3329 = 32 >> _3327;\n    n = _3329;\n    float _3332 = float(_3329);\n    page = ivec2(clamp(floor(_3241 * _3332), vec2(0.0), vec2(float(_3329 - 1))));\n    int _3344 = (_3323 & 16383) - 1;\n    int _3349 = int(fa_shadows[44].w + 0.5);\n    float _3360 = ((2.0 * face.z) * q.z) / (_3332 * 128.0);\n    float _3365;\n    if (biases.y > 0.0)\n    {\n        _3365 = biases.y;\n    }\n    else\n    {\n        _3365 = 1.5 * _3360;\n    }\n    vec3 _3379 = q + (dq * _3365);\n    float _3387 = _3379.z;\n    int _3407 = _3344 / _3349;\n    vec2 _3417 = vec2(float(_3344 - (_3407 * _3349)), float(_3407)) * 136.0;\n    uv = ((_3417 + vec2(4.0)) + clamp(((((_3379.xy / vec2((2.0 * face.z) * max(_3387, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3417 + vec2(0.5)) / fa_shadows[46].xy, (_3417 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3447;\n    if (biases.x > 0.0)\n    {\n        _3447 = biases.x;\n    }\n    else\n    {\n        _3447 = 1.5 * _3360;\n    }\n    z = vec4(_3387 - (_3447 * (1.0 + (0.5 * biases.z))), _3360, (_3360 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3323 >> 18);\n    return _3327;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2427 = fa_shadow_depth(param, param_1);\n    float _2431;\n    if (conv.x < 0.5)\n    {\n        _2431 = _2427;\n    }\n    else\n    {\n        _2431 = (conv.y * conv.z) / (conv.z - (_2427 * (conv.z - conv.y)));\n    }\n    return _2431;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2329;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2329 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2329 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2329, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2477 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2483 = vec2(cos(_2477), sin(_2477));\n    vec2 dir = _2483;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2492;\n        if (k < 0.0)\n        {\n            _2492 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2492 = k;\n        }\n        float _2515 = clamp((_2492 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2533 = sqrt((float(i) + 0.5) * 0.0625) * _2515;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2533));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2547 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2547 < (zr - (_2533 * plane)))\n            {\n                sum += _2547;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2575 = sum / cnt;\n        float _2585;\n        if (k < 0.0)\n        {\n            _2585 = (-k) / max(_2575, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2585 = k;\n        }\n        fa_shadow_want = ((max(zr - _2575, 0.0) * unit) * _2585) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2483;\n    }\n    float lit = 0.0;\n    int _2619 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2619; i_1++)\n    {\n        float _2638 = sqrt((float(i_1) + 0.5) / float(_2619)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2638));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2638 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2619);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3481 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3488;\n    if (!_3481)\n    {\n        _3488 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3488 = _3481;\n    }\n    if (_3488)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3501 = fa_light_texel(param);\n    float _3502 = _3501.x;\n    if (_3502 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3511 = int(_3502 + 0.5);\n    int param_1 = _3511;\n    vec4 _3515 = fa_light_texel(param_1);\n    int param_2 = _3511 + 1;\n    vec4 _3520 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3523 = _3515.y;\n    if (_3523 > 0.0)\n    {\n        float _3540 = 1.0 - smoothstep(0.75 * _3523, _3523, length(world - fa_shadows[27].xyz));\n        fade = _3540;\n        if (_3540 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3548 = _3515.x;\n    bool _3549 = _3548 > 2.5;\n    int face = 0;\n    bool _3553 = _3548 > 3.5;\n    bool _3565;\n    if (!_3553)\n    {\n        bool _3558 = !_3549;\n        bool _3564;\n        if (_3558)\n        {\n            _3564 = _3548 > 1.5;\n        }\n        else\n        {\n            _3564 = _3558;\n        }\n        _3565 = _3564;\n    }\n    else\n    {\n        _3565 = _3553;\n    }\n    if (_3565)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3579 = clamp(dot(n, l), 0.0, 1.0);\n    float _3585 = sqrt(1.0 - (_3579 * _3579));\n    int _3590 = int(_3515.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3549)\n    {\n        int param_4 = _3511 + 2;\n        vec4 _3609 = fa_light_texel(param_4);\n        int param_5 = (_3511 + 3) + face;\n        vec4 _3616 = fa_light_texel(param_5);\n        if (_3616.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3627 = world - lpos;\n        vec3 axis;\n        if (_3553)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3627;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3585;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3511 + 4;\n            vec3 _3657 = fa_light_texel(param_12).xyz;\n            int param_13 = _3511 + 5;\n            vec3 _3663 = fa_light_texel(param_13).xyz;\n            int param_14 = _3511 + 6;\n            vec3 _3669 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3627, _3657), dot(_3627, _3663), dot(_3627, _3669));\n            vec3 _3689 = vec3(dot(n, _3657), dot(n, _3663), dot(n, _3669));\n            axis = _3689;\n            dq = _3689 * _3585;\n        }\n        planes = _3609.xy;\n        bool _3699 = q.z < _3609.x;\n        bool _3708;\n        if (!_3699)\n        {\n            _3708 = q.z > planes.y;\n        }\n        else\n        {\n            _3708 = _3699;\n        }\n        bool _3721;\n        if (!_3708)\n        {\n            _3721 = abs(q.x) > (_3609.w * q.z);\n        }\n        else\n        {\n            _3721 = _3708;\n        }\n        bool _3734;\n        if (!_3721)\n        {\n            _3734 = abs(q.y) > (_3609.w * q.z);\n        }\n        else\n        {\n            _3734 = _3721;\n        }\n        if (_3734)\n        {\n            return 1.0;\n        }\n        float _3741 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3520.xy, min(sqrt(1.0 - (_3741 * _3741)) / max(abs(dot(n, _3627)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3616.xy, _3609.w, 0.0);\n        int _3814 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3609.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3520.z)), int(_3616.z + 0.5), 5);\n        own = _3814;\n        bool _3819 = (_3590 == 2) && (_3814 < 5);\n        wide = _3819;\n        tries = _3819 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3828 = (_3511 + 2) + (face * 6);\n        int param_15 = _3828;\n        int param_16 = _3828 + 1;\n        int param_17 = _3828 + 3;\n        vec4 _3842 = fa_light_texel(param_17);\n        int param_18 = _3828 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3828 + 5;\n        vec4 _3851 = fa_light_texel(param_19);\n        float _3863 = _3851.x * max(dot(_3842, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3880 = clamp(dot(n, _3842.xyz), -1.0, 1.0);\n        float _3899 = min(sqrt(1.0 - (_3880 * _3880)) / max(abs(dot(n, world - lpos)) / max(dot(_3842, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3902 = _3520.y;\n        float _3904;\n        if (_3902 > 0.0)\n        {\n            _3904 = _3902;\n        }\n        else\n        {\n            _3904 = 1.5 * _3863;\n        }\n        vec4 _3924 = vec4(world + (n * (_3904 * _3585)), 1.0);\n        float _3928 = dot(_3842, _3924);\n        if (_3928 < _3851.y)\n        {\n            return 1.0;\n        }\n        vec2 _3945 = vec2(dot(fa_light_texel(param_15), _3924), dot(fa_light_texel(param_16), _3924)) / vec2(_3928);\n        uv = _3945;\n        bool _3950 = _3945.x < rect.x;\n        bool _3959;\n        if (!_3950)\n        {\n            _3959 = uv.x > rect.z;\n        }\n        else\n        {\n            _3959 = _3950;\n        }\n        bool _3968;\n        if (!_3959)\n        {\n            _3968 = uv.y < rect.y;\n        }\n        else\n        {\n            _3968 = _3959;\n        }\n        bool _3977;\n        if (!_3968)\n        {\n            _3977 = uv.y > rect.w;\n        }\n        else\n        {\n            _3977 = _3968;\n        }\n        if (_3977)\n        {\n            return 1.0;\n        }\n        float _3983 = _3520.x;\n        float _3985;\n        if (_3983 > 0.0)\n        {\n            _3985 = _3983;\n        }\n        else\n        {\n            _3985 = 1.5 * _3863;\n        }\n        z = vec4(_3928 - (_3985 * (1.0 + (0.5 * _3899))), _3863, (_3863 * min(_3899, 3.0)) * 0.5, 0.0);\n        planes = _3851.yz;\n    }\n    float s = -1.0;\n    int _4025;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4057;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3549)\n        {\n            if (wide)\n            {\n                _4025 = min((own + 2), 5);\n            }\n            else\n            {\n                _4025 = own;\n            }\n            int param_20 = _4025;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4046 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4046;\n            if (_4046 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4057 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4057 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3590;\n        float param_37 = _3515.w;\n        float param_38 = _4057;\n        float _4100 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4100 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4100;\n        if (_3549)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4120;\n    if (s < 0.0)\n    {\n        _4120 = 1.0;\n    }\n    else\n    {\n        _4120 = mix(1.0, s, fade);\n    }\n    return _4120;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5059 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5065;\n    if (_5059)\n    {\n        _5065 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5065 = _5059;\n    }\n    bool _5071;\n    if (_5065)\n    {\n        _5071 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5071 = _5065;\n    }\n    if (_5071)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5083 = fa_light_texel(param);\n        float _5084 = _5083.z;\n        if (_5084 > 0.5)\n        {\n            traced = true;\n            float _5097 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5102 = fa_rt_slope;\n            float _5103 = ((0.00200000009499490261077880859375 * _5097) + 0.00999999977648258209228515625) + _5102;\n            vec4 _5109 = vec4(world, 1.0);\n            float _5114 = dot(fa_mesh_fs_params[28], _5109);\n            if (_5114 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5131 = vec2(dot(fa_mesh_fs_params[26], _5109), dot(fa_mesh_fs_params[27], _5109)) / vec2(_5114);\n                float _5136 = (_5131.x * 0.5) + 0.5;\n                float _5140;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5140 = (_5131.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5140 = 0.5 - (_5131.y * 0.5);\n                }\n                bool _5156 = _5136 >= 0.0;\n                bool _5162;\n                if (_5156)\n                {\n                    _5162 = _5136 < 1.0;\n                }\n                else\n                {\n                    _5162 = _5156;\n                }\n                bool _5168;\n                if (_5162)\n                {\n                    _5168 = _5140 >= 0.0;\n                }\n                else\n                {\n                    _5168 = _5162;\n                }\n                bool _5174;\n                if (_5168)\n                {\n                    _5174 = _5140 < 1.0;\n                }\n                else\n                {\n                    _5174 = _5168;\n                }\n                if (_5174)\n                {\n                    ivec2 _5181 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5192 = clamp(ivec2(vec2(_5136, _5140) * fa_mesh_fs_params[24].zw), ivec2(0), _5181 - ivec2(1));\n                    bool _5195 = _5084 < 1.5;\n                    float _5196;\n                    if (_5195)\n                    {\n                        _5196 = 1.0;\n                    }\n                    else\n                    {\n                        _5196 = (_5084 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5210 = texelFetch(fa_screen_tex_fa_shadow_smp, _5192, 0);\n                    bool _5213 = _5210.w > 0.5;\n                    bool _5223;\n                    if (_5213)\n                    {\n                        _5223 = abs(_5097 - _5210.x) <= _5103;\n                    }\n                    else\n                    {\n                        _5223 = _5213;\n                    }\n                    if (_5223)\n                    {\n                        best = mod(floor(_5210.z / _5196), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5192;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5192 + ivec2(-1);\n                        ivec2 param_2 = _5181;\n                        float param_3 = _5097;\n                        float param_4 = _5103;\n                        float param_5 = _5196;\n                        float param_6 = best;\n                        float _5248 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5248;\n                        ivec2 param_7 = _5192 + ivec2(0, -1);\n                        ivec2 param_8 = _5181;\n                        float param_9 = _5097;\n                        float param_10 = _5103;\n                        float param_11 = _5196;\n                        float param_12 = _5248;\n                        float _5263 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5263;\n                        ivec2 param_13 = _5192 + ivec2(1, -1);\n                        ivec2 param_14 = _5181;\n                        float param_15 = _5097;\n                        float param_16 = _5103;\n                        float param_17 = _5196;\n                        float param_18 = _5263;\n                        float _5278 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5278;\n                        ivec2 param_19 = _5192 + ivec2(-1, 0);\n                        ivec2 param_20 = _5181;\n                        float param_21 = _5097;\n                        float param_22 = _5103;\n                        float param_23 = _5196;\n                        float param_24 = _5278;\n                        float _5293 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5293;\n                        ivec2 param_25 = _5192 + ivec2(1, 0);\n                        ivec2 param_26 = _5181;\n                        float param_27 = _5097;\n                        float param_28 = _5103;\n                        float param_29 = _5196;\n                        float param_30 = _5293;\n                        float _5308 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5308;\n                        ivec2 param_31 = _5192 + ivec2(-1, 1);\n                        ivec2 param_32 = _5181;\n                        float param_33 = _5097;\n                        float param_34 = _5103;\n                        float param_35 = _5196;\n                        float param_36 = _5308;\n                        float _5323 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5323;\n                        ivec2 param_37 = _5192 + ivec2(0, 1);\n                        ivec2 param_38 = _5181;\n                        float param_39 = _5097;\n                        float param_40 = _5103;\n                        float param_41 = _5196;\n                        float param_42 = _5323;\n                        float _5338 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5338;\n                        ivec2 param_43 = _5192 + ivec2(1);\n                        ivec2 param_44 = _5181;\n                        float param_45 = _5097;\n                        float param_46 = _5103;\n                        float param_47 = _5196;\n                        float param_48 = _5338;\n                        float _5353 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5353;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5372 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5181.x, 0), 0);\n                        float _5376;\n                        if (_5195)\n                        {\n                            _5376 = _5372.y;\n                        }\n                        else\n                        {\n                            float _5384;\n                            if (_5084 < 2.5)\n                            {\n                                _5384 = _5372.z;\n                            }\n                            else\n                            {\n                                _5384 = _5372.w;\n                            }\n                            _5376 = _5384;\n                        }\n                        if (_5376 < 16777214.0)\n                        {\n                            float param_49 = _5376;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5403 = !traced;\n    bool _5410;\n    if (!_5403)\n    {\n        _5410 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5410 = _5403;\n    }\n    if (_5410)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5423 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5423;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2368;\n    if (i == 0)\n    {\n        _2368 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2386;\n        if (i == 1)\n        {\n            _2386 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2394;\n            if (i == 2)\n            {\n                _2394 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2394 = fa_shadows[24].w;\n            }\n            _2386 = _2394;\n        }\n        _2368 = _2386;\n    }\n    return _2368;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2684 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2689 = clamp(dot(n, l), 0.0, 1.0);\n    float _2695 = sqrt(1.0 - (_2689 * _2689));\n    float _2703 = min(_2695 / max(_2689, 0.20000000298023223876953125), 4.0);\n    float _2708;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2708 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2708 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2733 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2708 * _2695)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2733.xy;\n    z = vec4(0.0);\n    float _2741 = _2733.x;\n    bool _2744 = _2741 < rect.x;\n    bool _2753;\n    if (!_2744)\n    {\n        _2753 = _2741 > rect.z;\n    }\n    else\n    {\n        _2753 = _2744;\n    }\n    bool _2762;\n    if (!_2753)\n    {\n        _2762 = _2733.y < rect.y;\n    }\n    else\n    {\n        _2762 = _2753;\n    }\n    bool _2771;\n    if (!_2762)\n    {\n        _2771 = _2733.y > rect.w;\n    }\n    else\n    {\n        _2771 = _2762;\n    }\n    bool _2778;\n    if (!_2771)\n    {\n        _2778 = _2733.z > 1.0;\n    }\n    else\n    {\n        _2778 = _2771;\n    }\n    if (_2778)\n    {\n        return false;\n    }\n    float _2787;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2787 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2787 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2733.z - ((_2787 * (1.0 + (0.5 * _2703))) / _2684), fa_shadows[ci * 1 + 20].x, _2684, ((fa_shadows[ci * 1 + 20].x * min(_2703, 3.0)) * 0.5) / _2684);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2837 = fa_vsm_texel(param);\n    int _2840 = entry & 3;\n    float _2843;\n    if (_2840 == 0)\n    {\n        _2843 = _2837.x;\n    }\n    else\n    {\n        float _2851;\n        if (_2840 == 1)\n        {\n            _2851 = _2837.y;\n        }\n        else\n        {\n            float _2859;\n            if (_2840 == 2)\n            {\n                _2859 = _2837.z;\n            }\n            else\n            {\n                _2859 = _2837.w;\n            }\n            _2851 = _2859;\n        }\n        _2843 = _2851;\n    }\n    return _2843;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2886 = 0.125 * exp2(float(level));\n    float _2892 = exp2(float(got - level));\n    float _2915 = _2886 * _2892;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2886)) + vec2(0.5))) / vec2(_2892)) * _2915), _2915, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2934 = 0.125 * exp2(float(level));\n    vec2 _2943 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2934));\n    float _2945 = _2943.x;\n    bool _2946 = _2945 < 0.0;\n    bool _2953;\n    if (!_2946)\n    {\n        _2953 = _2943.y < 0.0;\n    }\n    else\n    {\n        _2953 = _2946;\n    }\n    bool _2960;\n    if (!_2953)\n    {\n        _2960 = _2945 >= 64.0;\n    }\n    else\n    {\n        _2960 = _2953;\n    }\n    bool _2967;\n    if (!_2960)\n    {\n        _2967 = _2943.y >= 64.0;\n    }\n    else\n    {\n        _2967 = _2960;\n    }\n    if (_2967)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2983 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2943)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2983.y * 64) + _2983.x;\n    float _2995 = fa_vsm_entry(param, param_1);\n    if (_2995 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3007 = (int(_2995 + 0.5) >> 14) & 15;\n    if (_3007 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3007;\n        vec2 param_4 = _2943;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2995);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2943 * _2934), _2934, _2995);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3044 = int(found.w + 0.5);\n    int _3052 = (_3044 & 16383) - 1;\n    int _3058 = int(fa_shadows[44].w + 0.5);\n    float _3062 = found.z * 0.0078125;\n    float _3067;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3067 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3067 = found.z * 0.01171875;\n    }\n    float _3080 = _3067 * b.z;\n    int _3106 = _3052 / _3058;\n    vec2 _3117 = vec2(float(_3052 - (_3106 * _3058)), float(_3106)) * 136.0;\n    uv = ((_3117 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3080)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3117 + vec2(0.5)) / fa_shadows[46].xy, (_3117 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3151 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3156;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3156 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3156 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3080)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3156 * (1.0 + (0.5 * b.w))) / _3151), _3062, _3151, ((_3062 * min(b.w, 3.0)) * 0.5) / _3151);\n    fa_vsm_fresh = float(_3044 >> 18);\n    return (_3044 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4140 = int(fa_shadows[25].x + 0.5);\n    if (_4140 < 1)\n    {\n        return 1.0;\n    }\n    bool _4149 = fa_shadows[29].y > 0.5;\n    float _4159 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4162;\n    if (_4149)\n    {\n        _4162 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4140 - 1;\n        _4162 = fa_shadow_split_at(param);\n    }\n    if (_4159 > _4162)\n    {\n        return 1.0;\n    }\n    int _4184 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4149)\n    {\n        int _4201 = int(fa_shadows[45].w + 0.5);\n        float _4216 = log2(max(((fa_shadows[45].x * _4159) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4221 = clamp(int(floor(_4216)), 0, _4201);\n        own = _4221;\n        if (((fa_shadows[25].y > 0.0) && (_4216 > 0.0)) && (_4221 < _4201))\n        {\n            t = clamp((fract(_4216) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4246 = (_4184 == 2) && (own < _4201);\n        wide = _4246;\n        int _4248;\n        if (_4246)\n        {\n            _4248 = min((own + 2), _4201);\n        }\n        else\n        {\n            _4248 = own;\n        }\n        m = _4248;\n        end = _4201 + 1;\n        tries = _4201 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4264 = _4140 > 1;\n        bool _4271;\n        if (_4264)\n        {\n            _4271 = _4159 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4271 = _4264;\n        }\n        if (_4271)\n        {\n            m = 1;\n        }\n        bool _4275 = _4140 > 2;\n        bool _4282;\n        if (_4275)\n        {\n            _4282 = _4159 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4282 = _4275;\n        }\n        if (_4282)\n        {\n            m = 2;\n        }\n        bool _4286 = _4140 > 3;\n        bool _4293;\n        if (_4286)\n        {\n            _4293 = _4159 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4293 = _4286;\n        }\n        if (_4293)\n        {\n            m = 3;\n        }\n        int _4297 = min(_4140, 4);\n        end = _4297;\n        tries = _4297;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4149)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4333 = clamp(dot(n, l), 0.0, 1.0);\n        float _4339 = sqrt(1.0 - (_4333 * _4333));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4339, min(_4339 / max(_4333, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4432;\n    int _4503;\n    float _4531;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4149)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4386 = fa_vsm_page_at(param_1, param_2);\n            float _4388 = _4386.w;\n            bool _4389 = _4388 >= 0.0;\n            has = _4389;\n            none = (_4388 > (-1.5)) && (!_4389);\n            if (_4389)\n            {\n                vec4 param_3 = _4386;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4409 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4409;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4425 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4425;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4432 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4432 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4184;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4432;\n            float _4474 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4474;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4503 = end;\n            }\n            else\n            {\n                _4503 = m + 1;\n            }\n            m = _4503;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4149)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4531 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4531 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4550 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4531, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4159 - (fa_shadow_split_at(param_29) - _4550)) / _4550, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4149)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4149)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4599 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4159 - (fa_shadows[24].x - _4599)) / _4599, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4620;\n        if ((found + 1) < _4140)\n        {\n            _4620 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4620 = 1.0;\n        }\n        s = mix(s, _4620, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4810 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4816;\n    if (_4810)\n    {\n        _4816 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4816 = _4810;\n    }\n    if (_4816)\n    {\n        float _4830 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4838 = vec4(fa_world_pos, 1.0);\n        float _4844 = dot(fa_mesh_fs_params[28], _4838);\n        if (_4844 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4863 = vec2(dot(fa_mesh_fs_params[26], _4838), dot(fa_mesh_fs_params[27], _4838)) / vec2(_4844);\n            float _4868 = (_4863.x * 0.5) + 0.5;\n            float _4872;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4872 = (_4863.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4872 = 0.5 - (_4863.y * 0.5);\n            }\n            bool _4888 = _4868 >= 0.0;\n            bool _4894;\n            if (_4888)\n            {\n                _4894 = _4868 < 1.0;\n            }\n            else\n            {\n                _4894 = _4888;\n            }\n            bool _4900;\n            if (_4894)\n            {\n                _4900 = _4872 >= 0.0;\n            }\n            else\n            {\n                _4900 = _4894;\n            }\n            bool _4906;\n            if (_4900)\n            {\n                _4906 = _4872 < 1.0;\n            }\n            else\n            {\n                _4906 = _4900;\n            }\n            if (_4906)\n            {\n                ivec2 _4922 = clamp(ivec2(vec2(_4868, _4872) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4930 = texelFetch(fa_screen_tex_fa_shadow_smp, _4922, 0);\n                bool _4933 = _4930.w > 0.5;\n                bool _4949;\n                if (_4933)\n                {\n                    _4949 = abs(_4830 - _4930.x) <= (((0.00200000009499490261077880859375 * _4830) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4949 = _4933;\n                }\n                if (_4949)\n                {\n                    rt_hit = true;\n                    rt_vis = _4930.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4969 = texelFetch(fa_screen_tex_fa_shadow_smp, _4922 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4970 = _4969.x;\n                        if (_4970 < 16777214.0)\n                        {\n                            float param = _4970;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4983 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _4983)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _4996 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _4996;\n    }\n    if (rt_hit)\n    {\n        float _5001;\n        if (_4983)\n        {\n            _5001 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5001 = rt_vis;\n        }\n        return _5001;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5785 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5792;\n    if (!_5785)\n    {\n        _5792 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5792 = _5785;\n    }\n    if (_5792)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5805 = fa_light_texel(param);\n    float _5806 = _5805.y;\n    float len = _5806;\n    if (_5806 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5816 = fa_mesh_fs_params[71].x > 0.0;\n    bool _5824;\n    if (_5816)\n    {\n        _5824 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _5824 = _5816;\n    }\n    vec4 _5825;\n    if (_5824)\n    {\n        _5825 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _5825 = fa_mesh_fs_params[0];\n    }\n    float _5836 = length(world - _5825.xyz);\n    float _5845 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5836);\n    if (_5845 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5851 = len;\n    float _5854 = min(_5851, 0.89999997615814208984375 * dist);\n    len = _5854;\n    float _5860 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5836);\n    float _5865 = _5860 + (0.5 * _5854);\n    vec3 _5871 = world + (gn * _5860);\n    float _5873 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5934;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5888 = (float(k) + _5873) * 0.083333335816860198974609375;\n        vec3 _5896 = _5871 + (l * (_5888 * len));\n        vec4 _5902 = vec4(_5896, 1.0);\n        float _5907 = dot(fa_mesh_fs_params[28], _5902);\n        if (_5907 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5925 = vec2(dot(fa_mesh_fs_params[26], _5902), dot(fa_mesh_fs_params[27], _5902)) / vec2(_5907);\n        float _5929 = _5925.x * 0.5;\n        float _5930 = _5929 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5934 = (_5925.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5934 = 0.5 - (_5925.y * 0.5);\n        }\n        bool _5950 = _5930 < 0.0;\n        bool _5957;\n        if (!_5950)\n        {\n            _5957 = _5930 >= 1.0;\n        }\n        else\n        {\n            _5957 = _5950;\n        }\n        bool _5964;\n        if (!_5957)\n        {\n            _5964 = _5934 < 0.0;\n        }\n        else\n        {\n            _5964 = _5957;\n        }\n        bool _5971;\n        if (!_5964)\n        {\n            _5971 = _5934 >= 1.0;\n        }\n        else\n        {\n            _5971 = _5964;\n        }\n        if (_5971)\n        {\n            break;\n        }\n        vec4 _5995 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5930, _5934) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_5995.w < 0.5)\n        {\n            continue;\n        }\n        float _6013 = (dot(fa_mesh_fs_params[29].xyz, _5896) + fa_mesh_fs_params[29].w) - _5995.x;\n        if ((_6013 > _5860) && (_6013 < _5865))\n        {\n            occ = max(occ, (1.0 - (_5888 * _5888)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5930, 0.5 - _5929), min(_5934, 1.0 - _5934))));\n        }\n    }\n    return 1.0 - (occ * _5845);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6183 = fa_baked_keep(param);\n    if (_6183 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6209 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11353 = _6209.color;\n    float _11354 = _6209.attenuation;\n    float _11355 = _6209.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _6213 = shadow_always || fa_light_is_area;\n    bool _6220;\n    if (!_6213)\n    {\n        _6220 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6220 = _6213;\n    }\n    bool _6229;\n    if (!_6220)\n    {\n        _6229 = dot(seen, _6209.direction) > 0.0;\n    }\n    else\n    {\n        _6229 = _6220;\n    }\n    bool _6238;\n    if (!_6229)\n    {\n        _6238 = dot(coat, _6209.direction) > 0.0;\n    }\n    else\n    {\n        _6238 = _6229;\n    }\n    bool _6245;\n    if (_6238)\n    {\n        _6245 = _6209.type == 0;\n    }\n    else\n    {\n        _6245 = _6238;\n    }\n    if (_6245 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6209.direction;\n        float _6256 = fa_shadow_factor(param_5, param_6);\n        _11355 = _6256;\n        _11353 = (_11353 * _6256) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6273;\n        if (_6238)\n        {\n            _6273 = _6209.type != 0;\n        }\n        else\n        {\n            _6273 = _6238;\n        }\n        bool _6279;\n        if (_6273)\n        {\n            _6279 = _11354 > 0.0;\n        }\n        else\n        {\n            _6279 = _6273;\n        }\n        if (_6279)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6209.direction;\n            float _6298 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11355 = _6298;\n            _11353 = (_11353 * _6298) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6317;\n    if (_6238)\n    {\n        _6317 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6317 = _6238;\n    }\n    bool _6323;\n    if (_6317)\n    {\n        _6323 = _11354 > 0.0;\n    }\n    else\n    {\n        _6323 = _6317;\n    }\n    if (_6323)\n    {\n        float _6330;\n        if (_6209.type == 0)\n        {\n            _6330 = 1000000000.0;\n        }\n        else\n        {\n            _6330 = _6209._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6209.direction;\n        float param_18 = _6330;\n        float _6348 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11355 *= _6348;\n        _11353 *= _6348;\n    }\n    float _6361 = _11354;\n    float _6362 = _6361 * _6183;\n    _11354 = _6362;\n    vec3 _6366 = _11353;\n    vec3 _6367 = _6366 * _6183;\n    _11353 = _6367;\n    return LightSample(_6209.direction, _6367, _6362, _11355, _6209._distance, _6209.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6381;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _6381 = 1.0;\n    }\n    else\n    {\n        _6381 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _6381;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4664 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4667;\n            if (_4664 == 0)\n            {\n                _4667 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4675;\n                if (_4664 == 1)\n                {\n                    _4675 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4683;\n                    if (_4664 == 2)\n                    {\n                        _4683 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4691;\n                        if (_4664 == 3)\n                        {\n                            _4691 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4701 = bvec3(_4664 == 4);\n                            _4691 = vec3(_4701.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4701.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4701.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4683 = _4691;\n                    }\n                    _4675 = _4683;\n                }\n                _4667 = _4675;\n            }\n            paint = mix(_4667, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4723 = int(fa_shadows[25].x + 0.5);\n    float _4733 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4736 = _4723 > 0;\n    bool _4745;\n    if (_4736)\n    {\n        int param = _4723 - 1;\n        _4745 = _4733 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4745 = _4736;\n    }\n    if (_4745)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4749 = _4723 > 1;\n        bool _4756;\n        if (_4749)\n        {\n            _4756 = _4733 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4756 = _4749;\n        }\n        if (_4756)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4760 = _4723 > 2;\n        bool _4767;\n        if (_4760)\n        {\n            _4767 = _4733 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4767 = _4760;\n        }\n        if (_4767)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4771 = _4723 > 3;\n        bool _4778;\n        if (_4771)\n        {\n            _4778 = _4733 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4778 = _4771;\n        }\n        if (_4778)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10286 = int(fa_pv_info.x + 0.5);\n    vec3 _10290;\n    if (_10286 == 0)\n    {\n        _10290 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10297;\n        if (_10286 == 1)\n        {\n            _10297 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10307 = bvec3(_10286 == 2);\n            _10297 = vec3(_10307.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10307.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10307.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10290 = _10297;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10290 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6855 = ivec2(frag) & ivec2(3);\n    int _6858 = _6855.x;\n    int _6861 = _6855.y;\n    int _6862 = _6861 & 1;\n    int _6875 = _6861 >> 1;\n    return (float((4 * ((2 * ((_6858 & 1) ^ _6862)) + _6862)) + ((2 * ((_6858 >> 1) ^ _6875)) + _6875)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6898 = fa_mesh_fs_params[55].z > 0.5;\n    if (_6898)\n    {\n        vec3 param = c;\n        vec3 _6903 = fa_linear_to_srgb(param);\n        c = _6903;\n    }\n    float _6908 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _6913;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _6923;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _6923 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _6923 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6923, 0.0);\n        _6913 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6913 = 0.5;\n    }\n    c = floor((c * _6908) + vec3(_6913)) / vec3(_6908);\n    if (_6898)\n    {\n        vec3 param_2 = c;\n        vec3 _6953 = fa_srgb_to_linear(param_2);\n        c = _6953;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11091 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11091 = -_11091;\n    }\n    vec2 param = fa_uv;\n    vec2 _10540 = fa_retro_uv(param);\n    bool _10547 = fa_mesh_fs_params[71].x > 0.0;\n    bool _10555;\n    if (_10547)\n    {\n        _10555 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _10555 = _10547;\n    }\n    vec4 _10556;\n    if (_10555)\n    {\n        _10556 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _10556 = fa_mesh_fs_params[0];\n    }\n    vec3 _10568 = normalize(_10556.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11091, fa_world_tangent, _10540, fa_vertex_color, _10568, gl_FrontFacing);\n    Surface _10576 = fa_standard_surface(param_2);\n    vec3 _11122 = _10576.albedo;\n    float _11123 = _10576.alpha;\n    vec3 _11124 = _10576.normal;\n    float _11125 = _10576.metallic;\n    float _11126 = _10576.roughness;\n    float _11127 = _10576.occlusion;\n    vec3 _11128 = _10576.emission;\n    float _11129 = _10576.clearcoat;\n    float _11130 = _10576.clearcoat_roughness;\n    vec3 _11131 = _10576.sheen_color;\n    float _11132 = _10576.sheen_roughness;\n    float _11133 = _10576.anisotropy;\n    float _11134 = _10576.anisotropy_rotation;\n    float _11135 = _10576.specular;\n    float _11136 = _10576.ior;\n    vec3 _11137 = _10576.specular_color;\n    float _11138 = _10576.transmission;\n    float _11139 = _10576.thickness;\n    vec3 _11140 = _10576.attenuation_color;\n    float _11141 = _10576.attenuation_distance;\n    float _11142 = _10576.hair;\n    float _11143 = _10576.hair_shift;\n    float _11144 = _10576.hair_secondary_shift;\n    vec3 _11145 = _10576.hair_secondary_color;\n    float _11146 = _10576.hair_wrap;\n    vec2 _11147 = _10576.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11091, fa_world_tangent, _10540, fa_vertex_color, _10568, gl_FrontFacing);\n    Surface param_4 = _10576;\n    surface(param_3, param_4);\n    _11122 = param_4.albedo;\n    _11123 = param_4.alpha;\n    _11124 = param_4.normal;\n    _11125 = param_4.metallic;\n    _11126 = param_4.roughness;\n    _11127 = param_4.occlusion;\n    _11128 = param_4.emission;\n    _11129 = param_4.clearcoat;\n    _11130 = param_4.clearcoat_roughness;\n    _11131 = param_4.sheen_color;\n    _11132 = param_4.sheen_roughness;\n    _11133 = param_4.anisotropy;\n    _11134 = param_4.anisotropy_rotation;\n    _11135 = param_4.specular;\n    _11136 = param_4.ior;\n    _11137 = param_4.specular_color;\n    _11138 = param_4.transmission;\n    _11139 = param_4.thickness;\n    _11140 = param_4.attenuation_color;\n    _11141 = param_4.attenuation_distance;\n    _11142 = param_4.hair;\n    _11143 = param_4.hair_shift;\n    _11144 = param_4.hair_secondary_shift;\n    _11145 = param_4.hair_secondary_color;\n    _11146 = param_4.hair_wrap;\n    _11147 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11091;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11122 = param_7;\n    _11124 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11122, _11123, _11124, _11125, _11126, _11127, _11128, _11129, _11130, _11131, _11132, _11133, _11134, _11135, _11136, _11137, _11138, _11139, _11140, _11141, _11142, _11143, _11144, _11145, _11146, _11147);\n        vec3 param_10 = _11091;\n        fa_apply_weather(param_9, param_10);\n        _11122 = param_9.albedo;\n        _11123 = param_9.alpha;\n        _11124 = param_9.normal;\n        _11125 = param_9.metallic;\n        _11126 = param_9.roughness;\n        _11127 = param_9.occlusion;\n        _11128 = param_9.emission;\n        _11129 = param_9.clearcoat;\n        _11130 = param_9.clearcoat_roughness;\n        _11131 = param_9.sheen_color;\n        _11132 = param_9.sheen_roughness;\n        _11133 = param_9.anisotropy;\n        _11134 = param_9.anisotropy_rotation;\n        _11135 = param_9.specular;\n        _11136 = param_9.ior;\n        _11137 = param_9.specular_color;\n        _11138 = param_9.transmission;\n        _11139 = param_9.thickness;\n        _11140 = param_9.attenuation_color;\n        _11141 = param_9.attenuation_distance;\n        _11142 = param_9.hair;\n        _11143 = param_9.hair_shift;\n        _11144 = param_9.hair_secondary_shift;\n        _11145 = param_9.hair_secondary_color;\n        _11146 = param_9.hair_wrap;\n        _11147 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11122;\n    }\n    else\n    {\n        vec3 _10627 = _11124;\n        vec3 _10628 = normalize(_10627);\n        bool _10634 = fa_mesh_fs_params[54].y > 0.5;\n        bool _10640;\n        if (_10634)\n        {\n            _10640 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _10640 = _10634;\n        }\n        if (_10640)\n        {\n            vec3 param_11 = _10628;\n            vec3 param_12 = _10568;\n            fa_pv_apply(param_11, param_12);\n        }\n        _11124 = _10628;\n        vec3 param_13 = _10628;\n        vec3 lit = (fa_indirect_diffuse(param_13) * _11122) * _11127;\n        int _10663 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _10663; ln++)\n        {\n            int param_14 = ln;\n            int _10676 = fa_cl_light(param_14);\n            int param_15 = _10676;\n            if (fa_baked_keep(param_15) <= 0.0)\n            {\n                continue;\n            }\n            int param_16 = _10676;\n            vec3 param_17 = fa_world_pos;\n            vec3 param_18 = _11091;\n            vec3 param_19 = _11091;\n            vec3 param_20 = _11091;\n            bool param_21 = true;\n            LightSample _10697 = fa_light_shadowed(param_16, param_17, param_18, param_19, param_20, param_21);\n            SurfaceInput param_22 = SurfaceInput(fa_world_pos, _11091, fa_world_tangent, _10540, fa_vertex_color, _10568, gl_FrontFacing);\n            Surface param_23 = Surface(_11122, _11123, _11124, _11125, _11126, _11127, _11128, _11129, _11130, _11131, _11132, _11133, _11134, _11135, _11136, _11137, _11138, _11139, _11140, _11141, _11142, _11143, _11144, _11145, _11146, _11147);\n            LightSample param_24 = _10697;\n            lit += light(param_22, param_23, param_24);\n        }\n        result = lit;\n    }\n    vec3 _10712 = result;\n    vec3 _10713 = _10712 + _11128;\n    result = _10713;\n    vec3 param_25 = _10713;\n    vec3 param_26 = fa_world_pos;\n    vec3 _10719 = fa_shadow_debug(param_25, param_26);\n    result = _10719;\n    vec3 param_27 = _10719;\n    result = fa_pv_debug(param_27);\n    bool _10725 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10732;\n    if (!_10725)\n    {\n        _10732 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10732 = _10725;\n    }\n    if (_10732)\n    {\n        bool _10748;\n        if (_10547)\n        {\n            _10748 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10748 = _10547;\n        }\n        vec4 _10749;\n        if (_10748)\n        {\n            _10749 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _10749 = fa_mesh_fs_params[0];\n        }\n        vec3 _10759 = fa_world_pos - _10749.xyz;\n        float _10765 = dot(_10759, fa_mesh_fs_params[9].xyz);\n        bool _10769 = fa_mesh_fs_params[9].w > 0.5;\n        float _10770;\n        if (_10769)\n        {\n            _10770 = _10765;\n        }\n        else\n        {\n            _10770 = length(_10759);\n        }\n        float _10782 = _10770 - fa_mesh_fs_params[8].x;\n        if (_10782 > 0.0)\n        {\n            float _10791 = fa_mesh_fs_params[7].w * _10782;\n            float tau = _10791 * _10791;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10807;\n                if (_10769)\n                {\n                    _10807 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10765);\n                }\n                else\n                {\n                    bool _10827;\n                    if (_10547)\n                    {\n                        _10827 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _10827 = _10547;\n                    }\n                    vec4 _10828;\n                    if (_10827)\n                    {\n                        _10828 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _10828 = fa_mesh_fs_params[0];\n                    }\n                    _10807 = _10828.y;\n                }\n                float _10847 = mix(_10807, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10770, 0.0, 1.0));\n                float _10851 = fa_world_pos.y - _10847;\n                float _10856 = _10847 - fa_mesh_fs_params[8].z;\n                float _10861 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10864 = _10856 <= 0.0;\n                bool _10865 = !_10864;\n                bool _10871;\n                if (_10865)\n                {\n                    _10871 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10871 = _10864;\n                }\n                float _10872;\n                if (_10871)\n                {\n                    _10872 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10872 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10856, 80.0));\n                }\n                bool _10899;\n                if (_10865)\n                {\n                    _10899 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10899 = _10864;\n                }\n                float _10900;\n                if (_10899)\n                {\n                    _10900 = fa_mesh_fs_params[8].y * _10856;\n                }\n                else\n                {\n                    _10900 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10856, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10925 = _10861 <= 0.0;\n                bool _10932;\n                if (!_10925)\n                {\n                    _10932 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10932 = _10925;\n                }\n                float _10933;\n                if (_10932)\n                {\n                    _10933 = fa_mesh_fs_params[8].y * _10861;\n                }\n                else\n                {\n                    _10933 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10861, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10960;\n                if (abs(_10851) < 0.001000000047497451305389404296875)\n                {\n                    _10960 = _10872;\n                }\n                else\n                {\n                    _10960 = (_10933 - _10900) / _10851;\n                }\n                tau += (_10782 * max(_10960, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_10770 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_28 = result;\n        vec3 _11030 = fa_retro_depth(param_28);\n        result = _11030;\n    }\n    fa_frag_color = vec4(result, _11123);\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_705",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2380",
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
            "inst_name": "_6387",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_705",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2380",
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
            "inst_name": "_6387",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_705",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2380",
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
            "inst_name": "_6387",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_705",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2380",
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
            "inst_name": "_6387",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _659;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0)\n    {\n        _200 = (-1.0) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    vec4 _219 = fa_vt_texel(param);\n    vec2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    vec2 _243 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _246 = fract(uv);\n    vec2 _261 = min(floor((_246 * _243) * vec2(0.0078125)), ceil(_243 * vec2(0.0078125)) - vec2(1.0));\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    vec4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0, 0.0);\n    float _329 = floor(_324 * 0.000244140625);\n    float _334 = _324 - (_329 * 4096.0);\n    float _339 = floor(_334 * 0.015625);\n    vec2 _355 = max(floor(info.yz * exp2(-_329)), vec2(1.0));\n    return vec4((((vec2(_334 - (_339 * 64.0), _339) * 136.0) + vec2(4.0)) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _355 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _412 = dx * info.yz;\n    vec2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _458 = clamp((0.5 * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _488 = dx * tap.zw;\n    vec2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0)\n    {\n        _505 = 4.0 / _501;\n    }\n    else\n    {\n        _505 = 1.0;\n    }\n    return vec4(_488 * _505, _493 * _505);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _547 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _553 = min(_547, vec2(128.0) - _547);\n    vec3 _568 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _578 = bvec3(min(_553.x, _553.y) < 2.0);\n    return vec4(vec3(_578.x ? vec3(0.0).x : _568.x, _578.y ? vec3(0.0).y : _568.y, _578.z ? vec3(0.0).z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _686 = dFdx(i.uv);\n    vec2 _690 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _686;\n        vec2 param_3 = _690;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _686;\n        vec2 param_9 = _690;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _686;\n        vec2 param_13 = _690;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _732.xy, _732.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _743.xy, _743.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _802 = fa_tex_fix(param_21, param_22);\n    vec4 _1956 = base_t;\n    _1956.x = _802.x;\n    _1956.y = _802.y;\n    _1956.z = _802.z;\n    base_t = _1956;\n    vec4 _817 = (_1956 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1888 = i.world_normal;\n    vec2 _1911 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _839 = dFdx(i.uv);\n        vec2 _843 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _839;\n            vec2 param_26 = _843;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _839;\n            vec2 param_32 = _843;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _839;\n            vec2 param_36 = _843;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _882.xy, _882.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _893.xy, _893.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _952 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_952 * 2.0) - vec3(1.0);\n        bool _959 = fa_mesh_fs_params[58].w > 0.5;\n        bool _966;\n        if (_959)\n        {\n            _966 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1911 = m.xy;\n        }\n        else\n        {\n            vec3 _975 = m;\n            vec2 _977 = _975.xy * fa_mesh_fs_params[6].x;\n            vec3 _1965 = _975;\n            _1965.x = _977.x;\n            _1965.y = _977.y;\n            m = _1965;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1965;\n            _1888 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _991 = dFdx(i.uv);\n    vec2 _995 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _991;\n        vec2 param_51 = _995;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _991;\n        vec2 param_57 = _995;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _991;\n        vec2 param_61 = _995;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1034.xy, _1034.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1045.xy, _1045.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1103 = fa_tex_fix(param_69, param_70);\n    vec4 _1969 = mrt;\n    _1969.x = _1103.x;\n    _1969.y = _1103.y;\n    _1969.z = _1103.z;\n    mrt = _1969;\n    vec2 _1129 = dFdx(i.uv);\n    vec2 _1133 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1129;\n        vec2 param_74 = _1133;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1129;\n        vec2 param_80 = _1133;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1129;\n        vec2 param_84 = _1133;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1172.xy, _1172.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1183.xy, _1183.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1243 = fa_tex_fix(param_92, param_93);\n    vec2 _1255 = dFdx(i.uv);\n    vec2 _1259 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1255;\n        vec2 param_97 = _1259;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1255;\n        vec2 param_103 = _1259;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1255;\n        vec2 param_107 = _1259;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1298.xy, _1298.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1309.xy, _1309.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1373 = fa_tex_fix(param_115, param_116);\n    float _1893 = fa_mesh_fs_params[20].x;\n    float _1894 = fa_mesh_fs_params[20].y;\n    float _1897 = fa_mesh_fs_params[20].z;\n    float _1896 = fa_mesh_fs_params[21].w;\n    float _1899 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1893 *= _1243.y;\n            _1894 *= _1243.z;\n            _1896 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1897 *= mrt.x;\n            _1899 *= mrt.w;\n        }\n    }\n    return Surface(_817.xyz, _817.w, _1888, clamp(fa_mesh_fs_params[5].x * _1103.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1103.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1243.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1373), _1893, _1894, fa_mesh_fs_params[21].xyz, _1896, _1897, fa_mesh_fs_params[20].w, _1899, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1911);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1759 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1759 = -_1759;\n    }\n    vec2 param = fa_uv;\n    vec2 _1541 = fa_retro_uv(param);\n    bool _1549 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1557;\n    if (_1549)\n    {\n        _1557 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1557 = _1549;\n    }\n    vec4 _1558;\n    if (_1557)\n    {\n        _1558 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1558 = fa_mesh_fs_params[0];\n    }\n    vec3 _1571 = normalize(_1558.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1759, fa_world_tangent, _1541, fa_vertex_color, _1571, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1759, fa_world_tangent, _1541, fa_vertex_color, _1571, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1586 = normalize(param_3.normal);\n    vec3 _1601 = normalize(vec3(dot(fa_pre_r0, _1586), dot(fa_pre_r1, _1586), dot(fa_pre_r2, _1586)));\n    float _1613 = _1601.z;\n    vec2 e = _1601.xy / vec2((abs(_1601.x) + abs(_1601.y)) + abs(_1613));\n    if (_1613 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1656 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1663;\n    if (_1656)\n    {\n        _1663 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1663 = _1656;\n    }\n    if (_1663)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
