{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
  "slang": "glsl430",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _6851;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _6851 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6851 = uv;\n    }\n    return _6851;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1654 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1661;\n    if (!_1654)\n    {\n        _1661 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1661 = _1654;\n    }\n    bool _1669;\n    if (!_1661)\n    {\n        _1669 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1669 = _1661;\n    }\n    bool _1676;\n    if (!_1669)\n    {\n        _1676 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1676 = _1669;\n    }\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    if (_1683)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1693 = vec4(world_pos, 1.0);\n    float _1699 = dot(fa_mesh_fs_params[16], _1693);\n    if (!(_1699 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1721 = vec2(dot(fa_mesh_fs_params[14], _1693), dot(fa_mesh_fs_params[15], _1693)) / vec2(_1699);\n    int _1725 = int(fa_mesh_fs_params[18].x);\n    int _1729 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1729) + clamp(int(floor(((_1721.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1729 - 1)) * _1725)) + clamp(int(floor(((_1721.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1725 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1805 = fa_cluster_texel(param);\n    return ivec2(int(_1805.x), int(_1805.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6141 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6144 = fwidth(_6141);\n    bool _6147 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6154;\n    if (!_6147)\n    {\n        _6154 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6154 = _6147;\n    }\n    if (_6154)\n    {\n        fa_rt_slope = min(1.5 * _6144, 0.100000001490116119384765625 * _6141);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6169 = fa_cluster_lookup(param);\n    fa_cl_slot = _6169.x;\n    fa_cl_local = _6169.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6428;\n    if (info.x < 0.0)\n    {\n        _6428 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6428 = info.x;\n    }\n    int _6439 = int(_6428);\n    int param = _6439 + (level >> 1);\n    vec4 _6446 = fa_vt_texel(param);\n    vec2 _6451;\n    if ((level & 1) == 0)\n    {\n        _6451 = _6446.xy;\n    }\n    else\n    {\n        _6451 = _6446.zw;\n    }\n    vec2 _6469 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6472 = fract(uv);\n    vec2 _6486 = min(floor((_6472 * _6469) * vec2(0.0078125)), ceil(_6469 * vec2(0.0078125)) - vec2(1.0));\n    int _6502 = (int(_6451.x) + (int(_6486.y) * int(_6451.y))) + int(_6486.x);\n    int param_1 = (_6439 + 8) + (_6502 >> 2);\n    vec4 _6510 = fa_vt_texel(param_1);\n    int _6513 = _6502 & 3;\n    float _6517;\n    if (_6513 == 0)\n    {\n        _6517 = _6510.x;\n    }\n    else\n    {\n        float _6525;\n        if (_6513 == 1)\n        {\n            _6525 = _6510.y;\n        }\n        else\n        {\n            float _6533;\n            if (_6513 == 2)\n            {\n                _6533 = _6510.z;\n            }\n            else\n            {\n                _6533 = _6510.w;\n            }\n            _6525 = _6533;\n        }\n        _6517 = _6525;\n    }\n    float _6547 = max(_6517 - 1.0, 0.0);\n    float _6552 = floor(_6547 * 0.000244140625);\n    float _6557 = _6547 - (_6552 * 4096.0);\n    float _6561 = floor(_6557 * 0.015625);\n    vec2 _6577 = max(floor(info.yz * exp2(-_6552)), vec2(1.0));\n    return vec4((((vec2(_6557 - (_6561 * 64.0), _6561) * 136.0) + vec2(4.0)) + clamp((_6472 * _6577) - (min(floor(_6486 * exp2(float(level) - _6552)), ceil(_6577 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6577 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _6630 = dx * info.yz;\n    vec2 _6635 = dy * info.yz;\n    float _6639 = dot(_6630, _6630);\n    float _6643 = dot(_6635, _6635);\n    float _6664 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6673 = clamp((0.5 * log2(max(max(min(_6639, _6643), max(_6639, _6643) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _6664);\n    float _6676 = floor(_6673);\n    weight = _6673 - _6676;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_6676);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_6676 + 1.0, _6664));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _6703 = dx * tap.zw;\n    vec2 _6708 = dy * tap.zw;\n    float _6716 = max(length(_6703), length(_6708)) * side;\n    float _6720;\n    if (_6716 > 4.0)\n    {\n        _6720 = 4.0 / _6716;\n    }\n    else\n    {\n        _6720 = 1.0;\n    }\n    return vec4(_6703 * _6720, _6708 * _6720);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _6762 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _6768 = min(_6762, vec2(128.0) - _6762);\n    vec3 _6782 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _6790 = bvec3(min(_6768.x, _6768.y) < 2.0);\n    return vec4(vec3(_6790.x ? vec3(0.0).x : _6782.x, _6790.y ? vec3(0.0).y : _6782.y, _6790.z ? vec3(0.0).z : _6782.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _6835 = fa_linear_to_srgb(param);\n        c = _6835;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _6843 = fa_srgb_to_linear(param_1);\n            c = _6843;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _524;\n    if (i.front_facing)\n    {\n        _524 = i.world_normal;\n    }\n    else\n    {\n        _524 = -i.world_normal;\n    }\n    vec3 _548 = normalize(i.world_tangent.xyz - (_524 * dot(_524, i.world_tangent.xyz)));\n    vec3 _575 = normalize(((_548 * m.x) + ((cross(_524, _548) * i.world_tangent.w) * m.y)) + (_524 * m.z));\n    vec3 _578;\n    if (i.front_facing)\n    {\n        _578 = _575;\n    }\n    else\n    {\n        _578 = -_575;\n    }\n    return _578;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _6980 = dFdx(i.uv);\n    vec2 _6984 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _6980;\n        vec2 param_3 = _6984;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _6980;\n        vec2 param_9 = _6984;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7024 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _6980;\n        vec2 param_13 = _6984;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7035 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7024.xy, _7024.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7035.xy, _7035.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7094 = fa_tex_fix(param_21, param_22);\n    vec4 _12385 = base_t;\n    _12385.x = _7094.x;\n    _12385.y = _7094.y;\n    _12385.z = _7094.z;\n    base_t = _12385;\n    vec4 _7108 = (_12385 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12110 = i.world_normal;\n    vec2 _12133 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7128 = dFdx(i.uv);\n        vec2 _7132 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7128;\n            vec2 param_26 = _7132;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7128;\n            vec2 param_32 = _7132;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7171 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7128;\n            vec2 param_36 = _7132;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7182 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7171.xy, _7171.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7182.xy, _7182.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7241 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7241 * 2.0) - vec3(1.0);\n        bool _7248 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7255;\n        if (_7248)\n        {\n            _7255 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7255 = _7248;\n        }\n        if (_7255)\n        {\n            _12133 = m.xy;\n        }\n        else\n        {\n            vec3 _7264 = m;\n            vec2 _7266 = _7264.xy * fa_mesh_fs_params[6].x;\n            vec3 _12394 = _7264;\n            _12394.x = _7266.x;\n            _12394.y = _7266.y;\n            m = _12394;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12394;\n            _12110 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7280 = dFdx(i.uv);\n    vec2 _7284 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7280;\n        vec2 param_51 = _7284;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7280;\n        vec2 param_57 = _7284;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7323 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7280;\n        vec2 param_61 = _7284;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7334 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7323.xy, _7323.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7334.xy, _7334.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7392 = fa_tex_fix(param_69, param_70);\n    vec4 _12398 = mrt;\n    _12398.x = _7392.x;\n    _12398.y = _7392.y;\n    _12398.z = _7392.z;\n    mrt = _12398;\n    vec2 _7416 = dFdx(i.uv);\n    vec2 _7420 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7416;\n        vec2 param_74 = _7420;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7416;\n        vec2 param_80 = _7420;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7459 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7416;\n        vec2 param_84 = _7420;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7470 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7459.xy, _7459.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7470.xy, _7470.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7529 = fa_tex_fix(param_92, param_93);\n    vec2 _7541 = dFdx(i.uv);\n    vec2 _7545 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7541;\n        vec2 param_97 = _7545;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7541;\n        vec2 param_103 = _7545;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _7584 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7541;\n        vec2 param_107 = _7545;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _7595 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7584.xy, _7584.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7595.xy, _7595.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _7665 = fa_tex_fix(param_115, param_116);\n    float _12115 = fa_mesh_fs_params[20].x;\n    float _12116 = fa_mesh_fs_params[20].y;\n    float _12119 = fa_mesh_fs_params[20].z;\n    float _12118 = fa_mesh_fs_params[21].w;\n    float _12121 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12115 *= _7529.y;\n            _12116 *= _7529.z;\n            _12118 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12119 *= mrt.x;\n            _12121 *= mrt.w;\n        }\n    }\n    return Surface(_7108.xyz, _7108.w, _12110, clamp(fa_mesh_fs_params[5].x * _7392.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7392.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7529.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7665), _12115, _12116, fa_mesh_fs_params[21].xyz, _12118, _12119, fa_mesh_fs_params[20].w, _12121, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12133);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _10537 = fa_light_texel(param);\n    vec2 _10542;\n    if ((level & 1) == 0)\n    {\n        _10542 = _10537.xy;\n    }\n    else\n    {\n        _10542 = _10537.zw;\n    }\n    vec2 _10560 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10574 = min(floor((uv * _10560) * vec2(0.0078125)), ceil(_10560 * vec2(0.0078125)) - vec2(1.0));\n    int _10590 = (int(_10542.x) + (int(_10574.y) * int(_10542.y))) + int(_10574.x);\n    int param_1 = (base_levels + 8) + (_10590 >> 2);\n    vec4 _10598 = fa_light_texel(param_1);\n    int _10601 = _10590 & 3;\n    float _10605;\n    if (_10601 == 0)\n    {\n        _10605 = _10598.x;\n    }\n    else\n    {\n        float _10613;\n        if (_10601 == 1)\n        {\n            _10613 = _10598.y;\n        }\n        else\n        {\n            float _10621;\n            if (_10601 == 2)\n            {\n                _10621 = _10598.z;\n            }\n            else\n            {\n                _10621 = _10598.w;\n            }\n            _10613 = _10621;\n        }\n        _10605 = _10613;\n    }\n    float _10635 = max(_10605 - 1.0, 0.0);\n    float _10639 = floor(_10635 * 0.000244140625);\n    float _10644 = _10635 - (_10639 * 4096.0);\n    float _10648 = floor(_10644 * 0.015625);\n    vec2 _10664 = max(floor(g0.yz * exp2(-_10639)), vec2(1.0));\n    return vec4(((vec2(_10644 - (_10648 * 64.0), _10648) * 136.0) + vec2(4.0)) + clamp((uv * _10664) - (min(floor(_10574 * exp2(float(level) - _10639)), ceil(_10664 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _10664);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _10711 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _10711 - 1;\n    vec4 _10716 = fa_light_texel(param);\n    int param_1 = _10711;\n    vec4 _10721 = fa_light_texel(param_1);\n    int param_2 = _10711 + 1;\n    vec4 _10726 = fa_light_texel(param_2);\n    int param_3 = _10711 + 2;\n    vec4 _10731 = fa_light_texel(param_3);\n    int param_4 = _10711 + 3;\n    vec4 _10736 = fa_light_texel(param_4);\n    int param_5 = _10711 + 4;\n    vec4 _10741 = fa_light_texel(param_5);\n    vec4 _10747 = vec4(world, 1.0);\n    float _10754 = dot(_10721, _10747);\n    vec3 _10761 = dFdx(world);\n    vec3 _10764 = dFdy(world);\n    vec2 _10769 = _10736.xy;\n    vec2 _10772 = (vec3(dot(_10716, _10747), _10754, dot(_10726, _10747)).xz * _10769) + vec2(0.5);\n    bool _10776 = any(lessThan(_10772, vec2(0.0)));\n    bool _10783;\n    if (!_10776)\n    {\n        _10783 = any(greaterThan(_10772, vec2(1.0)));\n    }\n    else\n    {\n        _10783 = _10776;\n    }\n    if (_10783)\n    {\n        return;\n    }\n    vec3 _10789 = _10716.xyz;\n    vec3 _10793 = _10726.xyz;\n    vec2 _10801 = _10731.yz;\n    vec2 _10802 = (vec2(dot(_10789, _10761), dot(_10793, _10761)) * _10769) * _10801;\n    vec2 _10818 = (vec2(dot(_10789, _10764), dot(_10793, _10764)) * _10769) * _10801;\n    float _10822 = dot(_10802, _10802);\n    float _10826 = dot(_10818, _10818);\n    vec4 param_6 = _10731;\n    int param_7 = int(_10731.x + 0.5);\n    vec2 param_8 = _10772;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_10822, _10826), max(_10822, _10826) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10736.z - 1.0));\n    vec4 _10859 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _10864 = _10859.xy - vec2(0.5);\n    vec2 _10867 = floor(_10864);\n    ivec2 _10868 = ivec2(_10867);\n    vec2 _10879 = _10864 - _10867;\n    vec4 _10886 = texelFetch(fa_emissive_tex_fa_smp, _10868, 0);\n    vec4 _10894 = texelFetch(fa_emissive_tex_fa_smp, _10868 + ivec2(1, 0), 0);\n    vec4 _10902 = texelFetch(fa_emissive_tex_fa_smp, _10868 + ivec2(0, 1), 0);\n    vec4 _10910 = texelFetch(fa_emissive_tex_fa_smp, _10868 + ivec2(1), 0);\n    ivec2 _10917 = _10868 + ivec2(int(_10731.w + 0.5), 0);\n    vec4 _10919 = texelFetch(fa_emissive_tex_fa_smp, _10917, 0);\n    vec4 _10929 = texelFetch(fa_emissive_tex_fa_smp, _10917 + ivec2(1, 0), 0);\n    vec4 _10939 = texelFetch(fa_emissive_tex_fa_smp, _10917 + ivec2(0, 1), 0);\n    vec4 _10949 = texelFetch(fa_emissive_tex_fa_smp, _10917 + ivec2(1), 0);\n    float _10960 = ((_10886.w * 65280.0) + (_10919.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10969 = ((_10894.w * 65280.0) + (_10929.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10978 = ((_10902.w * 65280.0) + (_10939.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10987 = ((_10910.w * 65280.0) + (_10949.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10994 = _10879.x;\n    float _11002 = _10879.y;\n    float _11005 = _10741.y;\n    float _11020 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_10754 - (_10741.x + (mix(mix(_10960, _10969, _10994), mix(_10978, _10987, _10994), _11002) * _11005))) * _10741.z);\n    if (_11020 <= 0.0)\n    {\n        return;\n    }\n    vec4 _11031 = vec4(_10994);\n    vec4 _11041 = vec4(_11002);\n    vec4 _11042 = mix(mix(_10886, _10894, _11031), mix(_10902, _10910, _11031), _11041);\n    vec4 _11059 = mix(mix(_10919, _10929, _11031), mix(_10939, _10949, _11031), _11041);\n    vec2 _11069 = vec2(1.0) / max(_10769 * _10859.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _11107 = (_11059.xy * 2.0) - vec2(1.0);\n    vec3 _11127 = (normalize(vec3(-((mix(_10969 - _10960, _10987 - _10978, _11002) * _11005) / _11069.x), 1.0, -((mix(_10978 - _10960, _10987 - _10969, _10994) * _11005) / _11069.y))) * sqrt(max(1.0 - dot(_11107, _11107), 0.0))) + vec3(_11107.x, 0.0, _11107.y);\n    vec3 _11152;\n    if (_10736.w > 0.5)\n    {\n        vec3 param_10 = _11042.xyz;\n        float param_11 = 1.0;\n        vec3 _11159 = fa_tex_fix(param_10, param_11);\n        _11152 = _11159;\n    }\n    else\n    {\n        _11152 = _11042.xyz;\n    }\n    vec3 _11165 = vec3(_11020);\n    s.albedo = mix(s.albedo, _11152, _11165);\n    s.normal = normalize(mix(s.normal, normalize(((_10789 * _11127.x) + (_10721.xyz * _11127.y)) + (_10793 * _11127.z)), _11165));\n    s.roughness = mix(s.roughness, _11059.z, _11020);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1885 = rect.zw - rect.xy;\n    vec2 _1889 = _1885 * atlas;\n    vec2 _1893 = ddx * _1889;\n    vec2 _1897 = ddy * _1889;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1885), clamp(0.5 * log2(max(max(dot(_1893, _1893), dot(_1897, _1897)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1930 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1937;\n    if (!_1930)\n    {\n        _1937 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1937 = _1930;\n    }\n    if (_1937)\n    {\n        return;\n    }\n    vec3 _1943 = dFdx(world_pos);\n    vec3 _1946 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1950 = fa_cluster_texel(param);\n    int _1954 = int(_1950.w);\n    if (_1954 < 1)\n    {\n        return;\n    }\n    int _1964 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1964;\n    vec4 _1968 = fa_light_texel(param_1);\n    vec2 _1971 = _1968.yz;\n    int _1975 = int(_1968.w);\n    int param_2 = _1964 + 1;\n    vec4 _1980 = fa_light_texel(param_2);\n    float _1981 = _1980.x;\n    int _1987 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1991 = int(_1950.z);\n    vec3 _2256;\n    for (int k = 0; k < _1954; k++)\n    {\n        int _2004 = _1991 + k;\n        int param_3 = _1975 + (_2004 >> 2);\n        int _2021 = (_1964 + 2) + (int(fa_light_texel(param_3)[_2004 & 3]) * 7);\n        int param_4 = _2021 + 6;\n        vec4 _2026 = fa_light_texel(param_4);\n        if (((int(_2026.w + 0.5) >> _1987) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2021;\n        vec4 _2041 = fa_light_texel(param_5);\n        int param_6 = _2021 + 1;\n        vec4 _2046 = fa_light_texel(param_6);\n        int param_7 = _2021 + 2;\n        vec4 _2051 = fa_light_texel(param_7);\n        vec3 _2054 = _2041.xyz;\n        float _2059 = dot(_2054, world_pos) + _2041.w;\n        vec3 _2061 = _2046.xyz;\n        float _2066 = dot(_2061, world_pos) + _2046.w;\n        vec3 _2068 = _2051.xyz;\n        float _2073 = dot(_2068, world_pos) + _2051.w;\n        bool _2078 = abs(_2059) > 0.5;\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2066) > 0.5;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        bool _2094;\n        if (!_2086)\n        {\n            _2094 = abs(_2073) > 0.5;\n        }\n        else\n        {\n            _2094 = _2086;\n        }\n        if (_2094)\n        {\n            continue;\n        }\n        float _2109 = clamp(dot(geo_normal, normalize(_2068)) * _2026.z, 0.0, 1.0);\n        if (_2109 <= 0.0)\n        {\n            continue;\n        }\n        float _2129 = (clamp((0.5 - abs(_2073)) * 10.0, 0.0, 1.0) * _2109) * _2026.x;\n        vec2 _2137 = vec2(_2059 + 0.5, 0.5 - _2066);\n        vec2 _2147 = vec2(dot(_2054, _1943), dot(_2061, _1943));\n        vec2 _2157 = vec2(dot(_2054, _1946), dot(_2061, _1946));\n        int param_8 = _2021 + 5;\n        vec4 _2162 = fa_light_texel(param_8);\n        int param_9 = _2021 + 3;\n        vec4 _2167 = fa_light_texel(param_9);\n        int param_10 = _2021 + 4;\n        vec4 _2172 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2162.xyz;\n        bool _2182 = _2167.z > _2167.x;\n        if (_2182)\n        {\n            vec4 param_11 = _2167;\n            vec2 param_12 = _2137;\n            vec2 param_13 = _1971;\n            vec2 param_14 = _2147;\n            vec2 param_15 = _2157;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1981 > 0.5) && (_1981 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2208 = fa_dc_to_linear(param_16);\n                vec4 _12211 = tx;\n                _12211.x = _2208.x;\n                _12211.y = _2208.y;\n                _12211.z = _2208.z;\n                tx = _12211;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2129 * tex_a) * _2162.w, 0.0, 1.0)));\n        if (_2172.z > _2172.x)\n        {\n            vec4 param_17 = _2172;\n            vec2 param_18 = _2137;\n            vec2 param_19 = _1971;\n            vec2 param_20 = _2147;\n            vec2 param_21 = _2157;\n            vec4 _2252 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1981 > 1.5)\n            {\n                vec3 param_22 = _2252.xyz;\n                vec3 _2262 = fa_dc_to_srgb(param_22);\n                _2256 = _2262;\n            }\n            else\n            {\n                _2256 = _2252.xyz;\n            }\n            vec3 _2271 = (_2256 * 2.0) - vec3(1.0);\n            vec2 _2276 = _2271.xy * _2026.y;\n            vec3 _2298 = (normalize(_2054) * _2276.x) + (normalize(_2061) * _2276.y);\n            vec3 _2301 = normalize(normal);\n            normal = normalize(mix(_2301, normalize((_2301 * max(_2271.z, 0.0500000007450580596923828125)) + (_2298 - (_2301 * dot(_2301, _2298)))), vec3(clamp(_2129 * (_2182 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8000 = ix < org.x;\n    bool _8009;\n    if (!_8000)\n    {\n        _8009 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8009 = _8000;\n    }\n    bool _8017;\n    if (!_8009)\n    {\n        _8017 = iz < org.y;\n    }\n    else\n    {\n        _8017 = _8009;\n    }\n    bool _8026;\n    if (!_8017)\n    {\n        _8026 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8026 = _8017;\n    }\n    if (_8026)\n    {\n        return 0.0;\n    }\n    int _8036 = ((ix & 31) * 32) + (iz & 31);\n    int _8041 = base + (_8036 >> 2);\n    vec4 _8052 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8041 & 1023, _8041 >> 10), 0);\n    int _8055 = _8036 & 3;\n    float _8059;\n    if (_8055 == 0)\n    {\n        _8059 = _8052.x;\n    }\n    else\n    {\n        float _8067;\n        if (_8055 == 1)\n        {\n            _8067 = _8052.y;\n        }\n        else\n        {\n            float _8075;\n            if (_8055 == 2)\n            {\n                _8075 = _8052.z;\n            }\n            else\n            {\n                _8075 = _8052.w;\n            }\n            _8067 = _8075;\n        }\n        _8059 = _8067;\n    }\n    return float(y < (_8059 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8105 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8110 = _8105.xz - vec2(0.5);\n    vec2 _8113 = floor(_8110);\n    vec2 _8117 = _8110 - _8113;\n    int _8121 = int(_8113.x);\n    int _8125 = int(_8113.y);\n    int _8129 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8137 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8121;\n    int param_1 = _8125;\n    float _8145 = _8105.y;\n    float param_2 = _8145;\n    int param_3 = _8129;\n    ivec2 param_4 = _8137;\n    int _8153 = _8121 + 1;\n    int param_5 = _8153;\n    int param_6 = _8125;\n    float param_7 = _8145;\n    int param_8 = _8129;\n    ivec2 param_9 = _8137;\n    int _8167 = _8125 + 1;\n    int param_10 = _8121;\n    int param_11 = _8167;\n    float param_12 = _8145;\n    int param_13 = _8129;\n    ivec2 param_14 = _8137;\n    int param_15 = _8153;\n    int param_16 = _8167;\n    float param_17 = _8145;\n    int param_18 = _8129;\n    ivec2 param_19 = _8137;\n    float _8197 = _8117.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8197), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8197), _8117.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7787 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7797 = _7787 + vec3(dot(_7787, _7787.yzx + vec3(33.3300018310546875)));\n    return fract((_7797.x + _7797.y) * _7797.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _7811 = floor(p);\n    vec2 _7814 = fract(p);\n    vec2 _7822 = (_7814 * _7814) * (vec2(3.0) - (_7814 * 2.0));\n    vec2 _7827 = mod(_7811, vec2(period));\n    vec2 _7834 = mod(_7811 + vec2(1.0), vec2(period));\n    vec2 param = _7827;\n    vec2 param_1 = vec2(_7834.x, _7827.y);\n    float _7846 = _7822.x;\n    vec2 param_2 = vec2(_7827.x, _7834.y);\n    vec2 param_3 = _7834;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7846), mix(fa_hash21(param_2), fa_hash21(param_3), _7846), _7822.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _7889 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7889 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _7897 = xz * 3.0;\n    vec2 _7903 = mod(floor(_7897), vec2(3840.0));\n    vec2 param = _7903 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _7921 = fract(_7897) - vec2(0.5);\n    vec2 param_1 = _7903 + vec2(3.0);\n    vec2 param_2 = _7903 + vec2(29.0);\n    vec2 _7939 = _7921 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _7903 + vec2(17.0);\n    float _7951 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _7954 = length(_7939);\n    float _7959 = _7954 - (_7951 * 0.3499999940395355224609375);\n    return (_7939 / vec2(max(_7954, 9.9999997473787516355514526367188e-05))) * ((sin(_7959 * 70.0) * (((1.0 - _7951) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7959)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_7921.x), abs(_7921.y))))) * _7889);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8213 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8213;\n    float _8217 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8217;\n    float _8221 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8221;\n    if (((_8213 <= 0.0) && (_8217 <= 0.0)) && (_8221 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8239 = 1.0 - fa_shelter(param);\n    float _8241 = wet;\n    float _8242 = _8241 * _8239;\n    wet = _8242;\n    float _8244 = snow;\n    float _8245 = _8244 * _8239;\n    snow = _8245;\n    float _8247 = pud;\n    float _8248 = _8247 * _8239;\n    pud = _8248;\n    if (((_8242 <= 0.0) && (_8245 <= 0.0)) && (_8248 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8263 = s.normal;\n    float _8267 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8263).y);\n    float _8270 = s.metallic;\n    float _8272 = 1.0 - clamp(_8270, 0.0, 1.0);\n    float _8276 = 1.0 - _8267;\n    float _8277 = wet * _8276;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8277) * _8272));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8277);\n    float _8300 = (0.300000011920928955078125 * _8277) * _8272;\n    if (_8300 > s.clearcoat)\n    {\n        s.clearcoat = _8300;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8313;\n    if (pud > 0.0)\n    {\n        _8313 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8313 = 0.0;\n    }\n    if (_8313 > 0.0)\n    {\n        vec2 _8331 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8331 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8331 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8365 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8313) * _8276;\n        if (_8365 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8365));\n            float _8380 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8380 > 0.0)\n            {\n                vec2 param_5 = _8331;\n                float param_6 = _8380;\n                float param_7 = fa_footprint;\n                vec2 _8392 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8392.x, 0.0, _8392.y) * _8365);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8365));\n            s.metallic *= (1.0 - _8365);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8365);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8365);\n            s.clearcoat = max(s.clearcoat, _8365);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8267 * 0.949999988079071044921875));\n    s.metallic *= _8276;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8267);\n    s.clearcoat *= _8276;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9100 = float(3 << rootLevel);\n    float span = _9100;\n    vec3 _9106 = floor(rel / vec3(_9100));\n    bool _9109 = any(lessThan(_9106, vec3(0.0)));\n    bool _9117;\n    if (!_9109)\n    {\n        _9117 = any(greaterThanEqual(_9106, dims));\n    }\n    else\n    {\n        _9117 = _9109;\n    }\n    if (_9117)\n    {\n        return 0;\n    }\n    int _9137 = int((_9106.x + (dims.x * (_9106.y + (dims.y * _9106.z)))) + 0.5);\n    int param = base + (_9137 / 4);\n    int code = int(fa_light_texel(param)[_9137 & 3]);\n    vec3 org = _9106 * span;\n    int _9155 = rootLevel + 2;\n    for (int k = 0; (k < _9155) && (code > 0); k++)\n    {\n        float _9168 = span;\n        float _9169 = _9168 * 0.5;\n        span = _9169;\n        vec3 _9171 = org;\n        vec3 _9176 = step(_9171 + vec3(_9169), rel);\n        org = _9171 + (_9176 * _9169);\n        int _9194 = int(((_9176.x + (2.0 * _9176.y)) + (4.0 * _9176.z)) + 0.5);\n        int param_1 = (base + code) + (_9194 / 4);\n        code = int(fa_light_texel(param_1)[_9194 & 3]);\n    }\n    int _9211;\n    if (code < 0)\n    {\n        _9211 = -code;\n    }\n    else\n    {\n        _9211 = 0;\n    }\n    return _9211;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5561 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5564 = _5561.x;\n    float _5566 = _5561.z;\n    vec2 e = vec2(_5564, _5566);\n    if (_5561.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5566)) * ((_5564 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5564)) * ((_5566 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9226 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9234 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9242 = fa_light_texel(param_2);\n    float _9246 = max(_9226.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9254 = (fa_world_pos - _9226.xyz) / vec3(_9246);\n    int _9261 = region + int(_9242.x + 0.5);\n    int param_3 = _9261;\n    vec3 param_4 = _9254;\n    vec3 param_5 = _9234.xyz;\n    int param_6 = int(_9234.w + 0.5);\n    int _9275 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9275 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9289 = _9254 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9293 = _9261 + _9275;\n    int param_7 = _9293;\n    vec4 _9295 = fa_light_texel(param_7);\n    bool _9299 = _9295.x < 0.0;\n    int _9302;\n    if (_9299)\n    {\n        _9302 = min(int(_9295.y + 0.5), 8);\n    }\n    else\n    {\n        _9302 = 1;\n    }\n    float _9316 = 0.3257350027561187744140625 * n.y;\n    float _9320 = 0.3257350027561187744140625 * n.z;\n    float _9324 = 0.3257350027561187744140625 * n.x;\n    float _9331 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9338 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9347 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9354 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9367 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9377 = 8 + int(_9242.w);\n    int _9389;\n    float _9545;\n    float _9558;\n    float _9572;\n    for (int i = 0; i < _9302; i++)\n    {\n        if (_9299)\n        {\n            int param_8 = (_9293 + 1) + (i / 4);\n            _9389 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9389 = _9275;\n        }\n        vec4 brick = _9295;\n        if (_9299)\n        {\n            int param_9 = _9261 + _9389;\n            brick = fa_light_texel(param_9);\n        }\n        int _9422 = int(brick.x + 0.5);\n        int _9425 = _9422 & 15;\n        float _9429 = float(1 << _9425);\n        bool _9432 = !_9299;\n        bool _9438;\n        if (_9432)\n        {\n            _9438 = (_9422 & 16) != 0;\n        }\n        else\n        {\n            _9438 = _9432;\n        }\n        bool _9442 = (_9422 & 32) != 0;\n        vec3 spot = _9254;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9299)\n        {\n            vec3 _9451 = spot;\n            vec3 _9460 = clamp(_9451, brick.yzw, brick.yzw + vec3(3.0 * _9429));\n            float _9467 = 1.0 - (length(_9451 - _9460) / _9429);\n            within = _9467;\n            spot = _9460;\n            if (!(_9467 > 0.0))\n            {\n                continue;\n            }\n            float _9477 = 1.0 - within;\n            pull = within / max(_9477 * _9477, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9246 * _9429;\n            info.x = float(_9425);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9504 = (spot - brick.yzw) / vec3(_9429);\n        vec3 _9507 = floor(_9504);\n        vec3 _9508 = clamp(_9507, vec3(0.0), vec3(2.0));\n        vec3 _9513 = clamp(_9504 - _9508, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _9377; k++)\n        {\n            float _9531 = float(k & 1);\n            float _9535 = float((k >> 1) & 1);\n            float _9539 = float((k >> 2) & 1);\n            if (_9531 > 0.5)\n            {\n                _9545 = _9513.x;\n            }\n            else\n            {\n                _9545 = 1.0 - _9513.x;\n            }\n            if (_9535 > 0.5)\n            {\n                _9558 = _9513.y;\n            }\n            else\n            {\n                _9558 = 1.0 - _9513.y;\n            }\n            if (_9539 > 0.5)\n            {\n                _9572 = _9513.z;\n            }\n            else\n            {\n                _9572 = 1.0 - _9513.z;\n            }\n            float w = (_9545 * _9558) * _9572;\n            vec3 _9586 = _9508 + vec3(_9531, _9535, _9539);\n            int _9599 = int(((_9586.x + (4.0 * _9586.y)) + (16.0 * _9586.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9261 + _9389) + 1) + (_9599 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9619 = int(blocks[_9599 & 3]);\n            if (_9619 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9619 < 0))\n            {\n                continue;\n            }\n            vec2 _9646 = vec2(float(_9619 % 102) * 10.0, 1024.0 + (float(_9619 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9442)\n            {\n                vec2 param_11 = _9646 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9669 = ((_9289 - (brick.yzw + (_9586 * _9429))) * _9246) - moved;\n            float _9672 = length(_9669);\n            if (_9672 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9681 = _9669 / vec3(_9672);\n                float _9688 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9681, n)) * 0.5);\n                w *= (_9688 * _9688);\n                if (!_9438)\n                {\n                    vec3 param_12 = _9681;\n                    vec2 param_13 = (_9646 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9709 = fa_gi_fetch(param_13);\n                    float _9716 = min(_9672 / _9242.y, 1.0);\n                    float _9719 = _9709.x;\n                    if (_9716 > _9719)\n                    {\n                        float _9732 = max(_9709.y - (_9719 * _9719), 0.0);\n                        float _9737 = _9716 - _9719;\n                        float _9746 = _9732 / max(_9732 + (_9737 * _9737), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9746 * _9746) * _9746);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9646 + vec2(0.5, 10.5);\n            vec4 _9766 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9646 + vec2(1.5, 10.5);\n            vec4 _9771 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9646 + vec2(2.5, 10.5);\n            vec4 _9776 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9646 + vec2(3.5, 10.5);\n            vec4 _9781 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9646 + vec2(4.5, 10.5);\n            vec4 _9786 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9646 + vec2(5.5, 10.5);\n            vec4 _9791 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9646 + vec2(6.5, 10.5);\n            here += ((((((((((_9766.xyz * 0.2820948064327239990234375) + (vec3(_9766.w, _9771.xy) * _9316)) + (vec3(_9771.zw, _9776.x) * _9320)) + (_9776.yzw * _9324)) + (_9781.xyz * _9331)) + (vec3(_9781.w, _9786.xy) * _9338)) + (vec3(_9786.zw, _9791.x) * _9347)) + (_9791.yzw * _9354)) + (fa_gi_fetch(param_20).xyz * _9367)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9882 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9882 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9882 / total));\n        weights += _9882;\n        if (_9432 || (_9882 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9507, vec3(1.0)), 2.0);\n        }\n        if (_9299 && (_9882 > strongest))\n        {\n            strongest = _9882;\n            spacing = _9246 * _9429;\n            info.x = float(_9425);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9242.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9956 = !moving;\n    bool _9963;\n    if (_9956)\n    {\n        _9963 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9963 = _9956;\n    }\n    if (_9963)\n    {\n        return;\n    }\n    vec4 _9968 = slot;\n    float _9970 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9968;\n    spacing = _9970;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9979 = left * layer.w;\n    bool _9982 = !(left > 0.001000000047497451305389404296875);\n    bool _9989;\n    if (!_9982)\n    {\n        _9989 = !(_9979 > 0.0);\n    }\n    else\n    {\n        _9989 = _9982;\n    }\n    if (_9989)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9979);\n    left -= _9979;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10007 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _10012 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _10012) && (i < 8); i++)\n    {\n        int param = _10007;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10055 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10055;\n        if (!(_10055.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10012 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5541 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5541;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5657 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5662 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5657 > 0.0005000000237487256526947021484375)\n    {\n        if (_5662)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5657;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5657;\n        }\n    }\n    bool _5713 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5713)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5744 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5744)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5662 || _5713) || _5744)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8481 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8486 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8491 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8496 = fa_light_texel(param_3);\n    bool _8499 = _8496.z < 0.5;\n    bool _8507;\n    if (!_8499)\n    {\n        _8507 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8507 = _8499;\n    }\n    if (_8507)\n    {\n        return vec3(0.0);\n    }\n    float _8514 = max(_8481.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8517 = _8486.xyz;\n    vec3 _8521 = _8481.xyz;\n    vec3 _8525 = (fa_world_pos - _8521) / vec3(_8514);\n    vec3 _8534 = min(_8525 + vec3(0.5), (_8517 - vec3(0.5)) - _8525);\n    float _8543 = min(_8534.x, min(_8534.y, _8534.z));\n    if (!(_8543 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8558 = _8517 - vec3(1.0);\n    vec3 _8559 = clamp(_8525, vec3(0.0), _8558);\n    vec3 _8567 = min(floor(_8559), max(_8517 - vec3(2.0), vec3(0.0)));\n    vec3 _8571 = _8559 - _8567;\n    vec3 _8583 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8514));\n    int _8588 = int(_8491.y + 0.5);\n    float _8593 = 0.3257350027561187744140625 * n.y;\n    float _8597 = 0.3257350027561187744140625 * n.z;\n    float _8601 = 0.3257350027561187744140625 * n.x;\n    float _8608 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8615 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8624 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8631 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8644 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8651 = 8 + int(_8496.w);\n    float _8678;\n    float _8691;\n    float _8705;\n    for (int k = 0; k < _8651; k++)\n    {\n        float _8664 = float(k & 1);\n        float _8668 = float((k >> 1) & 1);\n        float _8672 = float((k >> 2) & 1);\n        if (_8664 > 0.5)\n        {\n            _8678 = _8571.x;\n        }\n        else\n        {\n            _8678 = 1.0 - _8571.x;\n        }\n        if (_8668 > 0.5)\n        {\n            _8691 = _8571.y;\n        }\n        else\n        {\n            _8691 = 1.0 - _8571.y;\n        }\n        if (_8672 > 0.5)\n        {\n            _8705 = _8571.z;\n        }\n        else\n        {\n            _8705 = 1.0 - _8571.z;\n        }\n        float _8715 = (_8678 * _8691) * _8705;\n        if (!(_8715 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8728 = min(_8567 + vec3(_8664, _8668, _8672), _8558);\n        int _8748 = int(((_8491.x + _8728.x) + (_8486.x * (_8728.y + (_8486.y * _8728.z)))) + 0.5);\n        vec2 _8762 = vec2(float(_8748 % _8588) * 10.0, 1024.0 + (float(_8748 / _8588) * 11.0));\n        vec2 param_4 = _8762 + vec2(9.5, 10.5);\n        vec4 _8770 = fa_gi_fetch(param_4);\n        bool _8773 = _8770.y < 0.5;\n        bool _8782;\n        if (!_8773)\n        {\n            _8782 = _8770.x > _8496.y;\n        }\n        else\n        {\n            _8782 = _8773;\n        }\n        if (_8782)\n        {\n            continue;\n        }\n        vec3 _8794 = _8583 - (_8521 + (_8728 * _8514));\n        float _8797 = length(_8794);\n        vec3 _8803 = _8794 / vec3(max(_8797, 9.9999997473787516355514526367188e-05));\n        float _8813 = max(9.9999997473787516355514526367188e-05, (dot(-_8803, n) + 1.0) * 0.5);\n        float w = _8715 * (_8813 * _8813);\n        vec3 param_5 = _8803;\n        vec2 param_6 = (_8762 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8833 = fa_gi_fetch(param_6);\n        float _8840 = _8797 / max(_8491.z, 9.9999997473787516355514526367188e-05);\n        float _8843 = _8833.x;\n        if (_8840 > _8843)\n        {\n            float _8856 = max(_8833.y - (_8843 * _8843), 0.0);\n            float _8861 = _8840 - _8843;\n            float _8870 = _8856 / max(_8856 + (_8861 * _8861), 9.9999999600419720025001879548654e-13);\n            w *= ((_8870 * _8870) * _8870);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8762 + vec2(0.5, 10.5);\n        vec2 param_8 = _8762 + vec2(1.5, 10.5);\n        vec2 param_9 = _8762 + vec2(2.5, 10.5);\n        vec2 param_10 = _8762 + vec2(3.5, 10.5);\n        vec2 param_11 = _8762 + vec2(4.5, 10.5);\n        vec2 param_12 = _8762 + vec2(5.5, 10.5);\n        vec2 param_13 = _8762 + vec2(6.5, 10.5);\n        vec2 param_14 = _8762 + vec2(7.5, 10.5);\n        vec2 param_15 = _8762 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8593)) + (fa_gi_fetch(param_9).xyz * _8597)) + (fa_gi_fetch(param_10).xyz * _8601)) + (fa_gi_fetch(param_11).xyz * _8608)) + (fa_gi_fetch(param_12).xyz * _8615)) + (fa_gi_fetch(param_13).xyz * _8624)) + (fa_gi_fetch(param_14).xyz * _8631)) + (fa_gi_fetch(param_15).xyz * _8644)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8543 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8997;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _8997 = _8496.x;\n    }\n    else\n    {\n        _8997 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8491.w * _8997);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _9017 = fa_mesh_fs_params[71].x > 0.0;\n    bool _9025;\n    if (_9017)\n    {\n        _9025 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _9025 = _9017;\n    }\n    vec4 _9026;\n    if (_9025)\n    {\n        _9026 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _9026 = fa_mesh_fs_params[0];\n    }\n    vec3 _9038 = normalize(_9026.xyz - fa_world_pos);\n    int _9043 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9048 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9048) && (k < 8); k++)\n    {\n        int param = _9043 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9038;\n        vec3 _9073 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9078 = param_3 * left;\n        acc += (_9073 * _9078);\n        left -= _9078;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _10356 = 1.0 - fa_pv_cover;\n    float left = _10356;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_10356 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _10371 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10371;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10412 = vec4(fa_world_pos, 1.0);\n        vec2 _10431 = vec2(dot(fa_mesh_fs_params[26], _10412), dot(fa_mesh_fs_params[27], _10412)) / vec2(max(dot(fa_mesh_fs_params[28], _10412), 9.9999997473787516355514526367188e-05));\n        float _10440;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10440 = (_10431.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10440 = 0.5 - (_10431.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10431.x * 0.5) + 0.5, _10440) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6071;\n    if (fa_lm.z > 0.5)\n    {\n        _6071 = 0.0;\n    }\n    else\n    {\n        _6071 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6087 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6071 >= 1.0) && (!_6087))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6102 = fa_light_texel(param_1);\n    bool _6117;\n    if (_6087)\n    {\n        _6117 = (int(_6102.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6117 = _6087;\n    }\n    if (_6117)\n    {\n        return 0.0;\n    }\n    bool _6122 = _6071 < 1.0;\n    bool _6128;\n    if (_6122)\n    {\n        _6128 = _6102.w > 0.5;\n    }\n    else\n    {\n        _6128 = _6122;\n    }\n    return _6128 ? _6071 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _884 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _897 = (c - (ru * hx)) - p;\n        vec3 _903 = ru * (2.0 * hx);\n        float _909 = max(dot(_903, _903), 9.9999999392252902907785028219223e-09);\n        float _913 = dot(_897, _903);\n        float t = clamp((-_913) / _909, 0.0, 1.0);\n        if (_884)\n        {\n            float _928 = dot(r, _903);\n            float _934 = _909 - (_928 * _928);\n            if (abs(_934) > (9.9999997473787516355514526367188e-06 * _909))\n            {\n                t = clamp(((dot(r, _897) * _928) - _913) / _934, 0.0, 1.0);\n            }\n        }\n        return (p + _897) + (_903 * t);\n    }\n    vec3 q = p;\n    float _966 = dot(r, axis);\n    bool _974;\n    if (_884)\n    {\n        _974 = abs(_966) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _974 = _884;\n    }\n    if (_974)\n    {\n        float _984 = dot(c - p, axis) / _966;\n        if (_984 > 0.0)\n        {\n            q = p + (r * _984);\n        }\n    }\n    vec3 _997 = q - c;\n    vec2 xy = vec2(dot(_997, ru), dot(_997, uu));\n    if (shape > 0.5)\n    {\n        float _1012 = length(xy);\n        if (_1012 > hx)\n        {\n            xy *= (hx / _1012);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _803 = dot(d, right);\n    float _807 = dot(d, up);\n    float _818;\n    if (((_803 * _803) + (_807 * _807)) > 1.0000000133514319600180897396058e-10)\n    {\n        _818 = atan(_807, _803) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _818 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_818 - floor(_818)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _590 = abs(d);\n    float _592 = _590.x;\n    float _594 = _590.y;\n    bool _595 = _592 >= _594;\n    bool _603;\n    if (_595)\n    {\n        _603 = _592 >= _590.z;\n    }\n    else\n    {\n        _603 = _595;\n    }\n    int _604;\n    if (_603)\n    {\n        _604 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _617;\n        if (_594 >= _590.z)\n        {\n            _617 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _617 = (d.z > 0.0) ? 4 : 5;\n        }\n        _604 = _617;\n    }\n    return _604;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1050 = fa_light_base(param);\n    bool _1054 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1050;\n    vec4 _1058 = fa_light_texel(param_1);\n    int param_2 = _1050 + 1;\n    vec4 _1063 = fa_light_texel(param_2);\n    float _1066 = _1063.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1076 = _1054 && (_1066 > 2.5);\n    fa_light_is_area = _1076;\n    bool _1078 = _1066 < 0.5;\n    vec3 l;\n    if (_1078)\n    {\n        l = normalize(_1058.xyz);\n        if (_1054)\n        {\n            int param_3 = _1050 + 6;\n            vec4 _1092 = fa_light_texel(param_3);\n            if (_1092.z > 0.5)\n            {\n                int param_4 = _1050 + 4;\n                vec4 _1102 = fa_light_texel(param_4);\n                int param_5 = _1050 + 5;\n                vec4 _1107 = fa_light_texel(param_5);\n                vec2 param_6 = _1092.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1102.xyz) * _1102.w, (-dot(world_pos, _1107.xyz)) * _1107.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1137 = _1058.xyz;\n        vec3 _1139 = _1137 - world_pos;\n        vec3 to_light = _1139;\n        float _1142 = length(_1139);\n        float reach = _1142;\n        bool front = true;\n        if (_1076)\n        {\n            int param_8 = _1050 + 7;\n            reach = max(_1142 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1050 + 4;\n            vec4 _1166 = fa_light_texel(param_9);\n            int param_10 = _1050 + 5;\n            vec4 _1171 = fa_light_texel(param_10);\n            int param_11 = _1050 + 6;\n            vec4 _1176 = fa_light_texel(param_11);\n            float _1177 = _1176.w;\n            int param_12 = _1050 + 2;\n            vec3 _1184 = normalize(fa_light_texel(param_12).xyz);\n            bool _1186 = _1177 > 1.5;\n            bool _1194;\n            if (!_1186)\n            {\n                _1194 = dot(_1184, to_light) < 0.0;\n            }\n            else\n            {\n                _1194 = _1186;\n            }\n            front = _1194;\n            vec3 r = vec3(0.0);\n            bool _1200 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1211;\n            if (_1200)\n            {\n                _1211 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1211 = _1200;\n            }\n            vec4 _1212;\n            if (_1211)\n            {\n                _1212 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1212 = fa_mesh_fs_params[0];\n            }\n            vec3 _1225 = _1212.xyz - world_pos;\n            bool _1229 = dot(n, n) > 0.5;\n            bool _1237;\n            if (_1229)\n            {\n                _1237 = dot(_1225, _1225) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1237 = _1229;\n            }\n            if (_1237)\n            {\n                r = reflect(-normalize(_1225), normalize(n));\n            }\n            vec3 param_13 = _1137;\n            vec3 param_14 = _1184;\n            vec3 param_15 = _1166.xyz;\n            vec3 param_16 = _1171.xyz;\n            float param_17 = _1166.w;\n            float param_18 = _1171.w;\n            float param_19 = _1177;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1273 = length(to_light);\n        dist = _1273;\n        l = to_light / vec3(max(_1273, 9.9999997473787516355514526367188e-05));\n        float _1287 = reach / max(_1058.w, 0.001000000047497451305389404296875);\n        float _1293 = clamp(1.0 - (_1287 * _1287), 0.0, 1.0);\n        float _1295;\n        if (front)\n        {\n            _1295 = _1293 * _1293;\n        }\n        else\n        {\n            _1295 = 0.0;\n        }\n        atten = _1295;\n        bool _1306 = _1066 < 2.5;\n        if ((_1066 > 1.5) && _1306)\n        {\n            int param_22 = _1050 + 2;\n            vec4 _1314 = fa_light_texel(param_22);\n            float _1324 = _1314.w;\n            int param_23 = _1050 + 3;\n            vec4 _1329 = fa_light_texel(param_23);\n            float _1330 = _1329.x;\n            float cos_inner = _1330;\n            if (_1330 > 1.5)\n            {\n                cos_inner = mix(_1324, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1324, cos_inner, dot(-l, normalize(_1314.xyz)));\n        }\n        if (_1054 && (_1066 < 1.5))\n        {\n            int param_24 = _1050 + 6;\n            vec4 _1354 = fa_light_texel(param_24);\n            if (_1354.z > 0.5)\n            {\n                vec3 _1362 = -to_light;\n                int param_25 = _1050 + 4;\n                int param_26 = _1050 + 5;\n                vec3 _1376 = fa_light_texel(param_25).xyz;\n                vec3 _1380 = fa_light_texel(param_26).xyz;\n                vec3 _1389 = vec3(dot(_1362, _1376), dot(_1362, _1380), dot(_1362, cross(_1376, _1380)));\n                vec3 param_27 = _1389;\n                int _1393 = fa_cube_face(param_27);\n                int param_28 = _1393;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1420 = vec2(dot(_1389, cross(param_29, param_30)), dot(_1389, param_30)) / vec2(max(dot(_1389, param_29), 9.9999997473787516355514526367188e-05));\n                int _1424 = _1393 / 3;\n                vec2 param_31 = _1354.xy + (vec2(float(_1393 - (_1424 * 3)), float(_1424)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1420.x), 0.5 - (0.5 * _1420.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1050 + 7;\n            vec4 _1454 = fa_light_texel(param_33);\n            if (_1454.z > 0.5)\n            {\n                int param_34 = _1050 + 2;\n                int param_35 = _1050 + 4;\n                int param_36 = _1050 + 5;\n                vec2 param_37 = _1454.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1054 && _1306)\n            {\n                int param_42 = _1050 + 6;\n                vec4 _1501 = fa_light_texel(param_42);\n                int param_43 = _1050 + 7;\n                vec4 _1506 = fa_light_texel(param_43);\n                bool _1509 = _1501.z > 0.5;\n                bool _1516;\n                if (!_1509)\n                {\n                    _1516 = _1506.z > 0.5;\n                }\n                else\n                {\n                    _1516 = _1509;\n                }\n                if (_1516)\n                {\n                    int param_44 = _1050 + 2;\n                    vec4 _1523 = fa_light_texel(param_44);\n                    vec3 _1527 = normalize(_1523.xyz);\n                    int param_45 = _1050 + 4;\n                    vec4 _1532 = fa_light_texel(param_45);\n                    int param_46 = _1050 + 5;\n                    vec4 _1537 = fa_light_texel(param_46);\n                    if (_1509)\n                    {\n                        vec3 _1545 = -to_light;\n                        float _1552 = _1523.w;\n                        float _1568 = 0.5 / max(dot(_1545, _1527) * (sqrt(max(1.0 - (_1552 * _1552), 0.0)) / max(_1552, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1501.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1545, _1532.xyz) * _1568), 0.5 - (dot(_1545, _1537.xyz) * _1568));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1506.z > 0.5)\n                    {\n                        vec2 param_49 = _1506.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1527;\n                        vec3 param_52 = _1532.xyz;\n                        vec3 param_53 = _1537.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12064 = _1063.xyz * atten;\n    if (_1054)\n    {\n        _12064 *= fa_light_tint;\n    }\n    int _1636;\n    if (_1078)\n    {\n        _1636 = 0;\n    }\n    else\n    {\n        _1636 = ((_1066 > 1.5) && (_1066 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12064, atten, 1.0, dist, _1636);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5031 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5038 = texelFetch(fa_screen_tex_fa_shadow_smp, _5031, 0);\n    bool _5041 = _5038.w > 0.5;\n    bool _5051;\n    if (_5041)\n    {\n        _5051 = abs(d - _5038.x) <= tol;\n    }\n    else\n    {\n        _5051 = _5041;\n    }\n    if (_5051)\n    {\n        best = min(best, mod(floor(_5038.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5031;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3227 = int(face.y + 0.5);\n    int _3238 = 32 >> _3227;\n    int _3241 = 32 >> ((want < _3227) ? _3227 : want);\n    int n = _3241;\n    vec2 _3253 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3265 = ivec2(clamp(floor(_3253 * float(_3241)), vec2(0.0), vec2(float(_3241 - 1))));\n    ivec2 page = _3265;\n    int _3283 = (((((_3238 * _3238) - (_3241 * _3241)) * 4) / 3) + (_3265.y * _3241)) + _3265.x;\n    int param = int(face.x + 0.5) + (_3283 >> 2);\n    vec4 _3293 = fa_light_texel(param);\n    int _3296 = _3283 & 3;\n    float _3300;\n    if (_3296 == 0)\n    {\n        _3300 = _3293.x;\n    }\n    else\n    {\n        float _3308;\n        if (_3296 == 1)\n        {\n            _3308 = _3293.y;\n        }\n        else\n        {\n            float _3316;\n            if (_3296 == 2)\n            {\n                _3316 = _3293.z;\n            }\n            else\n            {\n                _3316 = _3293.w;\n            }\n            _3308 = _3316;\n        }\n        _3300 = _3308;\n    }\n    if (_3300 < 0.5)\n    {\n        return -1;\n    }\n    int _3335 = int(_3300 + 0.5);\n    int _3339 = (_3335 >> 14) & 15;\n    int _3341 = 32 >> _3339;\n    n = _3341;\n    float _3344 = float(_3341);\n    page = ivec2(clamp(floor(_3253 * _3344), vec2(0.0), vec2(float(_3341 - 1))));\n    int _3356 = (_3335 & 16383) - 1;\n    int _3361 = int(fa_shadows[44].w + 0.5);\n    float _3372 = ((2.0 * face.z) * q.z) / (_3344 * 128.0);\n    float _3377;\n    if (biases.y > 0.0)\n    {\n        _3377 = biases.y;\n    }\n    else\n    {\n        _3377 = 1.5 * _3372;\n    }\n    vec3 _3391 = q + (dq * _3377);\n    float _3399 = _3391.z;\n    int _3419 = _3356 / _3361;\n    vec2 _3429 = vec2(float(_3356 - (_3419 * _3361)), float(_3419)) * 136.0;\n    uv = ((_3429 + vec2(4.0)) + clamp(((((_3391.xy / vec2((2.0 * face.z) * max(_3399, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3429 + vec2(0.5)) / fa_shadows[46].xy, (_3429 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3459;\n    if (biases.x > 0.0)\n    {\n        _3459 = biases.x;\n    }\n    else\n    {\n        _3459 = 1.5 * _3372;\n    }\n    z = vec4(_3399 - (_3459 * (1.0 + (0.5 * biases.z))), _3372, (_3372 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3335 >> 18);\n    return _3339;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2439 = fa_shadow_depth(param, param_1);\n    float _2443;\n    if (conv.x < 0.5)\n    {\n        _2443 = _2439;\n    }\n    else\n    {\n        _2443 = (conv.y * conv.z) / (conv.z - (_2439 * (conv.z - conv.y)));\n    }\n    return _2443;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2341;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2341 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2341 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2341, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2489 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2495 = vec2(cos(_2489), sin(_2489));\n    vec2 dir = _2495;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2504;\n        if (k < 0.0)\n        {\n            _2504 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2504 = k;\n        }\n        float _2527 = clamp((_2504 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2545 = sqrt((float(i) + 0.5) * 0.0625) * _2527;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2545));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2559 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2559 < (zr - (_2545 * plane)))\n            {\n                sum += _2559;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2587 = sum / cnt;\n        float _2597;\n        if (k < 0.0)\n        {\n            _2597 = (-k) / max(_2587, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2597 = k;\n        }\n        fa_shadow_want = ((max(zr - _2587, 0.0) * unit) * _2597) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2495;\n    }\n    float lit = 0.0;\n    int _2631 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2631; i_1++)\n    {\n        float _2650 = sqrt((float(i_1) + 0.5) / float(_2631)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2650));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2650 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2631);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3493 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3500;\n    if (!_3493)\n    {\n        _3500 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3500 = _3493;\n    }\n    if (_3500)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3513 = fa_light_texel(param);\n    float _3514 = _3513.x;\n    if (_3514 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3523 = int(_3514 + 0.5);\n    int param_1 = _3523;\n    vec4 _3527 = fa_light_texel(param_1);\n    int param_2 = _3523 + 1;\n    vec4 _3532 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3535 = _3527.y;\n    if (_3535 > 0.0)\n    {\n        float _3552 = 1.0 - smoothstep(0.75 * _3535, _3535, length(world - fa_shadows[27].xyz));\n        fade = _3552;\n        if (_3552 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3560 = _3527.x;\n    bool _3561 = _3560 > 2.5;\n    int face = 0;\n    bool _3565 = _3560 > 3.5;\n    bool _3577;\n    if (!_3565)\n    {\n        bool _3570 = !_3561;\n        bool _3576;\n        if (_3570)\n        {\n            _3576 = _3560 > 1.5;\n        }\n        else\n        {\n            _3576 = _3570;\n        }\n        _3577 = _3576;\n    }\n    else\n    {\n        _3577 = _3565;\n    }\n    if (_3577)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3591 = clamp(dot(n, l), 0.0, 1.0);\n    float _3597 = sqrt(1.0 - (_3591 * _3591));\n    int _3602 = int(_3527.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3561)\n    {\n        int param_4 = _3523 + 2;\n        vec4 _3621 = fa_light_texel(param_4);\n        int param_5 = (_3523 + 3) + face;\n        vec4 _3628 = fa_light_texel(param_5);\n        if (_3628.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3639 = world - lpos;\n        vec3 axis;\n        if (_3565)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3639;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3597;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3523 + 4;\n            vec3 _3669 = fa_light_texel(param_12).xyz;\n            int param_13 = _3523 + 5;\n            vec3 _3675 = fa_light_texel(param_13).xyz;\n            int param_14 = _3523 + 6;\n            vec3 _3681 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3639, _3669), dot(_3639, _3675), dot(_3639, _3681));\n            vec3 _3701 = vec3(dot(n, _3669), dot(n, _3675), dot(n, _3681));\n            axis = _3701;\n            dq = _3701 * _3597;\n        }\n        planes = _3621.xy;\n        bool _3711 = q.z < _3621.x;\n        bool _3720;\n        if (!_3711)\n        {\n            _3720 = q.z > planes.y;\n        }\n        else\n        {\n            _3720 = _3711;\n        }\n        bool _3733;\n        if (!_3720)\n        {\n            _3733 = abs(q.x) > (_3621.w * q.z);\n        }\n        else\n        {\n            _3733 = _3720;\n        }\n        bool _3746;\n        if (!_3733)\n        {\n            _3746 = abs(q.y) > (_3621.w * q.z);\n        }\n        else\n        {\n            _3746 = _3733;\n        }\n        if (_3746)\n        {\n            return 1.0;\n        }\n        float _3753 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3532.xy, min(sqrt(1.0 - (_3753 * _3753)) / max(abs(dot(n, _3639)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3628.xy, _3621.w, 0.0);\n        int _3826 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3621.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3532.z)), int(_3628.z + 0.5), 5);\n        own = _3826;\n        bool _3831 = (_3602 == 2) && (_3826 < 5);\n        wide = _3831;\n        tries = _3831 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3840 = (_3523 + 2) + (face * 6);\n        int param_15 = _3840;\n        int param_16 = _3840 + 1;\n        int param_17 = _3840 + 3;\n        vec4 _3854 = fa_light_texel(param_17);\n        int param_18 = _3840 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3840 + 5;\n        vec4 _3863 = fa_light_texel(param_19);\n        float _3875 = _3863.x * max(dot(_3854, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3892 = clamp(dot(n, _3854.xyz), -1.0, 1.0);\n        float _3911 = min(sqrt(1.0 - (_3892 * _3892)) / max(abs(dot(n, world - lpos)) / max(dot(_3854, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3914 = _3532.y;\n        float _3916;\n        if (_3914 > 0.0)\n        {\n            _3916 = _3914;\n        }\n        else\n        {\n            _3916 = 1.5 * _3875;\n        }\n        vec4 _3936 = vec4(world + (n * (_3916 * _3597)), 1.0);\n        float _3940 = dot(_3854, _3936);\n        if (_3940 < _3863.y)\n        {\n            return 1.0;\n        }\n        vec2 _3957 = vec2(dot(fa_light_texel(param_15), _3936), dot(fa_light_texel(param_16), _3936)) / vec2(_3940);\n        uv = _3957;\n        bool _3962 = _3957.x < rect.x;\n        bool _3971;\n        if (!_3962)\n        {\n            _3971 = uv.x > rect.z;\n        }\n        else\n        {\n            _3971 = _3962;\n        }\n        bool _3980;\n        if (!_3971)\n        {\n            _3980 = uv.y < rect.y;\n        }\n        else\n        {\n            _3980 = _3971;\n        }\n        bool _3989;\n        if (!_3980)\n        {\n            _3989 = uv.y > rect.w;\n        }\n        else\n        {\n            _3989 = _3980;\n        }\n        if (_3989)\n        {\n            return 1.0;\n        }\n        float _3995 = _3532.x;\n        float _3997;\n        if (_3995 > 0.0)\n        {\n            _3997 = _3995;\n        }\n        else\n        {\n            _3997 = 1.5 * _3875;\n        }\n        z = vec4(_3940 - (_3997 * (1.0 + (0.5 * _3911))), _3875, (_3875 * min(_3911, 3.0)) * 0.5, 0.0);\n        planes = _3863.yz;\n    }\n    float s = -1.0;\n    int _4037;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4069;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3561)\n        {\n            if (wide)\n            {\n                _4037 = min((own + 2), 5);\n            }\n            else\n            {\n                _4037 = own;\n            }\n            int param_20 = _4037;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4058 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4058;\n            if (_4058 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4069 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4069 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3602;\n        float param_37 = _3527.w;\n        float param_38 = _4069;\n        float _4112 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4112 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4112;\n        if (_3561)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4132;\n    if (s < 0.0)\n    {\n        _4132 = 1.0;\n    }\n    else\n    {\n        _4132 = mix(1.0, s, fade);\n    }\n    return _4132;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5071 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5077;\n    if (_5071)\n    {\n        _5077 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5077 = _5071;\n    }\n    bool _5083;\n    if (_5077)\n    {\n        _5083 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5083 = _5077;\n    }\n    if (_5083)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5095 = fa_light_texel(param);\n        float _5096 = _5095.z;\n        if (_5096 > 0.5)\n        {\n            traced = true;\n            float _5109 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5114 = fa_rt_slope;\n            float _5115 = ((0.00200000009499490261077880859375 * _5109) + 0.00999999977648258209228515625) + _5114;\n            vec4 _5121 = vec4(world, 1.0);\n            float _5126 = dot(fa_mesh_fs_params[28], _5121);\n            if (_5126 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5143 = vec2(dot(fa_mesh_fs_params[26], _5121), dot(fa_mesh_fs_params[27], _5121)) / vec2(_5126);\n                float _5148 = (_5143.x * 0.5) + 0.5;\n                float _5152;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5152 = (_5143.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5152 = 0.5 - (_5143.y * 0.5);\n                }\n                bool _5168 = _5148 >= 0.0;\n                bool _5174;\n                if (_5168)\n                {\n                    _5174 = _5148 < 1.0;\n                }\n                else\n                {\n                    _5174 = _5168;\n                }\n                bool _5180;\n                if (_5174)\n                {\n                    _5180 = _5152 >= 0.0;\n                }\n                else\n                {\n                    _5180 = _5174;\n                }\n                bool _5186;\n                if (_5180)\n                {\n                    _5186 = _5152 < 1.0;\n                }\n                else\n                {\n                    _5186 = _5180;\n                }\n                if (_5186)\n                {\n                    ivec2 _5193 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5204 = clamp(ivec2(vec2(_5148, _5152) * fa_mesh_fs_params[24].zw), ivec2(0), _5193 - ivec2(1));\n                    bool _5207 = _5096 < 1.5;\n                    float _5208;\n                    if (_5207)\n                    {\n                        _5208 = 1.0;\n                    }\n                    else\n                    {\n                        _5208 = (_5096 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5222 = texelFetch(fa_screen_tex_fa_shadow_smp, _5204, 0);\n                    bool _5225 = _5222.w > 0.5;\n                    bool _5235;\n                    if (_5225)\n                    {\n                        _5235 = abs(_5109 - _5222.x) <= _5115;\n                    }\n                    else\n                    {\n                        _5235 = _5225;\n                    }\n                    if (_5235)\n                    {\n                        best = mod(floor(_5222.z / _5208), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5204;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5204 + ivec2(-1);\n                        ivec2 param_2 = _5193;\n                        float param_3 = _5109;\n                        float param_4 = _5115;\n                        float param_5 = _5208;\n                        float param_6 = best;\n                        float _5260 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5260;\n                        ivec2 param_7 = _5204 + ivec2(0, -1);\n                        ivec2 param_8 = _5193;\n                        float param_9 = _5109;\n                        float param_10 = _5115;\n                        float param_11 = _5208;\n                        float param_12 = _5260;\n                        float _5275 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5275;\n                        ivec2 param_13 = _5204 + ivec2(1, -1);\n                        ivec2 param_14 = _5193;\n                        float param_15 = _5109;\n                        float param_16 = _5115;\n                        float param_17 = _5208;\n                        float param_18 = _5275;\n                        float _5290 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5290;\n                        ivec2 param_19 = _5204 + ivec2(-1, 0);\n                        ivec2 param_20 = _5193;\n                        float param_21 = _5109;\n                        float param_22 = _5115;\n                        float param_23 = _5208;\n                        float param_24 = _5290;\n                        float _5305 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5305;\n                        ivec2 param_25 = _5204 + ivec2(1, 0);\n                        ivec2 param_26 = _5193;\n                        float param_27 = _5109;\n                        float param_28 = _5115;\n                        float param_29 = _5208;\n                        float param_30 = _5305;\n                        float _5320 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5320;\n                        ivec2 param_31 = _5204 + ivec2(-1, 1);\n                        ivec2 param_32 = _5193;\n                        float param_33 = _5109;\n                        float param_34 = _5115;\n                        float param_35 = _5208;\n                        float param_36 = _5320;\n                        float _5335 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5335;\n                        ivec2 param_37 = _5204 + ivec2(0, 1);\n                        ivec2 param_38 = _5193;\n                        float param_39 = _5109;\n                        float param_40 = _5115;\n                        float param_41 = _5208;\n                        float param_42 = _5335;\n                        float _5350 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5350;\n                        ivec2 param_43 = _5204 + ivec2(1);\n                        ivec2 param_44 = _5193;\n                        float param_45 = _5109;\n                        float param_46 = _5115;\n                        float param_47 = _5208;\n                        float param_48 = _5350;\n                        float _5365 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5365;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5384 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5193.x, 0), 0);\n                        float _5388;\n                        if (_5207)\n                        {\n                            _5388 = _5384.y;\n                        }\n                        else\n                        {\n                            float _5396;\n                            if (_5096 < 2.5)\n                            {\n                                _5396 = _5384.z;\n                            }\n                            else\n                            {\n                                _5396 = _5384.w;\n                            }\n                            _5388 = _5396;\n                        }\n                        if (_5388 < 16777214.0)\n                        {\n                            float param_49 = _5388;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5415 = !traced;\n    bool _5422;\n    if (!_5415)\n    {\n        _5422 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5422 = _5415;\n    }\n    if (_5422)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5435 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5435;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2380;\n    if (i == 0)\n    {\n        _2380 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2398;\n        if (i == 1)\n        {\n            _2398 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2406;\n            if (i == 2)\n            {\n                _2406 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2406 = fa_shadows[24].w;\n            }\n            _2398 = _2406;\n        }\n        _2380 = _2398;\n    }\n    return _2380;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2696 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2701 = clamp(dot(n, l), 0.0, 1.0);\n    float _2707 = sqrt(1.0 - (_2701 * _2701));\n    float _2715 = min(_2707 / max(_2701, 0.20000000298023223876953125), 4.0);\n    float _2720;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2720 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2720 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2745 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2720 * _2707)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2745.xy;\n    z = vec4(0.0);\n    float _2753 = _2745.x;\n    bool _2756 = _2753 < rect.x;\n    bool _2765;\n    if (!_2756)\n    {\n        _2765 = _2753 > rect.z;\n    }\n    else\n    {\n        _2765 = _2756;\n    }\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2745.y < rect.y;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2745.y > rect.w;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2790;\n    if (!_2783)\n    {\n        _2790 = _2745.z > 1.0;\n    }\n    else\n    {\n        _2790 = _2783;\n    }\n    if (_2790)\n    {\n        return false;\n    }\n    float _2799;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2799 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2799 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2745.z - ((_2799 * (1.0 + (0.5 * _2715))) / _2696), fa_shadows[ci * 1 + 20].x, _2696, ((fa_shadows[ci * 1 + 20].x * min(_2715, 3.0)) * 0.5) / _2696);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2849 = fa_vsm_texel(param);\n    int _2852 = entry & 3;\n    float _2855;\n    if (_2852 == 0)\n    {\n        _2855 = _2849.x;\n    }\n    else\n    {\n        float _2863;\n        if (_2852 == 1)\n        {\n            _2863 = _2849.y;\n        }\n        else\n        {\n            float _2871;\n            if (_2852 == 2)\n            {\n                _2871 = _2849.z;\n            }\n            else\n            {\n                _2871 = _2849.w;\n            }\n            _2863 = _2871;\n        }\n        _2855 = _2863;\n    }\n    return _2855;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2898 = 0.125 * exp2(float(level));\n    float _2904 = exp2(float(got - level));\n    float _2927 = _2898 * _2904;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2898)) + vec2(0.5))) / vec2(_2904)) * _2927), _2927, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2946 = 0.125 * exp2(float(level));\n    vec2 _2955 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2946));\n    float _2957 = _2955.x;\n    bool _2958 = _2957 < 0.0;\n    bool _2965;\n    if (!_2958)\n    {\n        _2965 = _2955.y < 0.0;\n    }\n    else\n    {\n        _2965 = _2958;\n    }\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2957 >= 64.0;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2955.y >= 64.0;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2995 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2955)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2995.y * 64) + _2995.x;\n    float _3007 = fa_vsm_entry(param, param_1);\n    if (_3007 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3019 = (int(_3007 + 0.5) >> 14) & 15;\n    if (_3019 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3019;\n        vec2 param_4 = _2955;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3007);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2955 * _2946), _2946, _3007);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3056 = int(found.w + 0.5);\n    int _3064 = (_3056 & 16383) - 1;\n    int _3070 = int(fa_shadows[44].w + 0.5);\n    float _3074 = found.z * 0.0078125;\n    float _3079;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3079 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3079 = found.z * 0.01171875;\n    }\n    float _3092 = _3079 * b.z;\n    int _3118 = _3064 / _3070;\n    vec2 _3129 = vec2(float(_3064 - (_3118 * _3070)), float(_3118)) * 136.0;\n    uv = ((_3129 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3092)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3129 + vec2(0.5)) / fa_shadows[46].xy, (_3129 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3163 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3168;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3168 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3168 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3092)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3168 * (1.0 + (0.5 * b.w))) / _3163), _3074, _3163, ((_3074 * min(b.w, 3.0)) * 0.5) / _3163);\n    fa_vsm_fresh = float(_3056 >> 18);\n    return (_3056 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4152 = int(fa_shadows[25].x + 0.5);\n    if (_4152 < 1)\n    {\n        return 1.0;\n    }\n    bool _4161 = fa_shadows[29].y > 0.5;\n    float _4171 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4174;\n    if (_4161)\n    {\n        _4174 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4152 - 1;\n        _4174 = fa_shadow_split_at(param);\n    }\n    if (_4171 > _4174)\n    {\n        return 1.0;\n    }\n    int _4196 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4161)\n    {\n        int _4213 = int(fa_shadows[45].w + 0.5);\n        float _4228 = log2(max(((fa_shadows[45].x * _4171) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4233 = clamp(int(floor(_4228)), 0, _4213);\n        own = _4233;\n        if (((fa_shadows[25].y > 0.0) && (_4228 > 0.0)) && (_4233 < _4213))\n        {\n            t = clamp((fract(_4228) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4258 = (_4196 == 2) && (own < _4213);\n        wide = _4258;\n        int _4260;\n        if (_4258)\n        {\n            _4260 = min((own + 2), _4213);\n        }\n        else\n        {\n            _4260 = own;\n        }\n        m = _4260;\n        end = _4213 + 1;\n        tries = _4213 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4276 = _4152 > 1;\n        bool _4283;\n        if (_4276)\n        {\n            _4283 = _4171 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4283 = _4276;\n        }\n        if (_4283)\n        {\n            m = 1;\n        }\n        bool _4287 = _4152 > 2;\n        bool _4294;\n        if (_4287)\n        {\n            _4294 = _4171 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4294 = _4287;\n        }\n        if (_4294)\n        {\n            m = 2;\n        }\n        bool _4298 = _4152 > 3;\n        bool _4305;\n        if (_4298)\n        {\n            _4305 = _4171 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4305 = _4298;\n        }\n        if (_4305)\n        {\n            m = 3;\n        }\n        int _4309 = min(_4152, 4);\n        end = _4309;\n        tries = _4309;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4161)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4345 = clamp(dot(n, l), 0.0, 1.0);\n        float _4351 = sqrt(1.0 - (_4345 * _4345));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4351, min(_4351 / max(_4345, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4444;\n    int _4515;\n    float _4543;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4161)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4398 = fa_vsm_page_at(param_1, param_2);\n            float _4400 = _4398.w;\n            bool _4401 = _4400 >= 0.0;\n            has = _4401;\n            none = (_4400 > (-1.5)) && (!_4401);\n            if (_4401)\n            {\n                vec4 param_3 = _4398;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4421 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4421;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4437 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4437;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4444 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4444 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4196;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4444;\n            float _4486 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4486;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4515 = end;\n            }\n            else\n            {\n                _4515 = m + 1;\n            }\n            m = _4515;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4161)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4543 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4543 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4562 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4543, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4171 - (fa_shadow_split_at(param_29) - _4562)) / _4562, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4161)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4161)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4611 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4171 - (fa_shadows[24].x - _4611)) / _4611, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4632;\n        if ((found + 1) < _4152)\n        {\n            _4632 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4632 = 1.0;\n        }\n        s = mix(s, _4632, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4822 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4828;\n    if (_4822)\n    {\n        _4828 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4828 = _4822;\n    }\n    if (_4828)\n    {\n        float _4842 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4850 = vec4(fa_world_pos, 1.0);\n        float _4856 = dot(fa_mesh_fs_params[28], _4850);\n        if (_4856 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4875 = vec2(dot(fa_mesh_fs_params[26], _4850), dot(fa_mesh_fs_params[27], _4850)) / vec2(_4856);\n            float _4880 = (_4875.x * 0.5) + 0.5;\n            float _4884;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4884 = (_4875.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4884 = 0.5 - (_4875.y * 0.5);\n            }\n            bool _4900 = _4880 >= 0.0;\n            bool _4906;\n            if (_4900)\n            {\n                _4906 = _4880 < 1.0;\n            }\n            else\n            {\n                _4906 = _4900;\n            }\n            bool _4912;\n            if (_4906)\n            {\n                _4912 = _4884 >= 0.0;\n            }\n            else\n            {\n                _4912 = _4906;\n            }\n            bool _4918;\n            if (_4912)\n            {\n                _4918 = _4884 < 1.0;\n            }\n            else\n            {\n                _4918 = _4912;\n            }\n            if (_4918)\n            {\n                ivec2 _4934 = clamp(ivec2(vec2(_4880, _4884) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4942 = texelFetch(fa_screen_tex_fa_shadow_smp, _4934, 0);\n                bool _4945 = _4942.w > 0.5;\n                bool _4961;\n                if (_4945)\n                {\n                    _4961 = abs(_4842 - _4942.x) <= (((0.00200000009499490261077880859375 * _4842) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4961 = _4945;\n                }\n                if (_4961)\n                {\n                    rt_hit = true;\n                    rt_vis = _4942.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4981 = texelFetch(fa_screen_tex_fa_shadow_smp, _4934 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4982 = _4981.x;\n                        if (_4982 < 16777214.0)\n                        {\n                            float param = _4982;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4995 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _4995)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5008 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5008;\n    }\n    if (rt_hit)\n    {\n        float _5013;\n        if (_4995)\n        {\n            _5013 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5013 = rt_vis;\n        }\n        return _5013;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5797 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5804;\n    if (!_5797)\n    {\n        _5804 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5804 = _5797;\n    }\n    if (_5804)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5817 = fa_light_texel(param);\n    float _5818 = _5817.y;\n    float len = _5818;\n    if (_5818 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5828 = fa_mesh_fs_params[71].x > 0.0;\n    bool _5836;\n    if (_5828)\n    {\n        _5836 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _5836 = _5828;\n    }\n    vec4 _5837;\n    if (_5836)\n    {\n        _5837 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _5837 = fa_mesh_fs_params[0];\n    }\n    float _5848 = length(world - _5837.xyz);\n    float _5857 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5848);\n    if (_5857 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5863 = len;\n    float _5866 = min(_5863, 0.89999997615814208984375 * dist);\n    len = _5866;\n    float _5872 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5848);\n    float _5877 = _5872 + (0.5 * _5866);\n    vec3 _5883 = world + (gn * _5872);\n    float _5885 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5946;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5900 = (float(k) + _5885) * 0.083333335816860198974609375;\n        vec3 _5908 = _5883 + (l * (_5900 * len));\n        vec4 _5914 = vec4(_5908, 1.0);\n        float _5919 = dot(fa_mesh_fs_params[28], _5914);\n        if (_5919 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5937 = vec2(dot(fa_mesh_fs_params[26], _5914), dot(fa_mesh_fs_params[27], _5914)) / vec2(_5919);\n        float _5941 = _5937.x * 0.5;\n        float _5942 = _5941 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5946 = (_5937.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5946 = 0.5 - (_5937.y * 0.5);\n        }\n        bool _5962 = _5942 < 0.0;\n        bool _5969;\n        if (!_5962)\n        {\n            _5969 = _5942 >= 1.0;\n        }\n        else\n        {\n            _5969 = _5962;\n        }\n        bool _5976;\n        if (!_5969)\n        {\n            _5976 = _5946 < 0.0;\n        }\n        else\n        {\n            _5976 = _5969;\n        }\n        bool _5983;\n        if (!_5976)\n        {\n            _5983 = _5946 >= 1.0;\n        }\n        else\n        {\n            _5983 = _5976;\n        }\n        if (_5983)\n        {\n            break;\n        }\n        vec4 _6007 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5942, _5946) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6007.w < 0.5)\n        {\n            continue;\n        }\n        float _6025 = (dot(fa_mesh_fs_params[29].xyz, _5908) + fa_mesh_fs_params[29].w) - _6007.x;\n        if ((_6025 > _5872) && (_6025 < _5877))\n        {\n            occ = max(occ, (1.0 - (_5900 * _5900)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5942, 0.5 - _5941), min(_5946, 1.0 - _5946))));\n        }\n    }\n    return 1.0 - (occ * _5857);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6195 = fa_baked_keep(param);\n    if (_6195 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6221 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12090 = _6221.color;\n    float _12091 = _6221.attenuation;\n    float _12092 = _6221.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _6225 = shadow_always || fa_light_is_area;\n    bool _6232;\n    if (!_6225)\n    {\n        _6232 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _6232 = _6225;\n    }\n    bool _6241;\n    if (!_6232)\n    {\n        _6241 = dot(seen, _6221.direction) > 0.0;\n    }\n    else\n    {\n        _6241 = _6232;\n    }\n    bool _6250;\n    if (!_6241)\n    {\n        _6250 = dot(coat, _6221.direction) > 0.0;\n    }\n    else\n    {\n        _6250 = _6241;\n    }\n    bool _6257;\n    if (_6250)\n    {\n        _6257 = _6221.type == 0;\n    }\n    else\n    {\n        _6257 = _6250;\n    }\n    if (_6257 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6221.direction;\n        float _6268 = fa_shadow_factor(param_5, param_6);\n        _12092 = _6268;\n        _12090 = (_12090 * _6268) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6285;\n        if (_6250)\n        {\n            _6285 = _6221.type != 0;\n        }\n        else\n        {\n            _6285 = _6250;\n        }\n        bool _6291;\n        if (_6285)\n        {\n            _6291 = _12091 > 0.0;\n        }\n        else\n        {\n            _6291 = _6285;\n        }\n        if (_6291)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6221.direction;\n            float _6310 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12092 = _6310;\n            _12090 = (_12090 * _6310) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6329;\n    if (_6250)\n    {\n        _6329 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _6329 = _6250;\n    }\n    bool _6335;\n    if (_6329)\n    {\n        _6335 = _12091 > 0.0;\n    }\n    else\n    {\n        _6335 = _6329;\n    }\n    if (_6335)\n    {\n        float _6342;\n        if (_6221.type == 0)\n        {\n            _6342 = 1000000000.0;\n        }\n        else\n        {\n            _6342 = _6221._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6221.direction;\n        float param_18 = _6342;\n        float _6360 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12092 *= _6360;\n        _12090 *= _6360;\n    }\n    float _6373 = _12091;\n    float _6374 = _6373 * _6195;\n    _12091 = _6374;\n    vec3 _6378 = _12090;\n    vec3 _6379 = _6378 * _6195;\n    _12090 = _6379;\n    return LightSample(_6221.direction, _6379, _6374, _12092, _6221._distance, _6221.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6393;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _6393 = 1.0;\n    }\n    else\n    {\n        _6393 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _6393;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4676 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4679;\n            if (_4676 == 0)\n            {\n                _4679 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4687;\n                if (_4676 == 1)\n                {\n                    _4687 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4695;\n                    if (_4676 == 2)\n                    {\n                        _4695 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4703;\n                        if (_4676 == 3)\n                        {\n                            _4703 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4713 = bvec3(_4676 == 4);\n                            _4703 = vec3(_4713.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4713.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4713.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4695 = _4703;\n                    }\n                    _4687 = _4695;\n                }\n                _4679 = _4687;\n            }\n            paint = mix(_4679, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4735 = int(fa_shadows[25].x + 0.5);\n    float _4745 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4748 = _4735 > 0;\n    bool _4757;\n    if (_4748)\n    {\n        int param = _4735 - 1;\n        _4757 = _4745 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4757 = _4748;\n    }\n    if (_4757)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4761 = _4735 > 1;\n        bool _4768;\n        if (_4761)\n        {\n            _4768 = _4745 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4768 = _4761;\n        }\n        if (_4768)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4772 = _4735 > 2;\n        bool _4779;\n        if (_4772)\n        {\n            _4779 = _4745 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4779 = _4772;\n        }\n        if (_4779)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4783 = _4735 > 3;\n        bool _4790;\n        if (_4783)\n        {\n            _4790 = _4745 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4790 = _4783;\n        }\n        if (_4790)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10304 = int(fa_pv_info.x + 0.5);\n    vec3 _10308;\n    if (_10304 == 0)\n    {\n        _10308 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10315;\n        if (_10304 == 1)\n        {\n            _10315 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10325 = bvec3(_10304 == 2);\n            _10315 = vec3(_10325.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10325.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10325.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10308 = _10315;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10308 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _6867 = ivec2(frag) & ivec2(3);\n    int _6870 = _6867.x;\n    int _6873 = _6867.y;\n    int _6874 = _6873 & 1;\n    int _6887 = _6873 >> 1;\n    return (float((4 * ((2 * ((_6870 & 1) ^ _6874)) + _6874)) + ((2 * ((_6870 >> 1) ^ _6887)) + _6887)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _6910 = fa_mesh_fs_params[55].z > 0.5;\n    if (_6910)\n    {\n        vec3 param = c;\n        vec3 _6915 = fa_linear_to_srgb(param);\n        c = _6915;\n    }\n    float _6920 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _6925;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _6935;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _6935 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _6935 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_6935, 0.0);\n        _6925 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6925 = 0.5;\n    }\n    c = floor((c * _6920) + vec3(_6925)) / vec3(_6920);\n    if (_6910)\n    {\n        vec3 param_2 = c;\n        vec3 _6965 = fa_srgb_to_linear(param_2);\n        c = _6965;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11775 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11775 = -_11775;\n    }\n    vec2 param = fa_uv;\n    vec2 _11212 = fa_retro_uv(param);\n    bool _11219 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11227;\n    if (_11219)\n    {\n        _11227 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11227 = _11219;\n    }\n    vec4 _11228;\n    if (_11227)\n    {\n        _11228 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11228 = fa_mesh_fs_params[0];\n    }\n    vec3 _11240 = normalize(_11228.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11775, fa_world_tangent, _11212, fa_vertex_color, _11240, gl_FrontFacing);\n    Surface _11248 = fa_standard_surface(param_2);\n    vec3 _11806 = _11248.albedo;\n    float _11807 = _11248.alpha;\n    vec3 _11808 = _11248.normal;\n    float _11809 = _11248.metallic;\n    float _11810 = _11248.roughness;\n    float _11811 = _11248.occlusion;\n    vec3 _11812 = _11248.emission;\n    float _11813 = _11248.clearcoat;\n    float _11814 = _11248.clearcoat_roughness;\n    vec3 _11815 = _11248.sheen_color;\n    float _11816 = _11248.sheen_roughness;\n    float _11817 = _11248.anisotropy;\n    float _11818 = _11248.anisotropy_rotation;\n    float _11819 = _11248.specular;\n    float _11820 = _11248.ior;\n    vec3 _11821 = _11248.specular_color;\n    float _11822 = _11248.transmission;\n    float _11823 = _11248.thickness;\n    vec3 _11824 = _11248.attenuation_color;\n    float _11825 = _11248.attenuation_distance;\n    float _11826 = _11248.hair;\n    float _11827 = _11248.hair_shift;\n    float _11828 = _11248.hair_secondary_shift;\n    vec3 _11829 = _11248.hair_secondary_color;\n    float _11830 = _11248.hair_wrap;\n    vec2 _11831 = _11248.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11775, fa_world_tangent, _11212, fa_vertex_color, _11240, gl_FrontFacing);\n    Surface param_4 = _11248;\n    surface(param_3, param_4);\n    _11806 = param_4.albedo;\n    _11807 = param_4.alpha;\n    _11808 = param_4.normal;\n    _11809 = param_4.metallic;\n    _11810 = param_4.roughness;\n    _11811 = param_4.occlusion;\n    _11812 = param_4.emission;\n    _11813 = param_4.clearcoat;\n    _11814 = param_4.clearcoat_roughness;\n    _11815 = param_4.sheen_color;\n    _11816 = param_4.sheen_roughness;\n    _11817 = param_4.anisotropy;\n    _11818 = param_4.anisotropy_rotation;\n    _11819 = param_4.specular;\n    _11820 = param_4.ior;\n    _11821 = param_4.specular_color;\n    _11822 = param_4.transmission;\n    _11823 = param_4.thickness;\n    _11824 = param_4.attenuation_color;\n    _11825 = param_4.attenuation_distance;\n    _11826 = param_4.hair;\n    _11827 = param_4.hair_shift;\n    _11828 = param_4.hair_secondary_shift;\n    _11829 = param_4.hair_secondary_color;\n    _11830 = param_4.hair_wrap;\n    _11831 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831);\n        fa_ground_blend(param_5, param_6);\n        _11806 = param_6.albedo;\n        _11807 = param_6.alpha;\n        _11808 = param_6.normal;\n        _11809 = param_6.metallic;\n        _11810 = param_6.roughness;\n        _11811 = param_6.occlusion;\n        _11812 = param_6.emission;\n        _11813 = param_6.clearcoat;\n        _11814 = param_6.clearcoat_roughness;\n        _11815 = param_6.sheen_color;\n        _11816 = param_6.sheen_roughness;\n        _11817 = param_6.anisotropy;\n        _11818 = param_6.anisotropy_rotation;\n        _11819 = param_6.specular;\n        _11820 = param_6.ior;\n        _11821 = param_6.specular_color;\n        _11822 = param_6.transmission;\n        _11823 = param_6.thickness;\n        _11824 = param_6.attenuation_color;\n        _11825 = param_6.attenuation_distance;\n        _11826 = param_6.hair;\n        _11827 = param_6.hair_shift;\n        _11828 = param_6.hair_secondary_shift;\n        _11829 = param_6.hair_secondary_color;\n        _11830 = param_6.hair_wrap;\n        _11831 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _11775;\n    vec3 param_9 = _11806;\n    vec3 param_10 = _11808;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11806 = param_9;\n    _11808 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831);\n        vec3 param_12 = _11775;\n        fa_apply_weather(param_11, param_12);\n        _11806 = param_11.albedo;\n        _11807 = param_11.alpha;\n        _11808 = param_11.normal;\n        _11809 = param_11.metallic;\n        _11810 = param_11.roughness;\n        _11811 = param_11.occlusion;\n        _11812 = param_11.emission;\n        _11813 = param_11.clearcoat;\n        _11814 = param_11.clearcoat_roughness;\n        _11815 = param_11.sheen_color;\n        _11816 = param_11.sheen_roughness;\n        _11817 = param_11.anisotropy;\n        _11818 = param_11.anisotropy_rotation;\n        _11819 = param_11.specular;\n        _11820 = param_11.ior;\n        _11821 = param_11.specular_color;\n        _11822 = param_11.transmission;\n        _11823 = param_11.thickness;\n        _11824 = param_11.attenuation_color;\n        _11825 = param_11.attenuation_distance;\n        _11826 = param_11.hair;\n        _11827 = param_11.hair_shift;\n        _11828 = param_11.hair_secondary_shift;\n        _11829 = param_11.hair_secondary_color;\n        _11830 = param_11.hair_wrap;\n        _11831 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11806;\n    }\n    else\n    {\n        vec3 _11311 = _11808;\n        vec3 _11312 = normalize(_11311);\n        bool _11318 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11324;\n        if (_11318)\n        {\n            _11324 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11324 = _11318;\n        }\n        if (_11324)\n        {\n            vec3 param_13 = _11312;\n            vec3 param_14 = _11240;\n            fa_pv_apply(param_13, param_14);\n        }\n        _11808 = _11312;\n        vec3 param_15 = _11312;\n        vec3 lit = (fa_indirect_diffuse(param_15) * _11806) * _11811;\n        int _11347 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11347; ln++)\n        {\n            int param_16 = ln;\n            int _11360 = fa_cl_light(param_16);\n            int param_17 = _11360;\n            if (fa_baked_keep(param_17) <= 0.0)\n            {\n                continue;\n            }\n            int param_18 = _11360;\n            vec3 param_19 = fa_world_pos;\n            vec3 param_20 = _11775;\n            vec3 param_21 = _11775;\n            vec3 param_22 = _11775;\n            bool param_23 = true;\n            LightSample _11381 = fa_light_shadowed(param_18, param_19, param_20, param_21, param_22, param_23);\n            SurfaceInput param_24 = SurfaceInput(fa_world_pos, _11775, fa_world_tangent, _11212, fa_vertex_color, _11240, gl_FrontFacing);\n            Surface param_25 = Surface(_11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831);\n            LightSample param_26 = _11381;\n            lit += light(param_24, param_25, param_26);\n        }\n        result = lit;\n    }\n    vec3 _11396 = result;\n    vec3 _11397 = _11396 + _11812;\n    result = _11397;\n    vec3 param_27 = _11397;\n    vec3 param_28 = fa_world_pos;\n    vec3 _11403 = fa_shadow_debug(param_27, param_28);\n    result = _11403;\n    vec3 param_29 = _11403;\n    result = fa_pv_debug(param_29);\n    bool _11409 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11416;\n    if (!_11409)\n    {\n        _11416 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11416 = _11409;\n    }\n    if (_11416)\n    {\n        bool _11432;\n        if (_11219)\n        {\n            _11432 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11432 = _11219;\n        }\n        vec4 _11433;\n        if (_11432)\n        {\n            _11433 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11433 = fa_mesh_fs_params[0];\n        }\n        vec3 _11443 = fa_world_pos - _11433.xyz;\n        float _11449 = dot(_11443, fa_mesh_fs_params[9].xyz);\n        bool _11453 = fa_mesh_fs_params[9].w > 0.5;\n        float _11454;\n        if (_11453)\n        {\n            _11454 = _11449;\n        }\n        else\n        {\n            _11454 = length(_11443);\n        }\n        float _11466 = _11454 - fa_mesh_fs_params[8].x;\n        if (_11466 > 0.0)\n        {\n            float _11475 = fa_mesh_fs_params[7].w * _11466;\n            float tau = _11475 * _11475;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11491;\n                if (_11453)\n                {\n                    _11491 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11449);\n                }\n                else\n                {\n                    bool _11511;\n                    if (_11219)\n                    {\n                        _11511 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11511 = _11219;\n                    }\n                    vec4 _11512;\n                    if (_11511)\n                    {\n                        _11512 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11512 = fa_mesh_fs_params[0];\n                    }\n                    _11491 = _11512.y;\n                }\n                float _11531 = mix(_11491, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11454, 0.0, 1.0));\n                float _11535 = fa_world_pos.y - _11531;\n                float _11540 = _11531 - fa_mesh_fs_params[8].z;\n                float _11545 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11548 = _11540 <= 0.0;\n                bool _11549 = !_11548;\n                bool _11555;\n                if (_11549)\n                {\n                    _11555 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11555 = _11548;\n                }\n                float _11556;\n                if (_11555)\n                {\n                    _11556 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11556 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11540, 80.0));\n                }\n                bool _11583;\n                if (_11549)\n                {\n                    _11583 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11583 = _11548;\n                }\n                float _11584;\n                if (_11583)\n                {\n                    _11584 = fa_mesh_fs_params[8].y * _11540;\n                }\n                else\n                {\n                    _11584 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11540, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11609 = _11545 <= 0.0;\n                bool _11616;\n                if (!_11609)\n                {\n                    _11616 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11616 = _11609;\n                }\n                float _11617;\n                if (_11616)\n                {\n                    _11617 = fa_mesh_fs_params[8].y * _11545;\n                }\n                else\n                {\n                    _11617 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11545, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11644;\n                if (abs(_11535) < 0.001000000047497451305389404296875)\n                {\n                    _11644 = _11556;\n                }\n                else\n                {\n                    _11644 = (_11617 - _11584) / _11535;\n                }\n                tau += (_11466 * max(_11644, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11454 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_30 = result;\n        vec3 _11714 = fa_retro_depth(param_30);\n        result = _11714;\n    }\n    fa_frag_color = vec4(result, _11807);\n}\n\n",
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
            "inst_name": "_717",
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
            "inst_name": "_2392",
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
            "inst_name": "_6399",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_717",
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
            "inst_name": "_2392",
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
            "inst_name": "_6399",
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
            "inst_name": "_717",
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
            "inst_name": "_2392",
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
            "inst_name": "_6399",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_717",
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
            "inst_name": "_2392",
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
            "inst_name": "_6399",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _659;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0)\n    {\n        _200 = (-1.0) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    vec4 _219 = fa_vt_texel(param);\n    vec2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    vec2 _243 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _246 = fract(uv);\n    vec2 _261 = min(floor((_246 * _243) * vec2(0.0078125)), ceil(_243 * vec2(0.0078125)) - vec2(1.0));\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    vec4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0, 0.0);\n    float _329 = floor(_324 * 0.000244140625);\n    float _334 = _324 - (_329 * 4096.0);\n    float _339 = floor(_334 * 0.015625);\n    vec2 _355 = max(floor(info.yz * exp2(-_329)), vec2(1.0));\n    return vec4((((vec2(_334 - (_339 * 64.0), _339) * 136.0) + vec2(4.0)) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _355 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _412 = dx * info.yz;\n    vec2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _458 = clamp((0.5 * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _488 = dx * tap.zw;\n    vec2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0)\n    {\n        _505 = 4.0 / _501;\n    }\n    else\n    {\n        _505 = 1.0;\n    }\n    return vec4(_488 * _505, _493 * _505);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _547 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _553 = min(_547, vec2(128.0) - _547);\n    vec3 _568 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _578 = bvec3(min(_553.x, _553.y) < 2.0);\n    return vec4(vec3(_578.x ? vec3(0.0).x : _568.x, _578.y ? vec3(0.0).y : _568.y, _578.z ? vec3(0.0).z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _686 = dFdx(i.uv);\n    vec2 _690 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _686;\n        vec2 param_3 = _690;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _686;\n        vec2 param_9 = _690;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _686;\n        vec2 param_13 = _690;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _732.xy, _732.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _743.xy, _743.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _802 = fa_tex_fix(param_21, param_22);\n    vec4 _1962 = base_t;\n    _1962.x = _802.x;\n    _1962.y = _802.y;\n    _1962.z = _802.z;\n    base_t = _1962;\n    vec4 _817 = (_1962 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1894 = i.world_normal;\n    vec2 _1917 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _839 = dFdx(i.uv);\n        vec2 _843 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _839;\n            vec2 param_26 = _843;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _839;\n            vec2 param_32 = _843;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _839;\n            vec2 param_36 = _843;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _882.xy, _882.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _893.xy, _893.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _952 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_952 * 2.0) - vec3(1.0);\n        bool _959 = fa_mesh_fs_params[58].w > 0.5;\n        bool _966;\n        if (_959)\n        {\n            _966 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1917 = m.xy;\n        }\n        else\n        {\n            vec3 _975 = m;\n            vec2 _977 = _975.xy * fa_mesh_fs_params[6].x;\n            vec3 _1971 = _975;\n            _1971.x = _977.x;\n            _1971.y = _977.y;\n            m = _1971;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1971;\n            _1894 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _991 = dFdx(i.uv);\n    vec2 _995 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _991;\n        vec2 param_51 = _995;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _991;\n        vec2 param_57 = _995;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _991;\n        vec2 param_61 = _995;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1034.xy, _1034.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1045.xy, _1045.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1103 = fa_tex_fix(param_69, param_70);\n    vec4 _1975 = mrt;\n    _1975.x = _1103.x;\n    _1975.y = _1103.y;\n    _1975.z = _1103.z;\n    mrt = _1975;\n    vec2 _1129 = dFdx(i.uv);\n    vec2 _1133 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1129;\n        vec2 param_74 = _1133;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1129;\n        vec2 param_80 = _1133;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1129;\n        vec2 param_84 = _1133;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1172.xy, _1172.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1183.xy, _1183.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1243 = fa_tex_fix(param_92, param_93);\n    vec2 _1255 = dFdx(i.uv);\n    vec2 _1259 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1255;\n        vec2 param_97 = _1259;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1255;\n        vec2 param_103 = _1259;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1255;\n        vec2 param_107 = _1259;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1298.xy, _1298.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1309.xy, _1309.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1379 = fa_tex_fix(param_115, param_116);\n    float _1899 = fa_mesh_fs_params[20].x;\n    float _1900 = fa_mesh_fs_params[20].y;\n    float _1903 = fa_mesh_fs_params[20].z;\n    float _1902 = fa_mesh_fs_params[21].w;\n    float _1905 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1899 *= _1243.y;\n            _1900 *= _1243.z;\n            _1902 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1903 *= mrt.x;\n            _1905 *= mrt.w;\n        }\n    }\n    return Surface(_817.xyz, _817.w, _1894, clamp(fa_mesh_fs_params[5].x * _1103.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1103.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1243.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1379), _1899, _1900, fa_mesh_fs_params[21].xyz, _1902, _1903, fa_mesh_fs_params[20].w, _1905, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1917);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1765 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1765 = -_1765;\n    }\n    vec2 param = fa_uv;\n    vec2 _1547 = fa_retro_uv(param);\n    bool _1555 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1563;\n    if (_1555)\n    {\n        _1563 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1563 = _1555;\n    }\n    vec4 _1564;\n    if (_1563)\n    {\n        _1564 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1564 = fa_mesh_fs_params[0];\n    }\n    vec3 _1577 = normalize(_1564.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1765, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1765, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1592 = normalize(param_3.normal);\n    vec3 _1607 = normalize(vec3(dot(fa_pre_r0, _1592), dot(fa_pre_r1, _1592), dot(fa_pre_r2, _1592)));\n    float _1619 = _1607.z;\n    vec2 e = _1607.xy / vec2((abs(_1607.x) + abs(_1607.y)) + abs(_1619));\n    if (_1619 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1662 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1669;\n    if (_1662)\n    {\n        _1669 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    if (_1669)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
