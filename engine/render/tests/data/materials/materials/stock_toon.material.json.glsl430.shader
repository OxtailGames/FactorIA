{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "glsl430",
  "params": [
    "ambientFlat",
    "matcapColor",
    "outlineColor",
    "outlineWidth",
    "rimColor",
    "rimLift",
    "rimLighting",
    "rimPower",
    "shadeColor",
    "shadeFromBase",
    "shadingShift",
    "shadingToony"
  ],
  "textures": [
    "matcapTex",
    "rimTex",
    "shadeTex"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _198 = cross(model[1].xyz, model[2].xyz);\n    float _202 = (dot(model[0].xyz, _198) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_198 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _202, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _202), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _281 = max(fa_material_vs[3].x, 0.0);\n    float _285 = length(v.world_normal);\n    if ((_281 <= 0.0) || (_285 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_285)) * _281);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _76 = fa_mesh_vs_params[11].x > 0.0;\n    bool _83;\n    if (_76)\n    {\n        _83 = p.w > 0.0;\n    }\n    else\n    {\n        _83 = _76;\n    }\n    if (_83)\n    {\n        vec2 _97 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _98 = p;\n        float _101 = p.w;\n        float _112 = p.w;\n        vec2 _113 = (floor(((_98.xy / vec2(_101)) * _97) + vec2(0.5)) / _97) * _112;\n        p.x = _113.x;\n        p.y = _113.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _125;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _125 = uv * p.w;\n    }\n    else\n    {\n        _125 = uv;\n    }\n    return _125;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _332 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _506 = _332.world_pos;\n    fa_world_pos = _506;\n    fa_world_normal = _332.world_normal;\n    fa_world_tangent = _332.world_tangent;\n    fa_vertex_color = _332.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_506, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _332;\n        vec4 param_7 = clip;\n        vec3 param_8 = _506;\n        vec4 _374 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _374;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _385 = fa_retro_snap(param_9);\n    clip = _385;\n    vec2 param_10 = _332.uv;\n    vec4 param_11 = _385;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[12];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\nlayout(binding = 9) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 12) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 13) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7073;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _7073 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7073 = uv;\n    }\n    return _7073;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1670 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    bool _1685;\n    if (!_1677)\n    {\n        _1685 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1685 = _1677;\n    }\n    bool _1692;\n    if (!_1685)\n    {\n        _1692 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1692 = _1685;\n    }\n    bool _1699;\n    if (!_1692)\n    {\n        _1699 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1699 = _1692;\n    }\n    if (_1699)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1709 = vec4(world_pos, 1.0);\n    float _1715 = dot(fa_mesh_fs_params[16], _1709);\n    if (!(_1715 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1737 = vec2(dot(fa_mesh_fs_params[14], _1709), dot(fa_mesh_fs_params[15], _1709)) / vec2(_1715);\n    int _1741 = int(fa_mesh_fs_params[18].x);\n    int _1745 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1745) + clamp(int(floor(((_1737.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1745 - 1)) * _1741)) + clamp(int(floor(((_1737.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1741 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1821 = fa_cluster_texel(param);\n    return ivec2(int(_1821.x), int(_1821.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6159 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6162 = fwidth(_6159);\n    bool _6165 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6172;\n    if (!_6165)\n    {\n        _6172 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6172 = _6165;\n    }\n    if (_6172)\n    {\n        fa_rt_slope = min(1.5 * _6162, 0.100000001490116119384765625 * _6159);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6187 = fa_cluster_lookup(param);\n    fa_cl_slot = _6187.x;\n    fa_cl_local = _6187.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6641;\n    if (info.x < 0.0)\n    {\n        _6641 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6641 = info.x;\n    }\n    int _6652 = int(_6641);\n    int param = _6652 + (level >> 1);\n    vec4 _6659 = fa_vt_texel(param);\n    vec2 _6664;\n    if ((level & 1) == 0)\n    {\n        _6664 = _6659.xy;\n    }\n    else\n    {\n        _6664 = _6659.zw;\n    }\n    vec2 _6683 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(level)), ivec2(1)));\n    vec2 _6686 = fract(uv);\n    vec2 _6700 = min(floor((_6686 * _6683) * vec2(0.0078125)), ceil(_6683 * vec2(0.0078125)) - vec2(1.0));\n    int _6716 = (int(_6664.x) + (int(_6700.y) * int(_6664.y))) + int(_6700.x);\n    int param_1 = (_6652 + 8) + (_6716 >> 2);\n    vec4 _6724 = fa_vt_texel(param_1);\n    int _6727 = _6716 & 3;\n    float _6731;\n    if (_6727 == 0)\n    {\n        _6731 = _6724.x;\n    }\n    else\n    {\n        float _6739;\n        if (_6727 == 1)\n        {\n            _6739 = _6724.y;\n        }\n        else\n        {\n            float _6747;\n            if (_6727 == 2)\n            {\n                _6747 = _6724.z;\n            }\n            else\n            {\n                _6747 = _6724.w;\n            }\n            _6739 = _6747;\n        }\n        _6731 = _6739;\n    }\n    float _6761 = max(_6731 - 1.0, 0.0);\n    float _6766 = floor(_6761 * 0.000244140625);\n    float _6771 = _6761 - (_6766 * 4096.0);\n    float _6775 = floor(_6771 * 0.015625);\n    int _6785 = int(_6766);\n    vec2 _6796 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(_6785)), ivec2(1)));\n    return vec4((((vec2(_6771 - (_6775 * 64.0), _6775) * 136.0) + vec2(4.0)) + clamp((_6686 * _6796) - (min(vec2(ivec2(_6700 + vec2(0.5)) >> ivec2(max((_6785 - level), 0))), ceil(_6796 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6796 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _6852 = dx * info.yz;\n    vec2 _6857 = dy * info.yz;\n    float _6861 = dot(_6852, _6852);\n    float _6865 = dot(_6857, _6857);\n    float _6886 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6895 = clamp((0.5 * log2(max(max(min(_6861, _6865), max(_6861, _6865) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _6886);\n    float _6898 = floor(_6895);\n    weight = _6895 - _6898;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_6898);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_6898 + 1.0, _6886));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _6925 = dx * tap.zw;\n    vec2 _6930 = dy * tap.zw;\n    float _6938 = max(length(_6925), length(_6930)) * side;\n    float _6942;\n    if (_6938 > 4.0)\n    {\n        _6942 = 4.0 / _6938;\n    }\n    else\n    {\n        _6942 = 1.0;\n    }\n    return vec4(_6925 * _6942, _6930 * _6942);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _6984 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _6990 = min(_6984, vec2(128.0) - _6984);\n    vec3 _7004 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _7012 = bvec3(min(_6990.x, _6990.y) < 2.0);\n    return vec4(vec3(_7012.x ? vec3(0.0).x : _7004.x, _7012.y ? vec3(0.0).y : _7004.y, _7012.z ? vec3(0.0).z : _7004.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7057 = fa_linear_to_srgb(param);\n        c = _7057;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7065 = fa_srgb_to_linear(param_1);\n            c = _7065;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _514;\n    if (i.front_facing)\n    {\n        _514 = i.world_normal;\n    }\n    else\n    {\n        _514 = -i.world_normal;\n    }\n    vec3 _538 = normalize(i.world_tangent.xyz - (_514 * dot(_514, i.world_tangent.xyz)));\n    vec3 _565 = normalize(((_538 * m.x) + ((cross(_514, _538) * i.world_tangent.w) * m.y)) + (_514 * m.z));\n    vec3 _568;\n    if (i.front_facing)\n    {\n        _568 = _565;\n    }\n    else\n    {\n        _568 = -_565;\n    }\n    return _568;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _7201 = dFdx(i.uv);\n    vec2 _7205 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _7201;\n        vec2 param_3 = _7205;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _7201;\n        vec2 param_9 = _7205;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7245 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _7201;\n        vec2 param_13 = _7205;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7256 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7245.xy, _7245.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7256.xy, _7256.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7315 = fa_tex_fix(param_21, param_22);\n    vec4 _11807 = base_t;\n    _11807.x = _7315.x;\n    _11807.y = _7315.y;\n    _11807.z = _7315.z;\n    base_t = _11807;\n    vec4 _7329 = (_11807 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11530 = i.world_normal;\n    vec2 _11553 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7349 = dFdx(i.uv);\n        vec2 _7353 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7349;\n            vec2 param_26 = _7353;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7349;\n            vec2 param_32 = _7353;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7392 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7349;\n            vec2 param_36 = _7353;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7403 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7392.xy, _7392.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7403.xy, _7403.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7462 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7462 * 2.0) - vec3(1.0);\n        bool _7469 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7476;\n        if (_7469)\n        {\n            _7476 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7476 = _7469;\n        }\n        if (_7476)\n        {\n            _11553 = m.xy;\n        }\n        else\n        {\n            vec3 _7485 = m;\n            vec2 _7487 = _7485.xy * fa_mesh_fs_params[6].x;\n            vec3 _11816 = _7485;\n            _11816.x = _7487.x;\n            _11816.y = _7487.y;\n            m = _11816;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _11816;\n            _11530 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7501 = dFdx(i.uv);\n    vec2 _7505 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7501;\n        vec2 param_51 = _7505;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7501;\n        vec2 param_57 = _7505;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7544 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7501;\n        vec2 param_61 = _7505;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7555 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7544.xy, _7544.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7555.xy, _7555.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7613 = fa_tex_fix(param_69, param_70);\n    vec4 _11820 = mrt;\n    _11820.x = _7613.x;\n    _11820.y = _7613.y;\n    _11820.z = _7613.z;\n    mrt = _11820;\n    vec2 _7637 = dFdx(i.uv);\n    vec2 _7641 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7637;\n        vec2 param_74 = _7641;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7637;\n        vec2 param_80 = _7641;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7680 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7637;\n        vec2 param_84 = _7641;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7691 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7680.xy, _7680.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7691.xy, _7691.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7750 = fa_tex_fix(param_92, param_93);\n    vec2 _7762 = dFdx(i.uv);\n    vec2 _7766 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7762;\n        vec2 param_97 = _7766;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7762;\n        vec2 param_103 = _7766;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _7805 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7762;\n        vec2 param_107 = _7766;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _7816 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7805.xy, _7805.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7816.xy, _7816.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _7886 = fa_tex_fix(param_115, param_116);\n    float _11535 = fa_mesh_fs_params[20].x;\n    float _11536 = fa_mesh_fs_params[20].y;\n    float _11539 = fa_mesh_fs_params[20].z;\n    float _11538 = fa_mesh_fs_params[21].w;\n    float _11541 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11535 *= _7750.y;\n            _11536 *= _7750.z;\n            _11538 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11539 *= mrt.x;\n            _11541 *= mrt.w;\n        }\n    }\n    return Surface(_7329.xyz, _7329.w, _11530, clamp(fa_mesh_fs_params[5].x * _7613.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7613.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7750.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7886), _11535, _11536, fa_mesh_fs_params[21].xyz, _11538, _11539, fa_mesh_fs_params[20].w, _11541, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _11553);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _6386 = normalize(s.normal);\n    vec3 _6399 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_6399, _6386), -dot(cross(i.view_dir, _6399), _6386)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _9977 = fa_light_texel(param);\n    vec2 _9982;\n    if ((level & 1) == 0)\n    {\n        _9982 = _9977.xy;\n    }\n    else\n    {\n        _9982 = _9977.zw;\n    }\n    vec2 _10001 = vec2(max((ivec2(g0.yz + vec2(0.5)) >> ivec2(level)), ivec2(1)));\n    vec2 _10015 = min(floor((uv * _10001) * vec2(0.0078125)), ceil(_10001 * vec2(0.0078125)) - vec2(1.0));\n    int _10031 = (int(_9982.x) + (int(_10015.y) * int(_9982.y))) + int(_10015.x);\n    int param_1 = (base_levels + 8) + (_10031 >> 2);\n    vec4 _10039 = fa_light_texel(param_1);\n    int _10042 = _10031 & 3;\n    float _10046;\n    if (_10042 == 0)\n    {\n        _10046 = _10039.x;\n    }\n    else\n    {\n        float _10054;\n        if (_10042 == 1)\n        {\n            _10054 = _10039.y;\n        }\n        else\n        {\n            float _10062;\n            if (_10042 == 2)\n            {\n                _10062 = _10039.z;\n            }\n            else\n            {\n                _10062 = _10039.w;\n            }\n            _10054 = _10062;\n        }\n        _10046 = _10054;\n    }\n    float _10076 = max(_10046 - 1.0, 0.0);\n    float _10080 = floor(_10076 * 0.000244140625);\n    float _10085 = _10076 - (_10080 * 4096.0);\n    float _10089 = floor(_10085 * 0.015625);\n    int _10099 = int(_10080);\n    vec2 _10110 = vec2(max((ivec2(g0.yz + vec2(0.5)) >> ivec2(_10099)), ivec2(1)));\n    return vec4(((vec2(_10085 - (_10089 * 64.0), _10089) * 136.0) + vec2(4.0)) + clamp((uv * _10110) - (min(vec2(ivec2(_10015 + vec2(0.5)) >> ivec2(max((_10099 - level), 0))), ceil(_10110 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _10110);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _10160 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _10160 - 1;\n    vec4 _10165 = fa_light_texel(param);\n    int param_1 = _10160;\n    vec4 _10170 = fa_light_texel(param_1);\n    int param_2 = _10160 + 1;\n    vec4 _10175 = fa_light_texel(param_2);\n    int param_3 = _10160 + 2;\n    vec4 _10180 = fa_light_texel(param_3);\n    int param_4 = _10160 + 3;\n    vec4 _10185 = fa_light_texel(param_4);\n    int param_5 = _10160 + 4;\n    vec4 _10190 = fa_light_texel(param_5);\n    vec4 _10196 = vec4(world, 1.0);\n    float _10203 = dot(_10170, _10196);\n    vec3 _10210 = dFdx(world);\n    vec3 _10213 = dFdy(world);\n    vec2 _10218 = _10185.xy;\n    vec2 _10221 = (vec3(dot(_10165, _10196), _10203, dot(_10175, _10196)).xz * _10218) + vec2(0.5);\n    bool _10225 = any(lessThan(_10221, vec2(0.0)));\n    bool _10232;\n    if (!_10225)\n    {\n        _10232 = any(greaterThan(_10221, vec2(1.0)));\n    }\n    else\n    {\n        _10232 = _10225;\n    }\n    if (_10232)\n    {\n        return;\n    }\n    vec3 _10238 = _10165.xyz;\n    vec3 _10242 = _10175.xyz;\n    vec2 _10250 = _10180.yz;\n    vec2 _10251 = (vec2(dot(_10238, _10210), dot(_10242, _10210)) * _10218) * _10250;\n    vec2 _10267 = (vec2(dot(_10238, _10213), dot(_10242, _10213)) * _10218) * _10250;\n    float _10271 = dot(_10251, _10251);\n    float _10275 = dot(_10267, _10267);\n    vec4 param_6 = _10180;\n    int param_7 = int(_10180.x + 0.5);\n    vec2 param_8 = _10221;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_10271, _10275), max(_10271, _10275) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10185.z - 1.0));\n    vec4 _10308 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _10313 = _10308.xy - vec2(0.5);\n    vec2 _10316 = floor(_10313);\n    ivec2 _10317 = ivec2(_10316);\n    vec2 _10328 = _10313 - _10316;\n    vec4 _10335 = texelFetch(fa_emissive_tex_fa_smp, _10317, 0);\n    vec4 _10343 = texelFetch(fa_emissive_tex_fa_smp, _10317 + ivec2(1, 0), 0);\n    vec4 _10351 = texelFetch(fa_emissive_tex_fa_smp, _10317 + ivec2(0, 1), 0);\n    vec4 _10359 = texelFetch(fa_emissive_tex_fa_smp, _10317 + ivec2(1), 0);\n    ivec2 _10366 = _10317 + ivec2(int(_10180.w + 0.5), 0);\n    vec4 _10368 = texelFetch(fa_emissive_tex_fa_smp, _10366, 0);\n    vec4 _10378 = texelFetch(fa_emissive_tex_fa_smp, _10366 + ivec2(1, 0), 0);\n    vec4 _10388 = texelFetch(fa_emissive_tex_fa_smp, _10366 + ivec2(0, 1), 0);\n    vec4 _10398 = texelFetch(fa_emissive_tex_fa_smp, _10366 + ivec2(1), 0);\n    float _10409 = ((_10335.w * 65280.0) + (_10368.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10418 = ((_10343.w * 65280.0) + (_10378.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10427 = ((_10351.w * 65280.0) + (_10388.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10436 = ((_10359.w * 65280.0) + (_10398.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10443 = _10328.x;\n    float _10451 = _10328.y;\n    float _10454 = _10190.y;\n    float _10469 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_10203 - (_10190.x + (mix(mix(_10409, _10418, _10443), mix(_10427, _10436, _10443), _10451) * _10454))) * _10190.z);\n    if (_10469 <= 0.0)\n    {\n        return;\n    }\n    vec4 _10480 = vec4(_10443);\n    vec4 _10490 = vec4(_10451);\n    vec4 _10491 = mix(mix(_10335, _10343, _10480), mix(_10351, _10359, _10480), _10490);\n    vec4 _10508 = mix(mix(_10368, _10378, _10480), mix(_10388, _10398, _10480), _10490);\n    vec2 _10518 = vec2(1.0) / max(_10218 * _10308.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _10556 = (_10508.xy * 2.0) - vec2(1.0);\n    vec3 _10576 = (normalize(vec3(-((mix(_10418 - _10409, _10436 - _10427, _10451) * _10454) / _10518.x), 1.0, -((mix(_10427 - _10409, _10436 - _10418, _10443) * _10454) / _10518.y))) * sqrt(max(1.0 - dot(_10556, _10556), 0.0))) + vec3(_10556.x, 0.0, _10556.y);\n    vec3 _10601;\n    if (_10185.w > 0.5)\n    {\n        vec3 param_10 = _10491.xyz;\n        float param_11 = 1.0;\n        vec3 _10608 = fa_tex_fix(param_10, param_11);\n        _10601 = _10608;\n    }\n    else\n    {\n        _10601 = _10491.xyz;\n    }\n    vec3 _10614 = vec3(_10469);\n    s.albedo = mix(s.albedo, _10601, _10614);\n    s.normal = normalize(mix(s.normal, normalize(((_10238 * _10576.x) + (_10170.xyz * _10576.y)) + (_10242 * _10576.z)), _10614));\n    s.roughness = mix(s.roughness, _10508.z, _10469);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1894 = rect.zw - rect.xy;\n    vec2 _1898 = _1894 * atlas;\n    vec2 _1902 = ddx * _1898;\n    vec2 _1906 = ddy * _1898;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1894), clamp(0.5 * log2(max(max(dot(_1902, _1902), dot(_1906, _1906)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1939 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1946;\n    if (!_1939)\n    {\n        _1946 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1946 = _1939;\n    }\n    if (_1946)\n    {\n        return;\n    }\n    vec3 _1952 = dFdx(world_pos);\n    vec3 _1955 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1959 = fa_cluster_texel(param);\n    int _1963 = int(_1959.w);\n    if (_1963 < 1)\n    {\n        return;\n    }\n    int _1973 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1973;\n    vec4 _1977 = fa_light_texel(param_1);\n    vec2 _1980 = _1977.yz;\n    int _1984 = int(_1977.w);\n    int param_2 = _1973 + 1;\n    vec4 _1989 = fa_light_texel(param_2);\n    float _1990 = _1989.x;\n    int _1996 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2000 = int(_1959.z);\n    vec3 _2265;\n    for (int k = 0; k < _1963; k++)\n    {\n        int _2013 = _2000 + k;\n        int param_3 = _1984 + (_2013 >> 2);\n        int _2030 = (_1973 + 2) + (int(fa_light_texel(param_3)[_2013 & 3]) * 7);\n        int param_4 = _2030 + 6;\n        vec4 _2035 = fa_light_texel(param_4);\n        if (((int(_2035.w + 0.5) >> _1996) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2030;\n        vec4 _2050 = fa_light_texel(param_5);\n        int param_6 = _2030 + 1;\n        vec4 _2055 = fa_light_texel(param_6);\n        int param_7 = _2030 + 2;\n        vec4 _2060 = fa_light_texel(param_7);\n        vec3 _2063 = _2050.xyz;\n        float _2068 = dot(_2063, world_pos) + _2050.w;\n        vec3 _2070 = _2055.xyz;\n        float _2075 = dot(_2070, world_pos) + _2055.w;\n        vec3 _2077 = _2060.xyz;\n        float _2082 = dot(_2077, world_pos) + _2060.w;\n        bool _2087 = abs(_2068) > 0.5;\n        bool _2095;\n        if (!_2087)\n        {\n            _2095 = abs(_2075) > 0.5;\n        }\n        else\n        {\n            _2095 = _2087;\n        }\n        bool _2103;\n        if (!_2095)\n        {\n            _2103 = abs(_2082) > 0.5;\n        }\n        else\n        {\n            _2103 = _2095;\n        }\n        if (_2103)\n        {\n            continue;\n        }\n        float _2118 = clamp(dot(geo_normal, normalize(_2077)) * _2035.z, 0.0, 1.0);\n        if (_2118 <= 0.0)\n        {\n            continue;\n        }\n        float _2138 = (clamp((0.5 - abs(_2082)) * 10.0, 0.0, 1.0) * _2118) * _2035.x;\n        vec2 _2146 = vec2(_2068 + 0.5, 0.5 - _2075);\n        vec2 _2156 = vec2(dot(_2063, _1952), dot(_2070, _1952));\n        vec2 _2166 = vec2(dot(_2063, _1955), dot(_2070, _1955));\n        int param_8 = _2030 + 5;\n        vec4 _2171 = fa_light_texel(param_8);\n        int param_9 = _2030 + 3;\n        vec4 _2176 = fa_light_texel(param_9);\n        int param_10 = _2030 + 4;\n        vec4 _2181 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2171.xyz;\n        bool _2191 = _2176.z > _2176.x;\n        if (_2191)\n        {\n            vec4 param_11 = _2176;\n            vec2 param_12 = _2146;\n            vec2 param_13 = _1980;\n            vec2 param_14 = _2156;\n            vec2 param_15 = _2166;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1990 > 0.5) && (_1990 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2217 = fa_dc_to_linear(param_16);\n                vec4 _11631 = tx;\n                _11631.x = _2217.x;\n                _11631.y = _2217.y;\n                _11631.z = _2217.z;\n                tx = _11631;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2138 * tex_a) * _2171.w, 0.0, 1.0)));\n        if (_2181.z > _2181.x)\n        {\n            vec4 param_17 = _2181;\n            vec2 param_18 = _2146;\n            vec2 param_19 = _1980;\n            vec2 param_20 = _2156;\n            vec2 param_21 = _2166;\n            vec4 _2261 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1990 > 1.5)\n            {\n                vec3 param_22 = _2261.xyz;\n                vec3 _2271 = fa_dc_to_srgb(param_22);\n                _2265 = _2271;\n            }\n            else\n            {\n                _2265 = _2261.xyz;\n            }\n            vec3 _2280 = (_2265 * 2.0) - vec3(1.0);\n            vec2 _2285 = _2280.xy * _2035.y;\n            vec3 _2307 = (normalize(_2063) * _2285.x) + (normalize(_2070) * _2285.y);\n            vec3 _2310 = normalize(normal);\n            normal = normalize(mix(_2310, normalize((_2310 * max(_2280.z, 0.0500000007450580596923828125)) + (_2307 - (_2310 * dot(_2310, _2307)))), vec3(clamp(_2138 * (_2191 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8220 = ix < org.x;\n    bool _8229;\n    if (!_8220)\n    {\n        _8229 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8229 = _8220;\n    }\n    bool _8237;\n    if (!_8229)\n    {\n        _8237 = iz < org.y;\n    }\n    else\n    {\n        _8237 = _8229;\n    }\n    bool _8246;\n    if (!_8237)\n    {\n        _8246 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8246 = _8237;\n    }\n    if (_8246)\n    {\n        return 0.0;\n    }\n    int _8256 = ((ix & 31) * 32) + (iz & 31);\n    int _8261 = base + (_8256 >> 2);\n    vec4 _8272 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8261 & 1023, _8261 >> 10), 0);\n    int _8275 = _8256 & 3;\n    float _8279;\n    if (_8275 == 0)\n    {\n        _8279 = _8272.x;\n    }\n    else\n    {\n        float _8287;\n        if (_8275 == 1)\n        {\n            _8287 = _8272.y;\n        }\n        else\n        {\n            float _8295;\n            if (_8275 == 2)\n            {\n                _8295 = _8272.z;\n            }\n            else\n            {\n                _8295 = _8272.w;\n            }\n            _8287 = _8295;\n        }\n        _8279 = _8287;\n    }\n    return float(y < (_8279 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8325 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8330 = _8325.xz - vec2(0.5);\n    vec2 _8333 = floor(_8330);\n    vec2 _8337 = _8330 - _8333;\n    int _8341 = int(_8333.x);\n    int _8345 = int(_8333.y);\n    int _8349 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8357 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8341;\n    int param_1 = _8345;\n    float _8365 = _8325.y;\n    float param_2 = _8365;\n    int param_3 = _8349;\n    ivec2 param_4 = _8357;\n    int _8373 = _8341 + 1;\n    int param_5 = _8373;\n    int param_6 = _8345;\n    float param_7 = _8365;\n    int param_8 = _8349;\n    ivec2 param_9 = _8357;\n    int _8387 = _8345 + 1;\n    int param_10 = _8341;\n    int param_11 = _8387;\n    float param_12 = _8365;\n    int param_13 = _8349;\n    ivec2 param_14 = _8357;\n    int param_15 = _8373;\n    int param_16 = _8387;\n    float param_17 = _8365;\n    int param_18 = _8349;\n    ivec2 param_19 = _8357;\n    float _8417 = _8337.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8417), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8417), _8337.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8007 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8017 = _8007 + vec3(dot(_8007, _8007.yzx + vec3(33.3300018310546875)));\n    return fract((_8017.x + _8017.y) * _8017.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8031 = floor(p);\n    vec2 _8034 = fract(p);\n    vec2 _8042 = (_8034 * _8034) * (vec2(3.0) - (_8034 * 2.0));\n    vec2 _8047 = mod(_8031, vec2(period));\n    vec2 _8054 = mod(_8031 + vec2(1.0), vec2(period));\n    vec2 param = _8047;\n    vec2 param_1 = vec2(_8054.x, _8047.y);\n    float _8066 = _8042.x;\n    vec2 param_2 = vec2(_8047.x, _8054.y);\n    vec2 param_3 = _8054;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8066), mix(fa_hash21(param_2), fa_hash21(param_3), _8066), _8042.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8109 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8109 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8117 = xz * 3.0;\n    vec2 _8123 = mod(floor(_8117), vec2(3840.0));\n    vec2 param = _8123 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8141 = fract(_8117) - vec2(0.5);\n    vec2 param_1 = _8123 + vec2(3.0);\n    vec2 param_2 = _8123 + vec2(29.0);\n    vec2 _8159 = _8141 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8123 + vec2(17.0);\n    float _8171 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8174 = length(_8159);\n    float _8179 = _8174 - (_8171 * 0.3499999940395355224609375);\n    return (_8159 / vec2(max(_8174, 9.9999997473787516355514526367188e-05))) * ((sin(_8179 * 70.0) * (((1.0 - _8171) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8179)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8141.x), abs(_8141.y))))) * _8109);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8433 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8433;\n    float _8437 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8437;\n    float _8441 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8441;\n    if (((_8433 <= 0.0) && (_8437 <= 0.0)) && (_8441 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8459 = 1.0 - fa_shelter(param);\n    float _8461 = wet;\n    float _8462 = _8461 * _8459;\n    wet = _8462;\n    float _8464 = snow;\n    float _8465 = _8464 * _8459;\n    snow = _8465;\n    float _8467 = pud;\n    float _8468 = _8467 * _8459;\n    pud = _8468;\n    if (((_8462 <= 0.0) && (_8465 <= 0.0)) && (_8468 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8483 = s.normal;\n    float _8487 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8483).y);\n    float _8490 = s.metallic;\n    float _8492 = 1.0 - clamp(_8490, 0.0, 1.0);\n    float _8496 = 1.0 - _8487;\n    float _8497 = wet * _8496;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8497) * _8492));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8497);\n    float _8520 = (0.300000011920928955078125 * _8497) * _8492;\n    if (_8520 > s.clearcoat)\n    {\n        s.clearcoat = _8520;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8533;\n    if (pud > 0.0)\n    {\n        _8533 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8533 = 0.0;\n    }\n    if (_8533 > 0.0)\n    {\n        vec2 _8551 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8551 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8551 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8585 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8533) * _8496;\n        if (_8585 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8585));\n            float _8600 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8600 > 0.0)\n            {\n                vec2 param_5 = _8551;\n                float param_6 = _8600;\n                float param_7 = fa_footprint;\n                vec2 _8612 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8612.x, 0.0, _8612.y) * _8585);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8585));\n            s.metallic *= (1.0 - _8585);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8585);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8585);\n            s.clearcoat = max(s.clearcoat, _8585);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8487 * 0.949999988079071044921875));\n    s.metallic *= _8496;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8487);\n    s.clearcoat *= _8496;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8701 = float(3 << rootLevel);\n    float span = _8701;\n    vec3 _8707 = floor(rel / vec3(_8701));\n    bool _8710 = any(lessThan(_8707, vec3(0.0)));\n    bool _8718;\n    if (!_8710)\n    {\n        _8718 = any(greaterThanEqual(_8707, dims));\n    }\n    else\n    {\n        _8718 = _8710;\n    }\n    if (_8718)\n    {\n        return 0;\n    }\n    int _8738 = int((_8707.x + (dims.x * (_8707.y + (dims.y * _8707.z)))) + 0.5);\n    int param = base + (_8738 / 4);\n    int code = int(fa_light_texel(param)[_8738 & 3]);\n    vec3 org = _8707 * span;\n    int _8756 = rootLevel + 2;\n    for (int k = 0; (k < _8756) && (code > 0); k++)\n    {\n        float _8769 = span;\n        float _8770 = _8769 * 0.5;\n        span = _8770;\n        vec3 _8772 = org;\n        vec3 _8777 = step(_8772 + vec3(_8770), rel);\n        org = _8772 + (_8777 * _8770);\n        int _8795 = int(((_8777.x + (2.0 * _8777.y)) + (4.0 * _8777.z)) + 0.5);\n        int param_1 = (base + code) + (_8795 / 4);\n        code = int(fa_light_texel(param_1)[_8795 & 3]);\n    }\n    int _8812;\n    if (code < 0)\n    {\n        _8812 = -code;\n    }\n    else\n    {\n        _8812 = 0;\n    }\n    return _8812;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5569 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5572 = _5569.x;\n    float _5574 = _5569.z;\n    vec2 e = vec2(_5572, _5574);\n    if (_5569.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5574)) * ((_5572 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5572)) * ((_5574 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8827 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8835 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8843 = fa_light_texel(param_2);\n    float _8847 = max(_8827.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8855 = (fa_world_pos - _8827.xyz) / vec3(_8847);\n    int _8862 = region + int(_8843.x + 0.5);\n    int param_3 = _8862;\n    vec3 param_4 = _8855;\n    vec3 param_5 = _8835.xyz;\n    int param_6 = int(_8835.w + 0.5);\n    int _8876 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8876 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8891 = _8855 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8895 = _8862 + _8876;\n    int param_7 = _8895;\n    vec4 _8897 = fa_light_texel(param_7);\n    bool _8901 = _8897.x < 0.0;\n    int _8904;\n    if (_8901)\n    {\n        _8904 = min(int(_8897.y + 0.5), 8);\n    }\n    else\n    {\n        _8904 = 1;\n    }\n    float _8918 = 0.3257350027561187744140625 * n.y;\n    float _8922 = 0.3257350027561187744140625 * n.z;\n    float _8926 = 0.3257350027561187744140625 * n.x;\n    float _8933 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8940 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8949 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8956 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8969 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8979 = 8 + int(_8843.w);\n    int _8991;\n    float _9148;\n    float _9161;\n    float _9175;\n    for (int i = 0; i < _8904; i++)\n    {\n        if (_8901)\n        {\n            int param_8 = (_8895 + 1) + (i / 4);\n            _8991 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8991 = _8876;\n        }\n        vec4 brick = _8897;\n        if (_8901)\n        {\n            int param_9 = _8862 + _8991;\n            brick = fa_light_texel(param_9);\n        }\n        int _9024 = int(brick.x + 0.5);\n        int _9027 = _9024 & 15;\n        float _9031 = float(1 << _9027);\n        bool _9034 = !_8901;\n        bool _9040;\n        if (_9034)\n        {\n            _9040 = (_9024 & 16) != 0;\n        }\n        else\n        {\n            _9040 = _9034;\n        }\n        bool _9044 = (_9024 & 32) != 0;\n        vec3 spot = _8855;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8901)\n        {\n            vec3 _9053 = spot;\n            vec3 _9062 = clamp(_9053, brick.yzw, brick.yzw + vec3(3.0 * _9031));\n            float _9069 = 1.0 - (length(_9053 - _9062) / _9031);\n            within = _9069;\n            spot = _9062;\n            if (!(_9069 > 0.0))\n            {\n                continue;\n            }\n            float _9079 = 1.0 - within;\n            pull = within / max(_9079 * _9079, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8847 * _9031;\n            info.x = float(_9027);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9106 = (spot - brick.yzw) / vec3(_9031);\n        vec3 _9109 = floor(_9106);\n        vec3 _9111 = clamp(_9109, vec3(0.0), vec3(2.0));\n        vec3 _9116 = clamp(_9106 - _9111, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _8979; k++)\n        {\n            float _9134 = float(k & 1);\n            float _9138 = float((k >> 1) & 1);\n            float _9142 = float((k >> 2) & 1);\n            if (_9134 > 0.5)\n            {\n                _9148 = _9116.x;\n            }\n            else\n            {\n                _9148 = 1.0 - _9116.x;\n            }\n            if (_9138 > 0.5)\n            {\n                _9161 = _9116.y;\n            }\n            else\n            {\n                _9161 = 1.0 - _9116.y;\n            }\n            if (_9142 > 0.5)\n            {\n                _9175 = _9116.z;\n            }\n            else\n            {\n                _9175 = 1.0 - _9116.z;\n            }\n            float w = (_9148 * _9161) * _9175;\n            vec3 _9189 = _9111 + vec3(_9134, _9138, _9142);\n            int _9202 = int(((_9189.x + (4.0 * _9189.y)) + (16.0 * _9189.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8862 + _8991) + 1) + (_9202 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9222 = int(blocks[_9202 & 3]);\n            if (_9222 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9222 < 0))\n            {\n                continue;\n            }\n            vec2 _9250 = vec2(float(_9222 % 102) * 10.0, 1024.0 + (float(_9222 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9044)\n            {\n                vec2 param_11 = _9250 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9276 = ((_8891 - (brick.yzw + (_9189 * _9031))) * _8847) - moved;\n            float _9279 = length(_9276);\n            if (_9279 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9288 = _9276 / vec3(_9279);\n                float _9295 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9288, n)) * 0.5);\n                w *= (_9295 * _9295);\n                if (!_9040)\n                {\n                    vec3 param_12 = _9288;\n                    vec2 param_13 = (_9250 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9317 = fa_gi_fetch(param_13);\n                    float _9324 = min(_9279 / _8843.y, 1.0);\n                    float _9327 = _9317.x;\n                    if (_9324 > _9327)\n                    {\n                        float _9340 = max(_9317.y - (_9327 * _9327), 0.0);\n                        float _9345 = _9324 - _9327;\n                        float _9354 = _9340 / max(_9340 + (_9345 * _9345), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9354 * _9354) * _9354);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9250 + vec2(0.5, 10.5);\n            vec4 _9375 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9250 + vec2(1.5, 10.5);\n            vec4 _9381 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9250 + vec2(2.5, 10.5);\n            vec4 _9387 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9250 + vec2(3.5, 10.5);\n            vec4 _9393 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9250 + vec2(4.5, 10.5);\n            vec4 _9399 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9250 + vec2(5.5, 10.5);\n            vec4 _9406 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9250 + vec2(6.5, 10.5);\n            here += ((((((((((_9375.xyz * 0.2820948064327239990234375) + (vec3(_9375.w, _9381.xy) * _8918)) + (vec3(_9381.zw, _9387.x) * _8922)) + (_9387.yzw * _8926)) + (_9393.xyz * _8933)) + (vec3(_9393.w, _9399.xy) * _8940)) + (vec3(_9399.zw, _9406.x) * _8949)) + (_9406.yzw * _8956)) + (fa_gi_fetch(param_20).xyz * _8969)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9499 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9499 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9499 / total));\n        weights += _9499;\n        if (_9034 || (_9499 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9109, vec3(1.0)), 2.0);\n        }\n        if (_8901 && (_9499 > strongest))\n        {\n            strongest = _9499;\n            spacing = _8847 * _9031;\n            info.x = float(_9027);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8843.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9573 = !moving;\n    bool _9580;\n    if (_9573)\n    {\n        _9580 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9580 = _9573;\n    }\n    if (_9580)\n    {\n        return;\n    }\n    vec4 _9585 = slot;\n    float _9587 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9585;\n    spacing = _9587;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9596 = left * layer.w;\n    bool _9599 = !(left > 0.001000000047497451305389404296875);\n    bool _9606;\n    if (!_9599)\n    {\n        _9606 = !(_9596 > 0.0);\n    }\n    else\n    {\n        _9606 = _9599;\n    }\n    if (_9606)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9596);\n    left -= _9596;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9624 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _9629 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9629) && (i < 8); i++)\n    {\n        int param = _9624;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _9672 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _9672;\n        if (!(_9672.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9629 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_param_color(vec3 c)\n{\n    vec3 _580 = max(c, vec3(0.0));\n    vec3 _600 = mix(pow((_580 + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), _580 * vec3(0.077399380505084991455078125), step(_580, vec3(0.040449999272823333740234375)));\n    bvec3 _616 = bvec3(fa_mesh_fs_params[55].z > 0.5);\n    return vec3(_616.x ? _600.x : c.x, _616.y ? _600.y : c.y, _616.z ? _600.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6089;\n    if (fa_lm.z > 0.5)\n    {\n        _6089 = 0.0;\n    }\n    else\n    {\n        _6089 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6105 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6089 >= 1.0) && (!_6105))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6120 = fa_light_texel(param_1);\n    bool _6135;\n    if (_6105)\n    {\n        _6135 = (int(_6120.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6135 = _6105;\n    }\n    if (_6135)\n    {\n        return 0.0;\n    }\n    bool _6140 = _6089 < 1.0;\n    bool _6146;\n    if (_6140)\n    {\n        _6146 = _6120.w > 0.5;\n    }\n    else\n    {\n        _6146 = _6140;\n    }\n    return _6146 ? _6089 : 1.0;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _899 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _912 = (c - (ru * hx)) - p;\n        vec3 _918 = ru * (2.0 * hx);\n        float _924 = max(dot(_918, _918), 9.9999999392252902907785028219223e-09);\n        float _928 = dot(_912, _918);\n        float t = clamp((-_928) / _924, 0.0, 1.0);\n        if (_899)\n        {\n            float _943 = dot(r, _918);\n            float _949 = _924 - (_943 * _943);\n            if (abs(_949) > (9.9999997473787516355514526367188e-06 * _924))\n            {\n                t = clamp(((dot(r, _912) * _943) - _928) / _949, 0.0, 1.0);\n            }\n        }\n        return (p + _912) + (_918 * t);\n    }\n    vec3 q = p;\n    float _981 = dot(r, axis);\n    bool _989;\n    if (_899)\n    {\n        _989 = abs(_981) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _989 = _899;\n    }\n    if (_989)\n    {\n        float _999 = dot(c - p, axis) / _981;\n        if (_999 > 0.0)\n        {\n            q = p + (r * _999);\n        }\n    }\n    vec3 _1012 = q - c;\n    vec2 xy = vec2(dot(_1012, ru), dot(_1012, uu));\n    if (shape > 0.5)\n    {\n        float _1027 = length(xy);\n        if (_1027 > hx)\n        {\n            xy *= (hx / _1027);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _622 = abs(d);\n    float _624 = _622.x;\n    float _626 = _622.y;\n    bool _627 = _624 >= _626;\n    bool _635;\n    if (_627)\n    {\n        _635 = _624 >= _622.z;\n    }\n    else\n    {\n        _635 = _627;\n    }\n    int _636;\n    if (_635)\n    {\n        _636 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _649;\n        if (_626 >= _622.z)\n        {\n            _649 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _649 = (d.z > 0.0) ? 4 : 5;\n        }\n        _636 = _649;\n    }\n    return _636;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _819 = dot(d, right);\n    float _823 = dot(d, up);\n    float _834;\n    if (((_819 * _819) + (_823 * _823)) > 1.0000000133514319600180897396058e-10)\n    {\n        _834 = atan(_823, _819) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _834 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_834 - floor(_834)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1065 = fa_light_base(param);\n    bool _1069 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1065;\n    vec4 _1073 = fa_light_texel(param_1);\n    int param_2 = _1065 + 1;\n    vec4 _1078 = fa_light_texel(param_2);\n    float _1081 = _1078.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1091 = _1069 && (_1081 > 2.5);\n    fa_light_is_area = _1091;\n    bool _1093 = _1081 < 0.5;\n    vec3 l;\n    if (_1093)\n    {\n        l = normalize(_1073.xyz);\n        if (_1069)\n        {\n            int param_3 = _1065 + 6;\n            vec4 _1107 = fa_light_texel(param_3);\n            if (_1107.z > 0.5)\n            {\n                int param_4 = _1065 + 4;\n                vec4 _1117 = fa_light_texel(param_4);\n                int param_5 = _1065 + 5;\n                vec4 _1122 = fa_light_texel(param_5);\n                vec2 param_6 = _1107.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1117.xyz) * _1117.w, (-dot(world_pos, _1122.xyz)) * _1122.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1152 = _1073.xyz;\n        vec3 _1154 = _1152 - world_pos;\n        vec3 to_light = _1154;\n        float _1157 = length(_1154);\n        float reach = _1157;\n        bool front = true;\n        if (_1091)\n        {\n            int param_8 = _1065 + 7;\n            reach = max(_1157 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1065 + 4;\n            vec4 _1181 = fa_light_texel(param_9);\n            int param_10 = _1065 + 5;\n            vec4 _1186 = fa_light_texel(param_10);\n            int param_11 = _1065 + 6;\n            vec4 _1191 = fa_light_texel(param_11);\n            float _1192 = _1191.w;\n            int param_12 = _1065 + 2;\n            vec3 _1199 = normalize(fa_light_texel(param_12).xyz);\n            bool _1201 = _1192 > 1.5;\n            bool _1209;\n            if (!_1201)\n            {\n                _1209 = dot(_1199, to_light) < 0.0;\n            }\n            else\n            {\n                _1209 = _1201;\n            }\n            front = _1209;\n            vec3 r = vec3(0.0);\n            bool _1215 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1226;\n            if (_1215)\n            {\n                _1226 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1226 = _1215;\n            }\n            vec4 _1227;\n            if (_1226)\n            {\n                _1227 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1227 = fa_mesh_fs_params[0];\n            }\n            vec3 _1240 = _1227.xyz - world_pos;\n            bool _1244 = dot(n, n) > 0.5;\n            bool _1252;\n            if (_1244)\n            {\n                _1252 = dot(_1240, _1240) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1252 = _1244;\n            }\n            if (_1252)\n            {\n                r = reflect(-normalize(_1240), normalize(n));\n            }\n            vec3 param_13 = _1152;\n            vec3 param_14 = _1199;\n            vec3 param_15 = _1181.xyz;\n            vec3 param_16 = _1186.xyz;\n            float param_17 = _1181.w;\n            float param_18 = _1186.w;\n            float param_19 = _1192;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1288 = length(to_light);\n        dist = _1288;\n        l = to_light / vec3(max(_1288, 9.9999997473787516355514526367188e-05));\n        float _1302 = reach / max(_1073.w, 0.001000000047497451305389404296875);\n        float _1308 = clamp(1.0 - (_1302 * _1302), 0.0, 1.0);\n        float _1310;\n        if (front)\n        {\n            _1310 = _1308 * _1308;\n        }\n        else\n        {\n            _1310 = 0.0;\n        }\n        atten = _1310;\n        bool _1321 = _1081 < 2.5;\n        if ((_1081 > 1.5) && _1321)\n        {\n            int param_22 = _1065 + 2;\n            vec4 _1329 = fa_light_texel(param_22);\n            float _1339 = _1329.w;\n            int param_23 = _1065 + 3;\n            vec4 _1344 = fa_light_texel(param_23);\n            float _1345 = _1344.x;\n            float cos_inner = _1345;\n            if (_1345 > 1.5)\n            {\n                cos_inner = mix(_1339, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1339, cos_inner, dot(-l, normalize(_1329.xyz)));\n        }\n        if (_1069 && (_1081 < 1.5))\n        {\n            int param_24 = _1065 + 6;\n            vec4 _1369 = fa_light_texel(param_24);\n            if (_1369.z > 0.5)\n            {\n                vec3 _1377 = -to_light;\n                int param_25 = _1065 + 4;\n                int param_26 = _1065 + 5;\n                vec3 _1391 = fa_light_texel(param_25).xyz;\n                vec3 _1395 = fa_light_texel(param_26).xyz;\n                vec3 _1404 = vec3(dot(_1377, _1391), dot(_1377, _1395), dot(_1377, cross(_1391, _1395)));\n                vec3 param_27 = _1404;\n                int _1408 = fa_cube_face(param_27);\n                int param_28 = _1408;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1435 = vec2(dot(_1404, cross(param_29, param_30)), dot(_1404, param_30)) / vec2(max(dot(_1404, param_29), 9.9999997473787516355514526367188e-05));\n                int _1439 = _1408 / 3;\n                vec2 param_31 = _1369.xy + (vec2(float(_1408 - (_1439 * 3)), float(_1439)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1435.x), 0.5 - (0.5 * _1435.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1065 + 7;\n            vec4 _1469 = fa_light_texel(param_33);\n            if (_1469.z > 0.5)\n            {\n                int param_34 = _1065 + 2;\n                int param_35 = _1065 + 4;\n                int param_36 = _1065 + 5;\n                vec2 param_37 = _1469.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1069 && _1321)\n            {\n                int param_42 = _1065 + 6;\n                vec4 _1516 = fa_light_texel(param_42);\n                int param_43 = _1065 + 7;\n                vec4 _1521 = fa_light_texel(param_43);\n                bool _1524 = _1516.z > 0.5;\n                bool _1531;\n                if (!_1524)\n                {\n                    _1531 = _1521.z > 0.5;\n                }\n                else\n                {\n                    _1531 = _1524;\n                }\n                if (_1531)\n                {\n                    int param_44 = _1065 + 2;\n                    vec4 _1538 = fa_light_texel(param_44);\n                    vec3 _1542 = normalize(_1538.xyz);\n                    int param_45 = _1065 + 4;\n                    vec4 _1547 = fa_light_texel(param_45);\n                    int param_46 = _1065 + 5;\n                    vec4 _1552 = fa_light_texel(param_46);\n                    if (_1524)\n                    {\n                        vec3 _1560 = -to_light;\n                        float _1567 = _1538.w;\n                        float _1583 = 0.5 / max(dot(_1560, _1542) * (sqrt(max(1.0 - (_1567 * _1567), 0.0)) / max(_1567, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1516.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1560, _1547.xyz) * _1583), 0.5 - (dot(_1560, _1552.xyz) * _1583));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1521.z > 0.5)\n                    {\n                        vec2 param_49 = _1521.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1542;\n                        vec3 param_52 = _1547.xyz;\n                        vec3 param_53 = _1552.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11477 = _1078.xyz * atten;\n    if (_1069)\n    {\n        _11477 *= fa_light_tint;\n    }\n    int _1652;\n    if (_1093)\n    {\n        _1652 = 0;\n    }\n    else\n    {\n        _1652 = ((_1081 > 1.5) && (_1081 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11477, atten, 1.0, dist, _1652);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _6216 = n < 0;\n    bool _6223;\n    if (!_6216)\n    {\n        _6223 = n >= fa_light_count();\n    }\n    else\n    {\n        _6223 = _6216;\n    }\n    if (_6223)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6231 = fa_cl_light(param);\n    int param_1 = _6231;\n    float _6235 = fa_baked_keep(param_1);\n    if (_6235 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6231;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _6251 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_6251.direction, _6251.color * _6235, _6251.attenuation * _6235, _6251.shadow, _6251._distance, _6251.type);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2389;\n    if (i == 0)\n    {\n        _2389 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2407;\n        if (i == 1)\n        {\n            _2407 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2415;\n            if (i == 2)\n            {\n                _2415 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2415 = fa_shadows[24].w;\n            }\n            _2407 = _2415;\n        }\n        _2389 = _2407;\n    }\n    return _2389;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2858 = fa_vsm_texel(param);\n    int _2861 = entry & 3;\n    float _2864;\n    if (_2861 == 0)\n    {\n        _2864 = _2858.x;\n    }\n    else\n    {\n        float _2872;\n        if (_2861 == 1)\n        {\n            _2872 = _2858.y;\n        }\n        else\n        {\n            float _2880;\n            if (_2861 == 2)\n            {\n                _2880 = _2858.z;\n            }\n            else\n            {\n                _2880 = _2858.w;\n            }\n            _2872 = _2880;\n        }\n        _2864 = _2872;\n    }\n    return _2864;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2907 = 0.125 * exp2(float(level));\n    float _2913 = exp2(float(got - level));\n    float _2936 = _2907 * _2913;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2907)) + vec2(0.5))) / vec2(_2913)) * _2936), _2936, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2955 = 0.125 * exp2(float(level));\n    vec2 _2964 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2955));\n    float _2966 = _2964.x;\n    bool _2967 = _2966 < 0.0;\n    bool _2974;\n    if (!_2967)\n    {\n        _2974 = _2964.y < 0.0;\n    }\n    else\n    {\n        _2974 = _2967;\n    }\n    bool _2981;\n    if (!_2974)\n    {\n        _2981 = _2966 >= 64.0;\n    }\n    else\n    {\n        _2981 = _2974;\n    }\n    bool _2988;\n    if (!_2981)\n    {\n        _2988 = _2964.y >= 64.0;\n    }\n    else\n    {\n        _2988 = _2981;\n    }\n    if (_2988)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3004 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2964)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3004.y * 64) + _3004.x;\n    float _3016 = fa_vsm_entry(param, param_1);\n    if (_3016 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3028 = (int(_3016 + 0.5) >> 14) & 15;\n    if (_3028 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3028;\n        vec2 param_4 = _2964;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3016);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2964 * _2955), _2955, _3016);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3065 = int(found.w + 0.5);\n    int _3073 = (_3065 & 16383) - 1;\n    int _3079 = int(fa_shadows[44].w + 0.5);\n    float _3083 = found.z * 0.0078125;\n    float _3088;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3088 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3088 = found.z * 0.01171875;\n    }\n    float _3101 = _3088 * b.z;\n    int _3127 = _3073 / _3079;\n    vec2 _3138 = vec2(float(_3073 - (_3127 * _3079)), float(_3127)) * 136.0;\n    uv = ((_3138 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3101)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3138 + vec2(0.5)) / fa_shadows[46].xy, (_3138 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3172 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3177;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3177 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3177 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3101)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3177 * (1.0 + (0.5 * b.w))) / _3172), _3083, _3172, ((_3083 * min(b.w, 3.0)) * 0.5) / _3172);\n    fa_vsm_fresh = float(_3065 >> 18);\n    return (_3065 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2705 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2710 = clamp(dot(n, l), 0.0, 1.0);\n    float _2716 = sqrt(1.0 - (_2710 * _2710));\n    float _2724 = min(_2716 / max(_2710, 0.20000000298023223876953125), 4.0);\n    float _2729;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2729 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2729 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2754 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2729 * _2716)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2754.xy;\n    z = vec4(0.0);\n    float _2762 = _2754.x;\n    bool _2765 = _2762 < rect.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > rect.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2754.y < rect.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2754.y > rect.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    bool _2799;\n    if (!_2792)\n    {\n        _2799 = _2754.z > 1.0;\n    }\n    else\n    {\n        _2799 = _2792;\n    }\n    if (_2799)\n    {\n        return false;\n    }\n    float _2808;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2808 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2808 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2754.z - ((_2808 * (1.0 + (0.5 * _2724))) / _2705), fa_shadows[ci * 1 + 20].x, _2705, ((fa_shadows[ci * 1 + 20].x * min(_2724, 3.0)) * 0.5) / _2705);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2448 = fa_shadow_depth(param, param_1);\n    float _2452;\n    if (conv.x < 0.5)\n    {\n        _2452 = _2448;\n    }\n    else\n    {\n        _2452 = (conv.y * conv.z) / (conv.z - (_2448 * (conv.z - conv.y)));\n    }\n    return _2452;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2350;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2350 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2350 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2350, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2498 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2504 = vec2(cos(_2498), sin(_2498));\n    vec2 dir = _2504;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2513;\n        if (k < 0.0)\n        {\n            _2513 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2513 = k;\n        }\n        float _2536 = clamp((_2513 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2554 = sqrt((float(i) + 0.5) * 0.0625) * _2536;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2554));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2568 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2568 < (zr - (_2554 * plane)))\n            {\n                sum += _2568;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2596 = sum / cnt;\n        float _2606;\n        if (k < 0.0)\n        {\n            _2606 = (-k) / max(_2596, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2606 = k;\n        }\n        fa_shadow_want = ((max(zr - _2596, 0.0) * unit) * _2606) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2504;\n    }\n    float lit = 0.0;\n    int _2640 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2640; i_1++)\n    {\n        float _2659 = sqrt((float(i_1) + 0.5) / float(_2640)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2659));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2659 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2640);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4161 = int(fa_shadows[25].x + 0.5);\n    if (_4161 < 1)\n    {\n        return 1.0;\n    }\n    bool _4170 = fa_shadows[29].y > 0.5;\n    float _4180 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4183;\n    if (_4170)\n    {\n        _4183 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4161 - 1;\n        _4183 = fa_shadow_split_at(param);\n    }\n    if (_4180 > _4183)\n    {\n        return 1.0;\n    }\n    int _4205 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4170)\n    {\n        int _4222 = int(fa_shadows[45].w + 0.5);\n        float _4237 = log2(max(((fa_shadows[45].x * _4180) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4242 = clamp(int(floor(_4237)), 0, _4222);\n        own = _4242;\n        if (((fa_shadows[25].y > 0.0) && (_4237 > 0.0)) && (_4242 < _4222))\n        {\n            t = clamp((fract(_4237) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4267 = (_4205 == 2) && (own < _4222);\n        wide = _4267;\n        int _4269;\n        if (_4267)\n        {\n            _4269 = min((own + 2), _4222);\n        }\n        else\n        {\n            _4269 = own;\n        }\n        m = _4269;\n        end = _4222 + 1;\n        tries = _4222 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4285 = _4161 > 1;\n        bool _4292;\n        if (_4285)\n        {\n            _4292 = _4180 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4292 = _4285;\n        }\n        if (_4292)\n        {\n            m = 1;\n        }\n        bool _4296 = _4161 > 2;\n        bool _4303;\n        if (_4296)\n        {\n            _4303 = _4180 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4303 = _4296;\n        }\n        if (_4303)\n        {\n            m = 2;\n        }\n        bool _4307 = _4161 > 3;\n        bool _4314;\n        if (_4307)\n        {\n            _4314 = _4180 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4314 = _4307;\n        }\n        if (_4314)\n        {\n            m = 3;\n        }\n        int _4318 = min(_4161, 4);\n        end = _4318;\n        tries = _4318;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4170)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4354 = clamp(dot(n, l), 0.0, 1.0);\n        float _4360 = sqrt(1.0 - (_4354 * _4354));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4360, min(_4360 / max(_4354, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4453;\n    int _4524;\n    float _4552;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4170)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4407 = fa_vsm_page_at(param_1, param_2);\n            float _4409 = _4407.w;\n            bool _4410 = _4409 >= 0.0;\n            has = _4410;\n            none = (_4409 > (-1.5)) && (!_4410);\n            if (_4410)\n            {\n                vec4 param_3 = _4407;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4430 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4430;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4446 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4446;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4453 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4453 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4205;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4453;\n            float _4495 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4495;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4524 = end;\n            }\n            else\n            {\n                _4524 = m + 1;\n            }\n            m = _4524;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4170)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4552 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4552 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4571 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4552, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4180 - (fa_shadow_split_at(param_29) - _4571)) / _4571, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4170)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4170)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4620 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4180 - (fa_shadows[24].x - _4620)) / _4620, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4641;\n        if ((found + 1) < _4161)\n        {\n            _4641 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4641 = 1.0;\n        }\n        s = mix(s, _4641, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4830 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4836;\n    if (_4830)\n    {\n        _4836 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4836 = _4830;\n    }\n    if (_4836)\n    {\n        float _4850 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4858 = vec4(fa_world_pos, 1.0);\n        float _4864 = dot(fa_mesh_fs_params[28], _4858);\n        if (_4864 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4883 = vec2(dot(fa_mesh_fs_params[26], _4858), dot(fa_mesh_fs_params[27], _4858)) / vec2(_4864);\n            float _4888 = (_4883.x * 0.5) + 0.5;\n            float _4892;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4892 = (_4883.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4892 = 0.5 - (_4883.y * 0.5);\n            }\n            bool _4908 = _4888 >= 0.0;\n            bool _4914;\n            if (_4908)\n            {\n                _4914 = _4888 < 1.0;\n            }\n            else\n            {\n                _4914 = _4908;\n            }\n            bool _4920;\n            if (_4914)\n            {\n                _4920 = _4892 >= 0.0;\n            }\n            else\n            {\n                _4920 = _4914;\n            }\n            bool _4926;\n            if (_4920)\n            {\n                _4926 = _4892 < 1.0;\n            }\n            else\n            {\n                _4926 = _4920;\n            }\n            if (_4926)\n            {\n                ivec2 _4942 = clamp(ivec2(vec2(_4888, _4892) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4950 = texelFetch(fa_screen_tex_fa_shadow_smp, _4942, 0);\n                bool _4953 = _4950.w > 0.5;\n                bool _4969;\n                if (_4953)\n                {\n                    _4969 = abs(_4850 - _4950.x) <= (((0.00200000009499490261077880859375 * _4850) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4969 = _4953;\n                }\n                if (_4969)\n                {\n                    rt_hit = true;\n                    rt_vis = _4950.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4989 = texelFetch(fa_screen_tex_fa_shadow_smp, _4942 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4990 = _4989.x;\n                        if (_4990 < 16777214.0)\n                        {\n                            float param = _4990;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5003 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5003)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5016 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5016;\n    }\n    if (rt_hit)\n    {\n        float _5021;\n        if (_5003)\n        {\n            _5021 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5021 = rt_vis;\n        }\n        return _5021;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5039 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5046 = texelFetch(fa_screen_tex_fa_shadow_smp, _5039, 0);\n    bool _5049 = _5046.w > 0.5;\n    bool _5059;\n    if (_5049)\n    {\n        _5059 = abs(d - _5046.x) <= tol;\n    }\n    else\n    {\n        _5059 = _5049;\n    }\n    if (_5059)\n    {\n        best = min(best, mod(floor(_5046.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5039;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3236 = int(face.y + 0.5);\n    int _3247 = 32 >> _3236;\n    int _3250 = 32 >> ((want < _3236) ? _3236 : want);\n    int n = _3250;\n    vec2 _3262 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3274 = ivec2(clamp(floor(_3262 * float(_3250)), vec2(0.0), vec2(float(_3250 - 1))));\n    ivec2 page = _3274;\n    int _3292 = (((((_3247 * _3247) - (_3250 * _3250)) * 4) / 3) + (_3274.y * _3250)) + _3274.x;\n    int param = int(face.x + 0.5) + (_3292 >> 2);\n    vec4 _3302 = fa_light_texel(param);\n    int _3305 = _3292 & 3;\n    float _3309;\n    if (_3305 == 0)\n    {\n        _3309 = _3302.x;\n    }\n    else\n    {\n        float _3317;\n        if (_3305 == 1)\n        {\n            _3317 = _3302.y;\n        }\n        else\n        {\n            float _3325;\n            if (_3305 == 2)\n            {\n                _3325 = _3302.z;\n            }\n            else\n            {\n                _3325 = _3302.w;\n            }\n            _3317 = _3325;\n        }\n        _3309 = _3317;\n    }\n    if (_3309 < 0.5)\n    {\n        return -1;\n    }\n    int _3344 = int(_3309 + 0.5);\n    int _3348 = (_3344 >> 14) & 15;\n    int _3350 = 32 >> _3348;\n    n = _3350;\n    float _3353 = float(_3350);\n    page = ivec2(clamp(floor(_3262 * _3353), vec2(0.0), vec2(float(_3350 - 1))));\n    int _3365 = (_3344 & 16383) - 1;\n    int _3370 = int(fa_shadows[44].w + 0.5);\n    float _3381 = ((2.0 * face.z) * q.z) / (_3353 * 128.0);\n    float _3386;\n    if (biases.y > 0.0)\n    {\n        _3386 = biases.y;\n    }\n    else\n    {\n        _3386 = 1.5 * _3381;\n    }\n    vec3 _3400 = q + (dq * _3386);\n    float _3408 = _3400.z;\n    int _3428 = _3365 / _3370;\n    vec2 _3438 = vec2(float(_3365 - (_3428 * _3370)), float(_3428)) * 136.0;\n    uv = ((_3438 + vec2(4.0)) + clamp(((((_3400.xy / vec2((2.0 * face.z) * max(_3408, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3438 + vec2(0.5)) / fa_shadows[46].xy, (_3438 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3468;\n    if (biases.x > 0.0)\n    {\n        _3468 = biases.x;\n    }\n    else\n    {\n        _3468 = 1.5 * _3381;\n    }\n    z = vec4(_3408 - (_3468 * (1.0 + (0.5 * biases.z))), _3381, (_3381 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3344 >> 18);\n    return _3348;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3502 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3509;\n    if (!_3502)\n    {\n        _3509 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3509 = _3502;\n    }\n    if (_3509)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3522 = fa_light_texel(param);\n    float _3523 = _3522.x;\n    if (_3523 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3532 = int(_3523 + 0.5);\n    int param_1 = _3532;\n    vec4 _3536 = fa_light_texel(param_1);\n    int param_2 = _3532 + 1;\n    vec4 _3541 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3544 = _3536.y;\n    if (_3544 > 0.0)\n    {\n        float _3561 = 1.0 - smoothstep(0.75 * _3544, _3544, length(world - fa_shadows[27].xyz));\n        fade = _3561;\n        if (_3561 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3569 = _3536.x;\n    bool _3570 = _3569 > 2.5;\n    int face = 0;\n    bool _3574 = _3569 > 3.5;\n    bool _3586;\n    if (!_3574)\n    {\n        bool _3579 = !_3570;\n        bool _3585;\n        if (_3579)\n        {\n            _3585 = _3569 > 1.5;\n        }\n        else\n        {\n            _3585 = _3579;\n        }\n        _3586 = _3585;\n    }\n    else\n    {\n        _3586 = _3574;\n    }\n    if (_3586)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3600 = clamp(dot(n, l), 0.0, 1.0);\n    float _3606 = sqrt(1.0 - (_3600 * _3600));\n    int _3611 = int(_3536.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3570)\n    {\n        int param_4 = _3532 + 2;\n        vec4 _3630 = fa_light_texel(param_4);\n        int param_5 = (_3532 + 3) + face;\n        vec4 _3637 = fa_light_texel(param_5);\n        if (_3637.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3648 = world - lpos;\n        vec3 axis;\n        if (_3574)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3648;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3606;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3532 + 4;\n            vec3 _3678 = fa_light_texel(param_12).xyz;\n            int param_13 = _3532 + 5;\n            vec3 _3684 = fa_light_texel(param_13).xyz;\n            int param_14 = _3532 + 6;\n            vec3 _3690 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3648, _3678), dot(_3648, _3684), dot(_3648, _3690));\n            vec3 _3710 = vec3(dot(n, _3678), dot(n, _3684), dot(n, _3690));\n            axis = _3710;\n            dq = _3710 * _3606;\n        }\n        planes = _3630.xy;\n        bool _3720 = q.z < _3630.x;\n        bool _3729;\n        if (!_3720)\n        {\n            _3729 = q.z > planes.y;\n        }\n        else\n        {\n            _3729 = _3720;\n        }\n        bool _3742;\n        if (!_3729)\n        {\n            _3742 = abs(q.x) > (_3630.w * q.z);\n        }\n        else\n        {\n            _3742 = _3729;\n        }\n        bool _3755;\n        if (!_3742)\n        {\n            _3755 = abs(q.y) > (_3630.w * q.z);\n        }\n        else\n        {\n            _3755 = _3742;\n        }\n        if (_3755)\n        {\n            return 1.0;\n        }\n        float _3762 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3541.xy, min(sqrt(1.0 - (_3762 * _3762)) / max(abs(dot(n, _3648)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3637.xy, _3630.w, 0.0);\n        int _3835 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3630.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3541.z)), int(_3637.z + 0.5), 5);\n        own = _3835;\n        bool _3840 = (_3611 == 2) && (_3835 < 5);\n        wide = _3840;\n        tries = _3840 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3849 = (_3532 + 2) + (face * 6);\n        int param_15 = _3849;\n        int param_16 = _3849 + 1;\n        int param_17 = _3849 + 3;\n        vec4 _3863 = fa_light_texel(param_17);\n        int param_18 = _3849 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3849 + 5;\n        vec4 _3872 = fa_light_texel(param_19);\n        float _3884 = _3872.x * max(dot(_3863, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3901 = clamp(dot(n, _3863.xyz), -1.0, 1.0);\n        float _3920 = min(sqrt(1.0 - (_3901 * _3901)) / max(abs(dot(n, world - lpos)) / max(dot(_3863, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3923 = _3541.y;\n        float _3925;\n        if (_3923 > 0.0)\n        {\n            _3925 = _3923;\n        }\n        else\n        {\n            _3925 = 1.5 * _3884;\n        }\n        vec4 _3945 = vec4(world + (n * (_3925 * _3606)), 1.0);\n        float _3949 = dot(_3863, _3945);\n        if (_3949 < _3872.y)\n        {\n            return 1.0;\n        }\n        vec2 _3966 = vec2(dot(fa_light_texel(param_15), _3945), dot(fa_light_texel(param_16), _3945)) / vec2(_3949);\n        uv = _3966;\n        bool _3971 = _3966.x < rect.x;\n        bool _3980;\n        if (!_3971)\n        {\n            _3980 = uv.x > rect.z;\n        }\n        else\n        {\n            _3980 = _3971;\n        }\n        bool _3989;\n        if (!_3980)\n        {\n            _3989 = uv.y < rect.y;\n        }\n        else\n        {\n            _3989 = _3980;\n        }\n        bool _3998;\n        if (!_3989)\n        {\n            _3998 = uv.y > rect.w;\n        }\n        else\n        {\n            _3998 = _3989;\n        }\n        if (_3998)\n        {\n            return 1.0;\n        }\n        float _4004 = _3541.x;\n        float _4006;\n        if (_4004 > 0.0)\n        {\n            _4006 = _4004;\n        }\n        else\n        {\n            _4006 = 1.5 * _3884;\n        }\n        z = vec4(_3949 - (_4006 * (1.0 + (0.5 * _3920))), _3884, (_3884 * min(_3920, 3.0)) * 0.5, 0.0);\n        planes = _3872.yz;\n    }\n    float s = -1.0;\n    int _4046;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4078;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3570)\n        {\n            if (wide)\n            {\n                _4046 = min((own + 2), 5);\n            }\n            else\n            {\n                _4046 = own;\n            }\n            int param_20 = _4046;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4067 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4067;\n            if (_4067 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4078 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4078 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3611;\n        float param_37 = _3536.w;\n        float param_38 = _4078;\n        float _4121 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4121 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4121;\n        if (_3570)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4141;\n    if (s < 0.0)\n    {\n        _4141 = 1.0;\n    }\n    else\n    {\n        _4141 = mix(1.0, s, fade);\n    }\n    return _4141;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5079 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5085;\n    if (_5079)\n    {\n        _5085 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5085 = _5079;\n    }\n    bool _5091;\n    if (_5085)\n    {\n        _5091 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5091 = _5085;\n    }\n    if (_5091)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5103 = fa_light_texel(param);\n        float _5104 = _5103.z;\n        if (_5104 > 0.5)\n        {\n            traced = true;\n            float _5117 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5122 = fa_rt_slope;\n            float _5123 = ((0.00200000009499490261077880859375 * _5117) + 0.00999999977648258209228515625) + _5122;\n            vec4 _5129 = vec4(world, 1.0);\n            float _5134 = dot(fa_mesh_fs_params[28], _5129);\n            if (_5134 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5151 = vec2(dot(fa_mesh_fs_params[26], _5129), dot(fa_mesh_fs_params[27], _5129)) / vec2(_5134);\n                float _5156 = (_5151.x * 0.5) + 0.5;\n                float _5160;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5160 = (_5151.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5160 = 0.5 - (_5151.y * 0.5);\n                }\n                bool _5176 = _5156 >= 0.0;\n                bool _5182;\n                if (_5176)\n                {\n                    _5182 = _5156 < 1.0;\n                }\n                else\n                {\n                    _5182 = _5176;\n                }\n                bool _5188;\n                if (_5182)\n                {\n                    _5188 = _5160 >= 0.0;\n                }\n                else\n                {\n                    _5188 = _5182;\n                }\n                bool _5194;\n                if (_5188)\n                {\n                    _5194 = _5160 < 1.0;\n                }\n                else\n                {\n                    _5194 = _5188;\n                }\n                if (_5194)\n                {\n                    ivec2 _5201 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5212 = clamp(ivec2(vec2(_5156, _5160) * fa_mesh_fs_params[24].zw), ivec2(0), _5201 - ivec2(1));\n                    bool _5215 = _5104 < 1.5;\n                    float _5216;\n                    if (_5215)\n                    {\n                        _5216 = 1.0;\n                    }\n                    else\n                    {\n                        _5216 = (_5104 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5230 = texelFetch(fa_screen_tex_fa_shadow_smp, _5212, 0);\n                    bool _5233 = _5230.w > 0.5;\n                    bool _5243;\n                    if (_5233)\n                    {\n                        _5243 = abs(_5117 - _5230.x) <= _5123;\n                    }\n                    else\n                    {\n                        _5243 = _5233;\n                    }\n                    if (_5243)\n                    {\n                        best = mod(floor(_5230.z / _5216), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5212;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5212 + ivec2(-1);\n                        ivec2 param_2 = _5201;\n                        float param_3 = _5117;\n                        float param_4 = _5123;\n                        float param_5 = _5216;\n                        float param_6 = best;\n                        float _5268 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5268;\n                        ivec2 param_7 = _5212 + ivec2(0, -1);\n                        ivec2 param_8 = _5201;\n                        float param_9 = _5117;\n                        float param_10 = _5123;\n                        float param_11 = _5216;\n                        float param_12 = _5268;\n                        float _5283 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5283;\n                        ivec2 param_13 = _5212 + ivec2(1, -1);\n                        ivec2 param_14 = _5201;\n                        float param_15 = _5117;\n                        float param_16 = _5123;\n                        float param_17 = _5216;\n                        float param_18 = _5283;\n                        float _5298 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5298;\n                        ivec2 param_19 = _5212 + ivec2(-1, 0);\n                        ivec2 param_20 = _5201;\n                        float param_21 = _5117;\n                        float param_22 = _5123;\n                        float param_23 = _5216;\n                        float param_24 = _5298;\n                        float _5313 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5313;\n                        ivec2 param_25 = _5212 + ivec2(1, 0);\n                        ivec2 param_26 = _5201;\n                        float param_27 = _5117;\n                        float param_28 = _5123;\n                        float param_29 = _5216;\n                        float param_30 = _5313;\n                        float _5328 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5328;\n                        ivec2 param_31 = _5212 + ivec2(-1, 1);\n                        ivec2 param_32 = _5201;\n                        float param_33 = _5117;\n                        float param_34 = _5123;\n                        float param_35 = _5216;\n                        float param_36 = _5328;\n                        float _5343 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5343;\n                        ivec2 param_37 = _5212 + ivec2(0, 1);\n                        ivec2 param_38 = _5201;\n                        float param_39 = _5117;\n                        float param_40 = _5123;\n                        float param_41 = _5216;\n                        float param_42 = _5343;\n                        float _5358 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5358;\n                        ivec2 param_43 = _5212 + ivec2(1);\n                        ivec2 param_44 = _5201;\n                        float param_45 = _5117;\n                        float param_46 = _5123;\n                        float param_47 = _5216;\n                        float param_48 = _5358;\n                        float _5373 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5373;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5392 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5201.x, 0), 0);\n                        float _5396;\n                        if (_5215)\n                        {\n                            _5396 = _5392.y;\n                        }\n                        else\n                        {\n                            float _5404;\n                            if (_5104 < 2.5)\n                            {\n                                _5404 = _5392.z;\n                            }\n                            else\n                            {\n                                _5404 = _5392.w;\n                            }\n                            _5396 = _5404;\n                        }\n                        if (_5396 < 16777214.0)\n                        {\n                            float param_49 = _5396;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5423 = !traced;\n    bool _5430;\n    if (!_5423)\n    {\n        _5430 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5430 = _5423;\n    }\n    if (_5430)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5443 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5443;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5815 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5822;\n    if (!_5815)\n    {\n        _5822 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5822 = _5815;\n    }\n    if (_5822)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5835 = fa_light_texel(param);\n    float _5836 = _5835.y;\n    float len = _5836;\n    if (_5836 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5846 = fa_mesh_fs_params[71].x > 0.0;\n    bool _5854;\n    if (_5846)\n    {\n        _5854 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _5854 = _5846;\n    }\n    vec4 _5855;\n    if (_5854)\n    {\n        _5855 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _5855 = fa_mesh_fs_params[0];\n    }\n    float _5866 = length(world - _5855.xyz);\n    float _5875 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5866);\n    if (_5875 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5881 = len;\n    float _5884 = min(_5881, 0.89999997615814208984375 * dist);\n    len = _5884;\n    float _5890 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5866);\n    float _5895 = _5890 + (0.5 * _5884);\n    vec3 _5901 = world + (gn * _5890);\n    float _5903 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5964;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5918 = (float(k) + _5903) * 0.083333335816860198974609375;\n        vec3 _5926 = _5901 + (l * (_5918 * len));\n        vec4 _5932 = vec4(_5926, 1.0);\n        float _5937 = dot(fa_mesh_fs_params[28], _5932);\n        if (_5937 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5955 = vec2(dot(fa_mesh_fs_params[26], _5932), dot(fa_mesh_fs_params[27], _5932)) / vec2(_5937);\n        float _5959 = _5955.x * 0.5;\n        float _5960 = _5959 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5964 = (_5955.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5964 = 0.5 - (_5955.y * 0.5);\n        }\n        bool _5980 = _5960 < 0.0;\n        bool _5987;\n        if (!_5980)\n        {\n            _5987 = _5960 >= 1.0;\n        }\n        else\n        {\n            _5987 = _5980;\n        }\n        bool _5994;\n        if (!_5987)\n        {\n            _5994 = _5964 < 0.0;\n        }\n        else\n        {\n            _5994 = _5987;\n        }\n        bool _6001;\n        if (!_5994)\n        {\n            _6001 = _5964 >= 1.0;\n        }\n        else\n        {\n            _6001 = _5994;\n        }\n        if (_6001)\n        {\n            break;\n        }\n        vec4 _6025 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5960, _5964) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6025.w < 0.5)\n        {\n            continue;\n        }\n        float _6043 = (dot(fa_mesh_fs_params[29].xyz, _5926) + fa_mesh_fs_params[29].w) - _6025.x;\n        if ((_6043 > _5890) && (_6043 < _5895))\n        {\n            occ = max(occ, (1.0 - (_5918 * _5918)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5960, 0.5 - _5959), min(_5964, 1.0 - _5964))));\n        }\n    }\n    return 1.0 - (occ * _5875);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _6266 = n < 0;\n    bool _6273;\n    if (!_6266)\n    {\n        _6273 = n >= fa_light_count();\n    }\n    else\n    {\n        _6273 = _6266;\n    }\n    if (_6273)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _6280 = fa_cl_light(param);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    vec3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        vec3 _6295 = normalize(fa_light_texel(param_1).xyz);\n        l = _6295;\n        vec3 param_2 = i.world_normal;\n        vec3 param_3 = _6295;\n        float _6301 = fa_shadow_factor(param_2, param_3);\n        sh = _6301 * dot(fa_rt_tint, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n    }\n    else\n    {\n        if (_6280 < fa_cl_ndir)\n        {\n            int param_4 = _6280;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _6280;\n            int param_7 = fa_light_base(param_6);\n            vec3 _6330 = fa_light_texel(param_7).xyz;\n            vec3 _6335 = _6330 - i.world_pos;\n            float _6337 = length(_6335);\n            dist = _6337;\n            vec3 _6342 = _6335 / vec3(max(_6337, 9.9999997473787516355514526367188e-05));\n            l = _6342;\n            int param_8 = _6280;\n            vec3 param_9 = _6330;\n            vec3 param_10 = i.world_pos;\n            vec3 param_11 = i.world_normal;\n            vec3 param_12 = _6342;\n            float _6355 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _6355 * dot(fa_rt_tint, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n        }\n    }\n    if (fa_mesh_fs_params[24].x > 0.5)\n    {\n        int param_13 = _6280;\n        vec3 param_14 = i.world_pos;\n        vec3 param_15 = i.world_normal;\n        vec3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5549 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5549;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5665 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5670 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5665 > 0.0005000000237487256526947021484375)\n    {\n        if (_5670)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5665;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5665;\n        }\n    }\n    bool _5721 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5721)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5752 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5752)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5670 || _5721) || _5752)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    vec3 _6452 = normalize(s.normal);\n    vec3 param = fa_material[8].xyz;\n    vec3 _6466 = toonShade;\n    vec3 _6473 = (fa_param_color(param) * _6466) * mix(vec3(1.0), s.albedo, vec3(fa_material[9].x));\n    float _6478 = clamp(fa_material[11].x, 0.0, 0.999000012874603271484375);\n    vec3 lit = vec3(0.0);\n    vec3 direct = vec3(0.0);\n    int _6482 = fa_light_count();\n    vec3 _6534;\n    for (int k = 0; k < _6482; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6497 = fa_light_unshadowed(param_1, param_2);\n        float _6513 = clamp((((dot(_6452, _6497.direction) + fa_material[10].x) + 1.0) - _6478) / (2.0 - (2.0 * _6478)), 0.0, 1.0);\n        float band = _6513;\n        if (_6513 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6522 = fa_light_shadow(param_3, param_4);\n            band *= _6522;\n        }\n        direct += (_6497.color * band);\n        if (_6497.type == 0)\n        {\n            _6534 = mix(_6473, s.albedo, vec3(band));\n        }\n        else\n        {\n            _6534 = s.albedo * band;\n        }\n        lit += (_6534 * _6497.color);\n    }\n    vec3 param_5 = _6452;\n    vec3 param_6 = vec3(0.0, 1.0, 0.0);\n    vec3 param_7 = vec3(0.0, -1.0, 0.0);\n    vec3 _6574 = mix(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5, vec3(fa_material[0].x)) * s.occlusion;\n    vec3 param_8 = fa_material[1].xyz;\n    vec3 param_9 = fa_material[4].xyz;\n    return (lit + (_6574 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0 - dot(_6452, i.view_dir)) + fa_material[5].x, 0.0, 1.0), max(fa_material[7].x, 0.001000000047497451305389404296875)))) * (toonRim * mix(vec3(1.0), direct + _6574, vec3(fa_material[6].x))));\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4685 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4688;\n            if (_4685 == 0)\n            {\n                _4688 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4696;\n                if (_4685 == 1)\n                {\n                    _4696 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4704;\n                    if (_4685 == 2)\n                    {\n                        _4704 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4712;\n                        if (_4685 == 3)\n                        {\n                            _4712 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4721 = bvec3(_4685 == 4);\n                            _4712 = vec3(_4721.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4721.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4721.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4704 = _4712;\n                    }\n                    _4696 = _4704;\n                }\n                _4688 = _4696;\n            }\n            paint = mix(_4688, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4743 = int(fa_shadows[25].x + 0.5);\n    float _4753 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4756 = _4743 > 0;\n    bool _4765;\n    if (_4756)\n    {\n        int param = _4743 - 1;\n        _4765 = _4753 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4765 = _4756;\n    }\n    if (_4765)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4769 = _4743 > 1;\n        bool _4776;\n        if (_4769)\n        {\n            _4776 = _4753 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4776 = _4769;\n        }\n        if (_4776)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4780 = _4743 > 2;\n        bool _4787;\n        if (_4780)\n        {\n            _4787 = _4753 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4787 = _4780;\n        }\n        if (_4787)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4791 = _4743 > 3;\n        bool _4798;\n        if (_4791)\n        {\n            _4798 = _4753 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4798 = _4791;\n        }\n        if (_4798)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9921 = int(fa_pv_info.x + 0.5);\n    vec3 _9925;\n    if (_9921 == 0)\n    {\n        _9925 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _9932;\n        if (_9921 == 1)\n        {\n            _9932 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _9942 = bvec3(_9921 == 2);\n            _9932 = vec3(_9942.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _9942.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _9942.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _9925 = _9932;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9925 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7089 = ivec2(frag) & ivec2(3);\n    int _7092 = _7089.x;\n    int _7095 = _7089.y;\n    int _7096 = _7095 & 1;\n    int _7109 = _7095 >> 1;\n    return (float((4 * ((2 * ((_7092 & 1) ^ _7096)) + _7096)) + ((2 * ((_7092 >> 1) ^ _7109)) + _7109)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7131 = fa_mesh_fs_params[55].z > 0.5;\n    if (_7131)\n    {\n        vec3 param = c;\n        vec3 _7136 = fa_linear_to_srgb(param);\n        c = _7136;\n    }\n    float _7141 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _7146;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _7156;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _7156 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _7156 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7156, 0.0);\n        _7146 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7146 = 0.5;\n    }\n    c = floor((c * _7141) + vec3(_7146)) / vec3(_7141);\n    if (_7131)\n    {\n        vec3 param_2 = c;\n        vec3 _7186 = fa_srgb_to_linear(param_2);\n        c = _7186;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11207 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11207 = -_11207;\n    }\n    vec2 param = fa_uv;\n    vec2 _10661 = fa_retro_uv(param);\n    vec4 _11210 = fa_vertex_color;\n    bool _10669 = fa_vertex_color.w < (-0.5);\n    if (_10669)\n    {\n        _11210 = vec4(1.0);\n    }\n    bool _10676 = fa_mesh_fs_params[71].x > 0.0;\n    bool _10684;\n    if (_10676)\n    {\n        _10684 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _10684 = _10676;\n    }\n    vec4 _10685;\n    if (_10684)\n    {\n        _10685 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _10685 = fa_mesh_fs_params[0];\n    }\n    vec3 _10697 = normalize(_10685.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11207, fa_world_tangent, _10661, _11210, _10697, gl_FrontFacing);\n    Surface _10705 = fa_standard_surface(param_2);\n    vec3 _11238 = _10705.albedo;\n    float _11239 = _10705.alpha;\n    vec3 _11240 = _10705.normal;\n    float _11241 = _10705.metallic;\n    float _11242 = _10705.roughness;\n    float _11243 = _10705.occlusion;\n    vec3 _11244 = _10705.emission;\n    float _11245 = _10705.clearcoat;\n    float _11246 = _10705.clearcoat_roughness;\n    vec3 _11247 = _10705.sheen_color;\n    float _11248 = _10705.sheen_roughness;\n    float _11249 = _10705.anisotropy;\n    float _11250 = _10705.anisotropy_rotation;\n    float _11251 = _10705.specular;\n    float _11252 = _10705.ior;\n    vec3 _11253 = _10705.specular_color;\n    float _11254 = _10705.transmission;\n    float _11255 = _10705.thickness;\n    vec3 _11256 = _10705.attenuation_color;\n    float _11257 = _10705.attenuation_distance;\n    float _11258 = _10705.hair;\n    float _11259 = _10705.hair_shift;\n    float _11260 = _10705.hair_secondary_shift;\n    vec3 _11261 = _10705.hair_secondary_color;\n    float _11262 = _10705.hair_wrap;\n    vec2 _11263 = _10705.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11207, fa_world_tangent, _10661, _11210, _10697, gl_FrontFacing);\n    Surface param_4 = _10705;\n    surface(param_3, param_4);\n    _11238 = param_4.albedo;\n    _11239 = param_4.alpha;\n    _11240 = param_4.normal;\n    _11241 = param_4.metallic;\n    _11242 = param_4.roughness;\n    _11243 = param_4.occlusion;\n    _11244 = param_4.emission;\n    _11245 = param_4.clearcoat;\n    _11246 = param_4.clearcoat_roughness;\n    _11247 = param_4.sheen_color;\n    _11248 = param_4.sheen_roughness;\n    _11249 = param_4.anisotropy;\n    _11250 = param_4.anisotropy_rotation;\n    _11251 = param_4.specular;\n    _11252 = param_4.ior;\n    _11253 = param_4.specular_color;\n    _11254 = param_4.transmission;\n    _11255 = param_4.thickness;\n    _11256 = param_4.attenuation_color;\n    _11257 = param_4.attenuation_distance;\n    _11258 = param_4.hair;\n    _11259 = param_4.hair_shift;\n    _11260 = param_4.hair_secondary_shift;\n    _11261 = param_4.hair_secondary_color;\n    _11262 = param_4.hair_wrap;\n    _11263 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_11238, _11239, _11240, _11241, _11242, _11243, _11244, _11245, _11246, _11247, _11248, _11249, _11250, _11251, _11252, _11253, _11254, _11255, _11256, _11257, _11258, _11259, _11260, _11261, _11262, _11263);\n        fa_ground_blend(param_5, param_6);\n        _11238 = param_6.albedo;\n        _11239 = param_6.alpha;\n        _11240 = param_6.normal;\n        _11241 = param_6.metallic;\n        _11242 = param_6.roughness;\n        _11243 = param_6.occlusion;\n        _11244 = param_6.emission;\n        _11245 = param_6.clearcoat;\n        _11246 = param_6.clearcoat_roughness;\n        _11247 = param_6.sheen_color;\n        _11248 = param_6.sheen_roughness;\n        _11249 = param_6.anisotropy;\n        _11250 = param_6.anisotropy_rotation;\n        _11251 = param_6.specular;\n        _11252 = param_6.ior;\n        _11253 = param_6.specular_color;\n        _11254 = param_6.transmission;\n        _11255 = param_6.thickness;\n        _11256 = param_6.attenuation_color;\n        _11257 = param_6.attenuation_distance;\n        _11258 = param_6.hair;\n        _11259 = param_6.hair_shift;\n        _11260 = param_6.hair_secondary_shift;\n        _11261 = param_6.hair_secondary_color;\n        _11262 = param_6.hair_wrap;\n        _11263 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _11207;\n    vec3 param_9 = _11238;\n    vec3 param_10 = _11240;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11238 = param_9;\n    _11240 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_11238, _11239, _11240, _11241, _11242, _11243, _11244, _11245, _11246, _11247, _11248, _11249, _11250, _11251, _11252, _11253, _11254, _11255, _11256, _11257, _11258, _11259, _11260, _11261, _11262, _11263);\n        vec3 param_12 = _11207;\n        fa_apply_weather(param_11, param_12);\n        _11238 = param_11.albedo;\n        _11239 = param_11.alpha;\n        _11240 = param_11.normal;\n        _11241 = param_11.metallic;\n        _11242 = param_11.roughness;\n        _11243 = param_11.occlusion;\n        _11244 = param_11.emission;\n        _11245 = param_11.clearcoat;\n        _11246 = param_11.clearcoat_roughness;\n        _11247 = param_11.sheen_color;\n        _11248 = param_11.sheen_roughness;\n        _11249 = param_11.anisotropy;\n        _11250 = param_11.anisotropy_rotation;\n        _11251 = param_11.specular;\n        _11252 = param_11.ior;\n        _11253 = param_11.specular_color;\n        _11254 = param_11.transmission;\n        _11255 = param_11.thickness;\n        _11256 = param_11.attenuation_color;\n        _11257 = param_11.attenuation_distance;\n        _11258 = param_11.hair;\n        _11259 = param_11.hair_shift;\n        _11260 = param_11.hair_secondary_shift;\n        _11261 = param_11.hair_secondary_color;\n        _11262 = param_11.hair_wrap;\n        _11263 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (_10669)\n    {\n        vec3 _10761;\n        if (fa_mesh_fs_params[55].z > 0.5)\n        {\n            vec3 param_13 = fa_vertex_color.xyz;\n            vec3 _10767 = fa_srgb_to_linear(param_13);\n            _10761 = _10767;\n        }\n        else\n        {\n            _10761 = fa_vertex_color.xyz;\n        }\n        result = _10761;\n    }\n    else\n    {\n        if (fa_mesh_fs_params[3].w > 0.5)\n        {\n            result = _11238;\n        }\n        else\n        {\n            vec3 _10786 = _11240;\n            vec3 _10787 = normalize(_10786);\n            bool _10793 = fa_mesh_fs_params[54].y > 0.5;\n            bool _10799;\n            if (_10793)\n            {\n                _10799 = fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _10799 = _10793;\n            }\n            if (_10799)\n            {\n                vec3 param_14 = _10787;\n                vec3 param_15 = _10697;\n                fa_pv_apply(param_14, param_15);\n            }\n            _11240 = _10787;\n            SurfaceInput param_16 = SurfaceInput(fa_world_pos, _11207, fa_world_tangent, _10661, _11210, _10697, gl_FrontFacing);\n            Surface param_17 = Surface(_11238, _11239, _10787, _11241, _11242, _11243, _11244, _11245, _11246, _11247, _11248, _11249, _11250, _11251, _11252, _11253, _11254, _11255, _11256, _11257, _11258, _11259, _11260, _11261, _11262, _11263);\n            vec3 _10814 = lighting(param_16, param_17);\n            result = _10814;\n        }\n    }\n    if (!_10669)\n    {\n        result += _11244;\n    }\n    vec3 param_18 = result;\n    vec3 param_19 = fa_world_pos;\n    vec3 _10829 = fa_shadow_debug(param_18, param_19);\n    result = _10829;\n    vec3 param_20 = _10829;\n    result = fa_pv_debug(param_20);\n    bool _10835 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10842;\n    if (!_10835)\n    {\n        _10842 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10842 = _10835;\n    }\n    if (_10842)\n    {\n        bool _10858;\n        if (_10676)\n        {\n            _10858 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10858 = _10676;\n        }\n        vec4 _10859;\n        if (_10858)\n        {\n            _10859 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _10859 = fa_mesh_fs_params[0];\n        }\n        vec3 _10869 = fa_world_pos - _10859.xyz;\n        float _10875 = dot(_10869, fa_mesh_fs_params[9].xyz);\n        bool _10879 = fa_mesh_fs_params[9].w > 0.5;\n        float _10880;\n        if (_10879)\n        {\n            _10880 = _10875;\n        }\n        else\n        {\n            _10880 = length(_10869);\n        }\n        float _10892 = _10880 - fa_mesh_fs_params[8].x;\n        if (_10892 > 0.0)\n        {\n            float _10901 = fa_mesh_fs_params[7].w * _10892;\n            float tau = _10901 * _10901;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10917;\n                if (_10879)\n                {\n                    _10917 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10875);\n                }\n                else\n                {\n                    bool _10937;\n                    if (_10676)\n                    {\n                        _10937 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _10937 = _10676;\n                    }\n                    vec4 _10938;\n                    if (_10937)\n                    {\n                        _10938 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _10938 = fa_mesh_fs_params[0];\n                    }\n                    _10917 = _10938.y;\n                }\n                float _10957 = mix(_10917, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10880, 0.0, 1.0));\n                float _10961 = fa_world_pos.y - _10957;\n                float _10966 = _10957 - fa_mesh_fs_params[8].z;\n                float _10971 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10974 = _10966 <= 0.0;\n                bool _10975 = !_10974;\n                bool _10981;\n                if (_10975)\n                {\n                    _10981 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10981 = _10974;\n                }\n                float _10982;\n                if (_10981)\n                {\n                    _10982 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10982 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10966, 80.0));\n                }\n                bool _11009;\n                if (_10975)\n                {\n                    _11009 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11009 = _10974;\n                }\n                float _11010;\n                if (_11009)\n                {\n                    _11010 = fa_mesh_fs_params[8].y * _10966;\n                }\n                else\n                {\n                    _11010 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10966, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11035 = _10971 <= 0.0;\n                bool _11042;\n                if (!_11035)\n                {\n                    _11042 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11042 = _11035;\n                }\n                float _11043;\n                if (_11042)\n                {\n                    _11043 = fa_mesh_fs_params[8].y * _10971;\n                }\n                else\n                {\n                    _11043 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10971, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11070;\n                if (abs(_10961) < 0.001000000047497451305389404296875)\n                {\n                    _11070 = _10982;\n                }\n                else\n                {\n                    _11070 = (_11043 - _11010) / _10961;\n                }\n                tau += (_10892 * max(_11070, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_10880 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11118 = fa_tr_blend;\n    float _11122 = max(_11118, min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11122;\n    if (_11122 > 0.0)\n    {\n        float _11128 = 1.0 - fa_tr_blend;\n        result /= vec3(_11128);\n        _11239 *= _11128;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_21 = result;\n        vec3 _11145 = fa_retro_depth(param_21);\n        result = _11145;\n    }\n    fa_frag_color = vec4(result, _11239);\n}\n\n",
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
            "inst_name": "_67",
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
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_277",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_606",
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
            "inst_name": "_2401",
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
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6459",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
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
      }
    },
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _423 = fa_morph_header();\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    vec4 _432 = fa_pal_texel(param);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (gl_VertexID >= _442)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _499;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        vec4 _494 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _499 = _494.xy;\n        }\n        else\n        {\n            _499 = _494.zw;\n        }\n        int _517 = ((int(_499.x) * _442) + gl_VertexID) * _459;\n        int param_2 = _517;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _499.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _517 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _499.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _517 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _499.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _576 = tangent;\n    vec3 _578 = _576.xyz + dt;\n    tangent.x = _578.x;\n    tangent.y = _578.y;\n    tangent.z = _578.z;\n    bool _592;\n    if (shading)\n    {\n        _592 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _592 = shading;\n    }\n    if (_592)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_451 & 2) != 0)\n        {\n            vec4 _608 = tangent;\n            vec4 _610 = tangent;\n            vec4 _615 = tangent;\n            vec3 _617 = _615.xyz * inversesqrt(max(dot(_608.xyz, _610.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _617.x;\n            tangent.y = _617.y;\n            tangent.z = _617.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _232 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _232) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_232 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _315 = max(fa_material_vs[3].x, 0.0);\n    float _319 = length(v.world_normal);\n    if ((_315 <= 0.0) || (_319 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_319)) * _315);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _649 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _837 = _649.world_pos;\n    fa_world_pos = _837;\n    fa_world_normal = _649.world_normal;\n    fa_world_tangent = _649.world_tangent;\n    fa_vertex_color = _649.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_837, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _649;\n        vec4 param_7 = clip;\n        vec3 param_8 = _837;\n        vec4 _691 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _691;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _702 = fa_retro_snap(param_9);\n    clip = _702;\n    vec2 param_10 = _649.uv;\n    vec4 param_11 = _702;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_103",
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
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_311",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_414",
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
            "inst_name": "_606",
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
            "inst_name": "_2401",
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
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6459",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _366 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _366) & 65535u);\n    return float((weights[i >> 1] >> _366) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _413 = int(fa_skin[1].x);\n    if (_413 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _430 = uintBitsToFloat(weights[i]);\n            int _443 = base + ((int(joints[i]) + ((_430 < 0.0) ? 256 : 0)) * 3);\n            float _446 = abs(_430);\n            int param = _443;\n            r0 += (fa_pal_texel(param) * _446);\n            int param_1 = _443 + 1;\n            r1 += (fa_pal_texel(param_1) * _446);\n            int param_2 = _443 + 2;\n            r2 += (fa_pal_texel(param_2) * _446);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _413)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _497 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_497 == 0.0)\n            {\n                break;\n            }\n            int _508 = base + (param_6 * 3);\n            total += _497;\n            int param_7 = _508;\n            r0 += (fa_pal_texel(param_7) * _497);\n            int param_8 = _508 + 1;\n            r1 += (fa_pal_texel(param_8) * _497);\n            int param_9 = _508 + 2;\n            r2 += (fa_pal_texel(param_9) * _497);\n        }\n        if ((_413 < 8) && (total > 0.0))\n        {\n            vec4 _546 = vec4(total);\n            r0 /= _546;\n            r1 /= _546;\n            r2 /= _546;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _217 = cross(model[1].xyz, model[2].xyz);\n    float _221 = (dot(model[0].xyz, _217) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_217 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _221, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _221), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _300 = max(fa_material_vs[3].x, 0.0);\n    float _304 = length(v.world_normal);\n    if ((_300 <= 0.0) || (_304 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_304)) * _300);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _96 = fa_mesh_vs_params[11].x > 0.0;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        vec2 _117 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        vec2 _133 = (floor(((_118.xy / vec2(_121)) * _117) + vec2(0.5)) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _145;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _620 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _803 = _620.world_pos;\n    fa_world_pos = _803;\n    fa_world_normal = _620.world_normal;\n    fa_world_tangent = _620.world_tangent;\n    fa_vertex_color = _620.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_803, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _620;\n        vec4 param_7 = clip;\n        vec3 param_8 = _803;\n        vec4 _662 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _662;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _673 = fa_retro_snap(param_9);\n    clip = _673;\n    vec2 param_10 = _620.uv;\n    vec4 param_11 = _673;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _755 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _755;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_296",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_400",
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
            "inst_name": "_606",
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
            "inst_name": "_2401",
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
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6459",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 14,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _662;\n    if (h <= (-3))\n    {\n        _662 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _662 = h;\n    }\n    return _662;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _682 = fa_morph_header();\n    if (_682 < 0)\n    {\n        return;\n    }\n    int param = _682;\n    vec4 _691 = fa_pal_texel(param);\n    int _697 = min(int(_691.x), 64);\n    int _701 = int(_691.y);\n    int _706 = max(int(_691.z), 1);\n    int _710 = int(_691.w);\n    int _713 = _710 & 1;\n    int _714 = 1 + _713;\n    int _718 = _714 + ((_710 >> 1) & 1);\n    if (gl_VertexID >= _701)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _758;\n    for (int i = 0; i < _697; i++)\n    {\n        int param_1 = (_682 + 1) + (i >> 1);\n        vec4 _753 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _758 = _753.xy;\n        }\n        else\n        {\n            _758 = _753.zw;\n        }\n        int _776 = ((int(_758.x) * _701) + gl_VertexID) * _718;\n        int param_2 = _776;\n        int param_3 = _706;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _758.y);\n        if (shading)\n        {\n            if (_713 != 0)\n            {\n                int param_4 = _776 + 1;\n                int param_5 = _706;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _758.y);\n            }\n            if ((_710 & 2) != 0)\n            {\n                int param_6 = _776 + _714;\n                int param_7 = _706;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _758.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _835 = tangent;\n    vec3 _837 = _835.xyz + dt;\n    tangent.x = _837.x;\n    tangent.y = _837.y;\n    tangent.z = _837.z;\n    bool _851;\n    if (shading)\n    {\n        _851 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _851 = shading;\n    }\n    if (_851)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_710 & 2) != 0)\n        {\n            vec4 _867 = tangent;\n            vec4 _869 = tangent;\n            vec4 _874 = tangent;\n            vec3 _876 = _874.xyz * inversesqrt(max(dot(_867.xyz, _869.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _876.x;\n            tangent.y = _876.y;\n            tangent.z = _876.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _396 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _396) & 65535u);\n    return float((weights[i >> 1] >> _396) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _443 = int(fa_skin[1].x);\n    if (_443 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _460 = uintBitsToFloat(weights[i]);\n            int _473 = base + ((int(joints[i]) + ((_460 < 0.0) ? 256 : 0)) * 3);\n            float _476 = abs(_460);\n            int param = _473;\n            r0 += (fa_pal_texel(param) * _476);\n            int param_1 = _473 + 1;\n            r1 += (fa_pal_texel(param_1) * _476);\n            int param_2 = _473 + 2;\n            r2 += (fa_pal_texel(param_2) * _476);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _443)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _527 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_527 == 0.0)\n            {\n                break;\n            }\n            int _538 = base + (param_6 * 3);\n            total += _527;\n            int param_7 = _538;\n            r0 += (fa_pal_texel(param_7) * _527);\n            int param_8 = _538 + 1;\n            r1 += (fa_pal_texel(param_8) * _527);\n            int param_9 = _538 + 2;\n            r2 += (fa_pal_texel(param_9) * _527);\n        }\n        if ((_443 < 8) && (total > 0.0))\n        {\n            vec4 _576 = vec4(total);\n            r0 /= _576;\n            r1 /= _576;\n            r2 /= _576;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _330 = max(fa_material_vs[3].x, 0.0);\n    float _334 = length(v.world_normal);\n    if ((_330 <= 0.0) || (_334 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_334)) * _330);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _126 = fa_mesh_vs_params[11].x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        vec2 _147 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        vec2 _163 = (floor(((_148.xy / vec2(_151)) * _147) + vec2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _175;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _908 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1109 = _908.world_pos;\n    fa_world_pos = _1109;\n    fa_world_normal = _908.world_normal;\n    fa_world_tangent = _908.world_tangent;\n    fa_vertex_color = _908.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1109, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _908;\n        vec4 param_7 = clip;\n        vec3 param_8 = _1109;\n        vec4 _950 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _950;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _961 = fa_retro_snap(param_9);\n    clip = _961;\n    vec2 param_10 = _908.uv;\n    vec4 param_11 = _961;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _986 = int(fa_inst_m0.w);\n    fa_anim_header = _986;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _986;\n    mat4 _1066 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1066;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_119",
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
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_326",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_430",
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
            "inst_name": "_606",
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
            "inst_name": "_2401",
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
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6459",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _166 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_166 >> 16) & 255), float((_166 >> 8) & 255), float(_166 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _302 = max(fa_material_vs[3].x, 0.0);\n    float _306 = length(v.world_normal);\n    if ((_302 <= 0.0) || (_306 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_306)) * _302);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        vec2 _114 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        vec2 _130 = (floor(((_115.xy / vec2(_118)) * _114) + vec2(0.5)) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _142;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _401;\n    if (has_prev)\n    {\n        _401 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _401 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _416 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _690 = _416.world_pos;\n    mat4 _419 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _426 = vec4(_690, 1.0);\n    fa_world_pos = _690;\n    fa_world_normal = _416.world_normal;\n    fa_world_tangent = _416.world_tangent;\n    fa_vertex_color = _416.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _426;\n    vec3 seen = _690;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _416;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _461 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _461;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _466 = fa_retro_snap(param_9);\n    clip = _466;\n    vec2 param_10 = _416.uv;\n    vec4 param_11 = _466;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_419 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_419[0].x, _419[1].x, _419[2].x);\n    fa_pre_r1 = vec3(_419[0].y, _419[1].y, _419[2].y);\n    fa_pre_r2 = vec3(_419[0].z, _419[1].z, _419[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_401)\n    {\n        vec4 _530 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _426).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_690 + (fa_prev_model() * _530).xyz) - (model * _530).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _742;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _742 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _742 = uv;\n    }\n    return _742;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _285;\n    if (info.x < 0.0)\n    {\n        _285 = (-1.0) - info.x;\n    }\n    else\n    {\n        _285 = info.x;\n    }\n    int _296 = int(_285);\n    int param = _296 + (level >> 1);\n    vec4 _303 = fa_vt_texel(param);\n    vec2 _308;\n    if ((level & 1) == 0)\n    {\n        _308 = _303.xy;\n    }\n    else\n    {\n        _308 = _303.zw;\n    }\n    vec2 _328 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(level)), ivec2(1)));\n    vec2 _331 = fract(uv);\n    vec2 _346 = min(floor((_331 * _328) * vec2(0.0078125)), ceil(_328 * vec2(0.0078125)) - vec2(1.0));\n    int _362 = (int(_308.x) + (int(_346.y) * int(_308.y))) + int(_346.x);\n    int param_1 = (_296 + 8) + (_362 >> 2);\n    vec4 _371 = fa_vt_texel(param_1);\n    int _374 = _362 & 3;\n    float _378;\n    if (_374 == 0)\n    {\n        _378 = _371.x;\n    }\n    else\n    {\n        float _386;\n        if (_374 == 1)\n        {\n            _386 = _371.y;\n        }\n        else\n        {\n            float _394;\n            if (_374 == 2)\n            {\n                _394 = _371.z;\n            }\n            else\n            {\n                _394 = _371.w;\n            }\n            _386 = _394;\n        }\n        _378 = _386;\n    }\n    float _408 = max(_378 - 1.0, 0.0);\n    float _413 = floor(_408 * 0.000244140625);\n    float _418 = _408 - (_413 * 4096.0);\n    float _423 = floor(_418 * 0.015625);\n    int _433 = int(_413);\n    vec2 _444 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(_433)), ivec2(1)));\n    return vec4((((vec2(_418 - (_423 * 64.0), _423) * 136.0) + vec2(4.0)) + clamp((_331 * _444) - (min(vec2(ivec2(_346 + vec2(0.5)) >> ivec2(max((_433 - level), 0))), ceil(_444 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _444 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _504 = dx * info.yz;\n    vec2 _509 = dy * info.yz;\n    float _513 = dot(_504, _504);\n    float _517 = dot(_509, _509);\n    float _539 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _549 = clamp((0.5 * log2(max(max(min(_513, _517), max(_513, _517) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _539);\n    float _552 = floor(_549);\n    weight = _549 - _552;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_552);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_552 + 1.0, _539));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _579 = dx * tap.zw;\n    vec2 _584 = dy * tap.zw;\n    float _592 = max(length(_579), length(_584)) * side;\n    float _596;\n    if (_592 > 4.0)\n    {\n        _596 = 4.0 / _592;\n    }\n    else\n    {\n        _596 = 1.0;\n    }\n    return vec4(_579 * _596, _584 * _596);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _638 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _644 = min(_638, vec2(128.0) - _638);\n    vec3 _659 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _669 = bvec3(min(_644.x, _644.y) < 2.0);\n    return vec4(vec3(_669.x ? vec3(0.0).x : _659.x, _669.y ? vec3(0.0).y : _659.y, _669.z ? vec3(0.0).z : _659.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _726 = fa_linear_to_srgb(param);\n        c = _726;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _734 = fa_srgb_to_linear(param_1);\n            c = _734;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _114;\n    if (i.front_facing)\n    {\n        _114 = i.world_normal;\n    }\n    else\n    {\n        _114 = -i.world_normal;\n    }\n    vec3 _138 = normalize(i.world_tangent.xyz - (_114 * dot(_114, i.world_tangent.xyz)));\n    vec3 _166 = normalize(((_138 * m.x) + ((cross(_114, _138) * i.world_tangent.w) * m.y)) + (_114 * m.z));\n    vec3 _169;\n    if (i.front_facing)\n    {\n        _169 = _166;\n    }\n    else\n    {\n        _169 = -_166;\n    }\n    return _169;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _769 = dFdx(i.uv);\n    vec2 _773 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _769;\n        vec2 param_3 = _773;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _769;\n        vec2 param_9 = _773;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _814 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _769;\n        vec2 param_13 = _773;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _825 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _814.xy, _814.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _825.xy, _825.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _884 = fa_tex_fix(param_21, param_22);\n    vec4 _2044 = base_t;\n    _2044.x = _884.x;\n    _2044.y = _884.y;\n    _2044.z = _884.z;\n    base_t = _2044;\n    vec4 _899 = (_2044 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1974 = i.world_normal;\n    vec2 _1997 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _921 = dFdx(i.uv);\n        vec2 _925 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _921;\n            vec2 param_26 = _925;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _921;\n            vec2 param_32 = _925;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _964 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _921;\n            vec2 param_36 = _925;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _975 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _964.xy, _964.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _975.xy, _975.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _1034 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_1034 * 2.0) - vec3(1.0);\n        bool _1041 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1048;\n        if (_1041)\n        {\n            _1048 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1048 = _1041;\n        }\n        if (_1048)\n        {\n            _1997 = m.xy;\n        }\n        else\n        {\n            vec3 _1057 = m;\n            vec2 _1059 = _1057.xy * fa_mesh_fs_params[6].x;\n            vec3 _2053 = _1057;\n            _2053.x = _1059.x;\n            _2053.y = _1059.y;\n            m = _2053;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _2053;\n            _1974 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1073 = dFdx(i.uv);\n    vec2 _1077 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1073;\n        vec2 param_51 = _1077;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1073;\n        vec2 param_57 = _1077;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1116 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1073;\n        vec2 param_61 = _1077;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1127 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1116.xy, _1116.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1127.xy, _1127.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1185 = fa_tex_fix(param_69, param_70);\n    vec4 _2057 = mrt;\n    _2057.x = _1185.x;\n    _2057.y = _1185.y;\n    _2057.z = _1185.z;\n    mrt = _2057;\n    vec2 _1210 = dFdx(i.uv);\n    vec2 _1214 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1210;\n        vec2 param_74 = _1214;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1210;\n        vec2 param_80 = _1214;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1253 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1210;\n        vec2 param_84 = _1214;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1264 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1253.xy, _1253.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1264.xy, _1264.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1324 = fa_tex_fix(param_92, param_93);\n    vec2 _1336 = dFdx(i.uv);\n    vec2 _1340 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1336;\n        vec2 param_97 = _1340;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1336;\n        vec2 param_103 = _1340;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1379 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1336;\n        vec2 param_107 = _1340;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1390 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1379.xy, _1379.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1390.xy, _1390.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1460 = fa_tex_fix(param_115, param_116);\n    float _1979 = fa_mesh_fs_params[20].x;\n    float _1980 = fa_mesh_fs_params[20].y;\n    float _1983 = fa_mesh_fs_params[20].z;\n    float _1982 = fa_mesh_fs_params[21].w;\n    float _1985 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1979 *= _1324.y;\n            _1980 *= _1324.z;\n            _1982 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1983 *= mrt.x;\n            _1985 *= mrt.w;\n        }\n    }\n    return Surface(_899.xyz, _899.w, _1974, clamp(fa_mesh_fs_params[5].x * _1185.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1185.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1324.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1460), _1979, _1980, fa_mesh_fs_params[21].xyz, _1982, _1983, fa_mesh_fs_params[20].w, _1985, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1997);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _182 = normalize(s.normal);\n    vec3 _197 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_197, _182), -dot(cross(i.view_dir, _197), _182)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1845 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1845 = -_1845;\n    }\n    vec2 param = fa_uv;\n    vec2 _1628 = fa_retro_uv(param);\n    bool _1636 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1644;\n    if (_1636)\n    {\n        _1644 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1644 = _1636;\n    }\n    vec4 _1645;\n    if (_1644)\n    {\n        _1645 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1645 = fa_mesh_fs_params[0];\n    }\n    vec3 _1658 = normalize(_1645.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1845, fa_world_tangent, _1628, fa_vertex_color, _1658, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1845, fa_world_tangent, _1628, fa_vertex_color, _1658, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1673 = normalize(param_3.normal);\n    vec3 _1688 = normalize(vec3(dot(fa_pre_r0, _1673), dot(fa_pre_r1, _1673), dot(fa_pre_r2, _1673)));\n    float _1700 = _1688.z;\n    vec2 e = _1688.xy / vec2((abs(_1688.x) + abs(_1688.y)) + abs(_1700));\n    if (_1700 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1742 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1749;\n    if (_1742)\n    {\n        _1749 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1749 = _1742;\n    }\n    if (_1749)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_85",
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
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_298",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_397",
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
            "inst_name": "_235",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _426;\n    if (h <= (-3))\n    {\n        _426 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _426 = h;\n    }\n    return _426;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _449 = fa_morph_header();\n    if (_449 < 0)\n    {\n        return;\n    }\n    int param = _449;\n    vec4 _458 = fa_pal_texel(param);\n    int _464 = min(int(_458.x), 64);\n    int _468 = int(_458.y);\n    int _473 = max(int(_458.z), 1);\n    int _477 = int(_458.w);\n    int _480 = _477 & 1;\n    int _481 = 1 + _480;\n    int _485 = _481 + ((_477 >> 1) & 1);\n    if (gl_VertexID >= _468)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _525;\n    for (int i = 0; i < _464; i++)\n    {\n        int param_1 = (_449 + 1) + (i >> 1);\n        vec4 _520 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _525 = _520.xy;\n        }\n        else\n        {\n            _525 = _520.zw;\n        }\n        int _543 = ((int(_525.x) * _468) + gl_VertexID) * _485;\n        int param_2 = _543;\n        int param_3 = _473;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _525.y);\n        if (shading)\n        {\n            if (_480 != 0)\n            {\n                int param_4 = _543 + 1;\n                int param_5 = _473;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _525.y);\n            }\n            if ((_477 & 2) != 0)\n            {\n                int param_6 = _543 + _481;\n                int param_7 = _473;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _525.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _602 = tangent;\n    vec3 _604 = _602.xyz + dt;\n    tangent.x = _604.x;\n    tangent.y = _604.y;\n    tangent.z = _604.z;\n    bool _618;\n    if (shading)\n    {\n        _618 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _618 = shading;\n    }\n    if (_618)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_477 & 2) != 0)\n        {\n            vec4 _634 = tangent;\n            vec4 _636 = tangent;\n            vec4 _641 = tangent;\n            vec3 _643 = _641.xyz * inversesqrt(max(dot(_634.xyz, _636.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _643.x;\n            tangent.y = _643.y;\n            tangent.z = _643.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _260 = cross(model[1].xyz, model[2].xyz);\n    float _264 = (dot(model[0].xyz, _260) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_260 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _264, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _264), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _341 = max(fa_material_vs[3].x, 0.0);\n    float _345 = length(v.world_normal);\n    if ((_341 <= 0.0) || (_345 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_345)) * _341);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _133 = fa_mesh_vs_params[11].x > 0.0;\n    bool _140;\n    if (_133)\n    {\n        _140 = p.w > 0.0;\n    }\n    else\n    {\n        _140 = _133;\n    }\n    if (_140)\n    {\n        vec2 _154 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        vec2 _170 = (floor(((_155.xy / vec2(_158)) * _154) + vec2(0.5)) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _182;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _670 = fa_pal_texel(param);\n    int _675 = min(int(_670.x), 64);\n    int _679 = int(_670.y);\n    int _684 = max(int(_670.z), 1);\n    int _688 = int(_670.w);\n    int _696 = (1 + (_688 & 1)) + ((_688 >> 1) & 1);\n    if (gl_VertexID >= _679)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _727;\n    for (int i = 0; i < _675; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _722 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _727 = _722.xy;\n        }\n        else\n        {\n            _727 = _722.zw;\n        }\n        int param_2 = ((int(_727.x) * _679) + gl_VertexID) * _696;\n        int param_3 = _684;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _727.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _763 = int(fa_skin[0].z);\n    int hp = _763;\n    int _766;\n    if (_763 == (-2))\n    {\n        _766 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _766 = fa_morph_at(param);\n    }\n    hp = _766;\n    if (_766 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _882;\n    if (has_prev)\n    {\n        _882 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _882 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _897 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1189 = _897.world_pos;\n    mat4 _900 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _907 = vec4(_1189, 1.0);\n    fa_world_pos = _1189;\n    fa_world_normal = _897.world_normal;\n    fa_world_tangent = _897.world_tangent;\n    fa_vertex_color = _897.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _907;\n    vec3 seen = _1189;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _897;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _942 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _942;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _947 = fa_retro_snap(param_9);\n    clip = _947;\n    vec2 param_10 = _897.uv;\n    vec4 param_11 = _947;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_900 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_900[0].x, _900[1].x, _900[2].x);\n    fa_pre_r1 = vec3(_900[0].y, _900[1].y, _900[2].y);\n    fa_pre_r2 = vec3(_900[0].z, _900[1].z, _900[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_882)\n    {\n        vec4 _1010 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _907).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1189 + (fa_prev_model() * _1010).xyz) - (model * _1010).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_126",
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
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_337",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_440",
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
            "inst_name": "_878",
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
            "inst_name": "_235",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _441 = int(fa_skin[1].x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = uintBitsToFloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            vec4 _574 = vec4(total);\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _329 = max(fa_material_vs[3].x, 0.0);\n    float _333 = length(v.world_normal);\n    if ((_329 <= 0.0) || (_333 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_333)) * _329);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _121 = fa_mesh_vs_params[11].x > 0.0;\n    bool _128;\n    if (_121)\n    {\n        _128 = p.w > 0.0;\n    }\n    else\n    {\n        _128 = _121;\n    }\n    if (_128)\n    {\n        vec2 _142 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        vec2 _158 = (floor(((_143.xy / vec2(_146)) * _142) + vec2(0.5)) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _170;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _659 = int(fa_skin[1].x);\n    if (_659 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _676 = uintBitsToFloat(weights[i]);\n            int _688 = base + ((int(joints[i]) + ((_676 < 0.0) ? 256 : 0)) * 3);\n            float _691 = abs(_676);\n            int param = _688;\n            r0 += (fa_prev_pal_texel(param) * _691);\n            int param_1 = _688 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _691);\n            int param_2 = _688 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _691);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _659)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _742 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_742 == 0.0)\n            {\n                break;\n            }\n            int _753 = base + (param_6 * 3);\n            total += _742;\n            int param_7 = _753;\n            r0 += (fa_prev_pal_texel(param_7) * _742);\n            int param_8 = _753 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _742);\n            int param_9 = _753 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _742);\n        }\n        if ((_659 < 8) && (total > 0.0))\n        {\n            vec4 _791 = vec4(total);\n            r0 /= _791;\n            r1 /= _791;\n            r2 /= _791;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1113 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1113;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _913;\n    if (has_prev)\n    {\n        _913 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _913 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _928 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1224 = _928.world_pos;\n    mat4 _931 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _938 = vec4(_1224, 1.0);\n    fa_world_pos = _1224;\n    fa_world_normal = _928.world_normal;\n    fa_world_tangent = _928.world_tangent;\n    fa_vertex_color = _928.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _938;\n    vec3 seen = _1224;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _928;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _973 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _973;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _978 = fa_retro_snap(param_9);\n    clip = _978;\n    vec2 param_10 = _928.uv;\n    vec4 param_11 = _978;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_931 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_931[0].x, _931[1].x, _931[2].x);\n    fa_pre_r1 = vec3(_931[0].y, _931[1].y, _931[2].y);\n    fa_pre_r2 = vec3(_931[0].z, _931[1].z, _931[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_913)\n    {\n        vec4 _1042 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _938).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1224 + (fa_prev_model() * _1042).xyz) - (model * _1042).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1173 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1173;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_115",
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
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_325",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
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
            "inst_name": "_909",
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
            "inst_name": "_235",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _228 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_228 >> 16) & 255), float((_228 >> 8) & 255), float(_228 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _912;\n    if (h <= (-3))\n    {\n        _912 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _912 = h;\n    }\n    return _912;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _932 = fa_morph_header();\n    if (_932 < 0)\n    {\n        return;\n    }\n    int param = _932;\n    vec4 _941 = fa_pal_texel(param);\n    int _947 = min(int(_941.x), 64);\n    int _951 = int(_941.y);\n    int _956 = max(int(_941.z), 1);\n    int _960 = int(_941.w);\n    int _963 = _960 & 1;\n    int _964 = 1 + _963;\n    int _968 = _964 + ((_960 >> 1) & 1);\n    if (gl_VertexID >= _951)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _1008;\n    for (int i = 0; i < _947; i++)\n    {\n        int param_1 = (_932 + 1) + (i >> 1);\n        vec4 _1003 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1008 = _1003.xy;\n        }\n        else\n        {\n            _1008 = _1003.zw;\n        }\n        int _1026 = ((int(_1008.x) * _951) + gl_VertexID) * _968;\n        int param_2 = _1026;\n        int param_3 = _956;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1008.y);\n        if (shading)\n        {\n            if (_963 != 0)\n            {\n                int param_4 = _1026 + 1;\n                int param_5 = _956;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _1008.y);\n            }\n            if ((_960 & 2) != 0)\n            {\n                int param_6 = _1026 + _964;\n                int param_7 = _956;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _1008.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1085 = tangent;\n    vec3 _1087 = _1085.xyz + dt;\n    tangent.x = _1087.x;\n    tangent.y = _1087.y;\n    tangent.z = _1087.z;\n    bool _1101;\n    if (shading)\n    {\n        _1101 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1101 = shading;\n    }\n    if (_1101)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_960 & 2) != 0)\n        {\n            vec4 _1117 = tangent;\n            vec4 _1119 = tangent;\n            vec4 _1124 = tangent;\n            vec3 _1126 = _1124.xyz * inversesqrt(max(dot(_1117.xyz, _1119.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1126.x;\n            tangent.y = _1126.y;\n            tangent.z = _1126.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _430 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _430) & 65535u);\n    return float((weights[i >> 1] >> _430) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _476 = int(fa_skin[1].x);\n    if (_476 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _493 = uintBitsToFloat(weights[i]);\n            int _506 = base + ((int(joints[i]) + ((_493 < 0.0) ? 256 : 0)) * 3);\n            float _509 = abs(_493);\n            int param = _506;\n            r0 += (fa_pal_texel(param) * _509);\n            int param_1 = _506 + 1;\n            r1 += (fa_pal_texel(param_1) * _509);\n            int param_2 = _506 + 2;\n            r2 += (fa_pal_texel(param_2) * _509);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _476)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _560 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_560 == 0.0)\n            {\n                break;\n            }\n            int _571 = base + (param_6 * 3);\n            total += _560;\n            int param_7 = _571;\n            r0 += (fa_pal_texel(param_7) * _560);\n            int param_8 = _571 + 1;\n            r1 += (fa_pal_texel(param_8) * _560);\n            int param_9 = _571 + 2;\n            r2 += (fa_pal_texel(param_9) * _560);\n        }\n        if ((_476 < 8) && (total > 0.0))\n        {\n            vec4 _609 = vec4(total);\n            r0 /= _609;\n            r1 /= _609;\n            r2 /= _609;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _283 = cross(model[1].xyz, model[2].xyz);\n    float _287 = (dot(model[0].xyz, _283) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_283 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _287, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _287), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _364 = max(fa_material_vs[3].x, 0.0);\n    float _368 = length(v.world_normal);\n    if ((_364 <= 0.0) || (_368 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_368)) * _364);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _156 = fa_mesh_vs_params[11].x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        vec2 _177 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _178 = p;\n        float _181 = p.w;\n        float _192 = p.w;\n        vec2 _193 = (floor(((_178.xy / vec2(_181)) * _177) + vec2(0.5)) / _177) * _192;\n        p.x = _193.x;\n        p.y = _193.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _205;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _205 = uv * p.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _694 = int(fa_skin[1].x);\n    if (_694 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _711 = uintBitsToFloat(weights[i]);\n            int _723 = base + ((int(joints[i]) + ((_711 < 0.0) ? 256 : 0)) * 3);\n            float _726 = abs(_711);\n            int param = _723;\n            r0 += (fa_prev_pal_texel(param) * _726);\n            int param_1 = _723 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _726);\n            int param_2 = _723 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _726);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _694)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _777 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_777 == 0.0)\n            {\n                break;\n            }\n            int _788 = base + (param_6 * 3);\n            total += _777;\n            int param_7 = _788;\n            r0 += (fa_prev_pal_texel(param_7) * _777);\n            int param_8 = _788 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _777);\n            int param_9 = _788 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _777);\n        }\n        if ((_694 < 8) && (total > 0.0))\n        {\n            vec4 _826 = vec4(total);\n            r0 /= _826;\n            r1 /= _826;\n            r2 /= _826;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1153 = fa_pal_texel(param);\n    int _1158 = min(int(_1153.x), 64);\n    int _1162 = int(_1153.y);\n    int _1167 = max(int(_1153.z), 1);\n    int _1171 = int(_1153.w);\n    int _1179 = (1 + (_1171 & 1)) + ((_1171 >> 1) & 1);\n    if (gl_VertexID >= _1162)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1210;\n    for (int i = 0; i < _1158; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1205 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1210 = _1205.xy;\n        }\n        else\n        {\n            _1210 = _1205.zw;\n        }\n        int param_2 = ((int(_1210.x) * _1162) + gl_VertexID) * _1179;\n        int param_3 = _1167;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1210.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1246 = int(fa_skin[0].z);\n    int hp = _1246;\n    int _1249;\n    if (_1246 == (-2))\n    {\n        _1249 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1249 = fa_morph_at(param);\n    }\n    hp = _1249;\n    if (_1249 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1559 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1559) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1360;\n    if (has_prev)\n    {\n        _1360 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1360 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1375 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1691 = _1375.world_pos;\n    mat4 _1378 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1385 = vec4(_1691, 1.0);\n    fa_world_pos = _1691;\n    fa_world_normal = _1375.world_normal;\n    fa_world_tangent = _1375.world_tangent;\n    fa_vertex_color = _1375.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1385;\n    vec3 seen = _1691;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _1375;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _1420 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1420;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _1425 = fa_retro_snap(param_9);\n    clip = _1425;\n    vec2 param_10 = _1375.uv;\n    vec4 param_11 = _1425;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_1378 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_1378[0].x, _1378[1].x, _1378[2].x);\n    fa_pre_r1 = vec3(_1378[0].y, _1378[1].y, _1378[2].y);\n    fa_pre_r2 = vec3(_1378[0].z, _1378[1].z, _1378[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1360)\n    {\n        vec4 _1488 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1385).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1691 + (fa_prev_model() * _1488).xyz) - (model * _1488).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1568 = int(fa_inst_m0.w);\n    fa_anim_header = _1568;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1568;\n    mat4 _1644 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1644;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_150",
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
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_360",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_464",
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
            "inst_name": "_1356",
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
            "inst_name": "_235",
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
              "slot": 6,
              "stage": "fragment",
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering"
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4,
            "glsl_name": "shadeTex_shadeTex_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "matcapTex_matcapTex_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3,
            "glsl_name": "rimTex_rimTex_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    }
  },
  "outline": true
}
