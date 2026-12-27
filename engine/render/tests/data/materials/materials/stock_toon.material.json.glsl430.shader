{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "a4bf7ef5a00915593762c45dd167b095002d8f1589140a8600b8ddf72f45d5e3",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[12];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\nlayout(binding = 9) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 12) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 13) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7051;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _7051 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7051 = uv;\n    }\n    return _7051;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1657 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1664;\n    if (!_1657)\n    {\n        _1664 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1664 = _1657;\n    }\n    bool _1672;\n    if (!_1664)\n    {\n        _1672 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1672 = _1664;\n    }\n    bool _1679;\n    if (!_1672)\n    {\n        _1679 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1679 = _1672;\n    }\n    bool _1686;\n    if (!_1679)\n    {\n        _1686 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1686 = _1679;\n    }\n    if (_1686)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1696 = vec4(world_pos, 1.0);\n    float _1702 = dot(fa_mesh_fs_params[16], _1696);\n    if (!(_1702 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1724 = vec2(dot(fa_mesh_fs_params[14], _1696), dot(fa_mesh_fs_params[15], _1696)) / vec2(_1702);\n    int _1728 = int(fa_mesh_fs_params[18].x);\n    int _1732 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1732) + clamp(int(floor(((_1724.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1732 - 1)) * _1728)) + clamp(int(floor(((_1724.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1728 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1808 = fa_cluster_texel(param);\n    return ivec2(int(_1808.x), int(_1808.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6146 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6149 = fwidth(_6146);\n    bool _6152 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6159;\n    if (!_6152)\n    {\n        _6159 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6159 = _6152;\n    }\n    if (_6159)\n    {\n        fa_rt_slope = min(1.5 * _6149, 0.100000001490116119384765625 * _6146);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6174 = fa_cluster_lookup(param);\n    fa_cl_slot = _6174.x;\n    fa_cl_local = _6174.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6628;\n    if (info.x < 0.0)\n    {\n        _6628 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6628 = info.x;\n    }\n    int _6639 = int(_6628);\n    int param = _6639 + (level >> 1);\n    vec4 _6646 = fa_vt_texel(param);\n    vec2 _6651;\n    if ((level & 1) == 0)\n    {\n        _6651 = _6646.xy;\n    }\n    else\n    {\n        _6651 = _6646.zw;\n    }\n    vec2 _6669 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6672 = fract(uv);\n    vec2 _6686 = min(floor((_6672 * _6669) * vec2(0.0078125)), ceil(_6669 * vec2(0.0078125)) - vec2(1.0));\n    int _6702 = (int(_6651.x) + (int(_6686.y) * int(_6651.y))) + int(_6686.x);\n    int param_1 = (_6639 + 8) + (_6702 >> 2);\n    vec4 _6710 = fa_vt_texel(param_1);\n    int _6713 = _6702 & 3;\n    float _6717;\n    if (_6713 == 0)\n    {\n        _6717 = _6710.x;\n    }\n    else\n    {\n        float _6725;\n        if (_6713 == 1)\n        {\n            _6725 = _6710.y;\n        }\n        else\n        {\n            float _6733;\n            if (_6713 == 2)\n            {\n                _6733 = _6710.z;\n            }\n            else\n            {\n                _6733 = _6710.w;\n            }\n            _6725 = _6733;\n        }\n        _6717 = _6725;\n    }\n    float _6747 = max(_6717 - 1.0, 0.0);\n    float _6752 = floor(_6747 * 0.000244140625);\n    float _6757 = _6747 - (_6752 * 4096.0);\n    float _6761 = floor(_6757 * 0.015625);\n    vec2 _6777 = max(floor(info.yz * exp2(-_6752)), vec2(1.0));\n    return vec4((((vec2(_6757 - (_6761 * 64.0), _6761) * 136.0) + vec2(4.0)) + clamp((_6672 * _6777) - (min(floor(_6686 * exp2(float(level) - _6752)), ceil(_6777 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6777 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _6830 = dx * info.yz;\n    vec2 _6835 = dy * info.yz;\n    float _6839 = dot(_6830, _6830);\n    float _6843 = dot(_6835, _6835);\n    float _6864 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6873 = clamp((0.5 * log2(max(max(min(_6839, _6843), max(_6839, _6843) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _6864);\n    float _6876 = floor(_6873);\n    weight = _6873 - _6876;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_6876);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_6876 + 1.0, _6864));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _6903 = dx * tap.zw;\n    vec2 _6908 = dy * tap.zw;\n    float _6916 = max(length(_6903), length(_6908)) * side;\n    float _6920;\n    if (_6916 > 4.0)\n    {\n        _6920 = 4.0 / _6916;\n    }\n    else\n    {\n        _6920 = 1.0;\n    }\n    return vec4(_6903 * _6920, _6908 * _6920);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _6962 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _6968 = min(_6962, vec2(128.0) - _6962);\n    vec3 _6982 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _6990 = bvec3(min(_6968.x, _6968.y) < 2.0);\n    return vec4(vec3(_6990.x ? vec3(0.0).x : _6982.x, _6990.y ? vec3(0.0).y : _6982.y, _6990.z ? vec3(0.0).z : _6982.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7035 = fa_linear_to_srgb(param);\n        c = _7035;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7043 = fa_srgb_to_linear(param_1);\n            c = _7043;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _501;\n    if (i.front_facing)\n    {\n        _501 = i.world_normal;\n    }\n    else\n    {\n        _501 = -i.world_normal;\n    }\n    vec3 _525 = normalize(i.world_tangent.xyz - (_501 * dot(_501, i.world_tangent.xyz)));\n    vec3 _552 = normalize(((_525 * m.x) + ((cross(_501, _525) * i.world_tangent.w) * m.y)) + (_501 * m.z));\n    vec3 _555;\n    if (i.front_facing)\n    {\n        _555 = _552;\n    }\n    else\n    {\n        _555 = -_552;\n    }\n    return _555;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _7179 = dFdx(i.uv);\n    vec2 _7183 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _7179;\n        vec2 param_3 = _7183;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _7179;\n        vec2 param_9 = _7183;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7223 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _7179;\n        vec2 param_13 = _7183;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7234 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7223.xy, _7223.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7234.xy, _7234.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7293 = fa_tex_fix(param_21, param_22);\n    vec4 _11047 = base_t;\n    _11047.x = _7293.x;\n    _11047.y = _7293.y;\n    _11047.z = _7293.z;\n    base_t = _11047;\n    vec4 _7307 = (_11047 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10770 = i.world_normal;\n    vec2 _10793 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7327 = dFdx(i.uv);\n        vec2 _7331 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7327;\n            vec2 param_26 = _7331;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7327;\n            vec2 param_32 = _7331;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7370 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7327;\n            vec2 param_36 = _7331;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7381 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7370.xy, _7370.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7381.xy, _7381.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7440 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7440 * 2.0) - vec3(1.0);\n        bool _7447 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7454;\n        if (_7447)\n        {\n            _7454 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7454 = _7447;\n        }\n        if (_7454)\n        {\n            _10793 = m.xy;\n        }\n        else\n        {\n            vec3 _7463 = m;\n            vec2 _7465 = _7463.xy * fa_mesh_fs_params[6].x;\n            vec3 _11056 = _7463;\n            _11056.x = _7465.x;\n            _11056.y = _7465.y;\n            m = _11056;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _11056;\n            _10770 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7479 = dFdx(i.uv);\n    vec2 _7483 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7479;\n        vec2 param_51 = _7483;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7479;\n        vec2 param_57 = _7483;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7522 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7479;\n        vec2 param_61 = _7483;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7533 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7522.xy, _7522.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7533.xy, _7533.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7591 = fa_tex_fix(param_69, param_70);\n    vec4 _11060 = mrt;\n    _11060.x = _7591.x;\n    _11060.y = _7591.y;\n    _11060.z = _7591.z;\n    mrt = _11060;\n    vec2 _7615 = dFdx(i.uv);\n    vec2 _7619 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7615;\n        vec2 param_74 = _7619;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7615;\n        vec2 param_80 = _7619;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7658 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7615;\n        vec2 param_84 = _7619;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7669 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7658.xy, _7658.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7669.xy, _7669.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7728 = fa_tex_fix(param_92, param_93);\n    vec2 _7740 = dFdx(i.uv);\n    vec2 _7744 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7740;\n        vec2 param_97 = _7744;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7740;\n        vec2 param_103 = _7744;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _7783 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7740;\n        vec2 param_107 = _7744;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _7794 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7783.xy, _7783.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7794.xy, _7794.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _7858 = fa_tex_fix(param_115, param_116);\n    float _10775 = fa_mesh_fs_params[20].x;\n    float _10776 = fa_mesh_fs_params[20].y;\n    float _10779 = fa_mesh_fs_params[20].z;\n    float _10778 = fa_mesh_fs_params[21].w;\n    float _10781 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10775 *= _7728.y;\n            _10776 *= _7728.z;\n            _10778 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10779 *= mrt.x;\n            _10781 *= mrt.w;\n        }\n    }\n    return Surface(_7307.xyz, _7307.w, _10770, clamp(fa_mesh_fs_params[5].x * _7591.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7591.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7728.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7858), _10775, _10776, fa_mesh_fs_params[21].xyz, _10778, _10779, fa_mesh_fs_params[20].w, _10781, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _10793);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _6373 = normalize(s.normal);\n    vec3 _6386 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_6386, _6373), -dot(cross(i.view_dir, _6386), _6373)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1881 = rect.zw - rect.xy;\n    vec2 _1885 = _1881 * atlas;\n    vec2 _1889 = ddx * _1885;\n    vec2 _1893 = ddy * _1885;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1881), clamp(0.5 * log2(max(max(dot(_1889, _1889), dot(_1893, _1893)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1926 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1933;\n    if (!_1926)\n    {\n        _1933 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1933 = _1926;\n    }\n    if (_1933)\n    {\n        return;\n    }\n    vec3 _1939 = dFdx(world_pos);\n    vec3 _1942 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1946 = fa_cluster_texel(param);\n    int _1950 = int(_1946.w);\n    if (_1950 < 1)\n    {\n        return;\n    }\n    int _1960 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1960;\n    vec4 _1964 = fa_light_texel(param_1);\n    vec2 _1967 = _1964.yz;\n    int _1971 = int(_1964.w);\n    int param_2 = _1960 + 1;\n    vec4 _1976 = fa_light_texel(param_2);\n    float _1977 = _1976.x;\n    int _1983 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1987 = int(_1946.z);\n    vec3 _2252;\n    for (int k = 0; k < _1950; k++)\n    {\n        int _2000 = _1987 + k;\n        int param_3 = _1971 + (_2000 >> 2);\n        int _2017 = (_1960 + 2) + (int(fa_light_texel(param_3)[_2000 & 3]) * 7);\n        int param_4 = _2017 + 6;\n        vec4 _2022 = fa_light_texel(param_4);\n        if (((int(_2022.w + 0.5) >> _1983) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2017;\n        vec4 _2037 = fa_light_texel(param_5);\n        int param_6 = _2017 + 1;\n        vec4 _2042 = fa_light_texel(param_6);\n        int param_7 = _2017 + 2;\n        vec4 _2047 = fa_light_texel(param_7);\n        vec3 _2050 = _2037.xyz;\n        float _2055 = dot(_2050, world_pos) + _2037.w;\n        vec3 _2057 = _2042.xyz;\n        float _2062 = dot(_2057, world_pos) + _2042.w;\n        vec3 _2064 = _2047.xyz;\n        float _2069 = dot(_2064, world_pos) + _2047.w;\n        bool _2074 = abs(_2055) > 0.5;\n        bool _2082;\n        if (!_2074)\n        {\n            _2082 = abs(_2062) > 0.5;\n        }\n        else\n        {\n            _2082 = _2074;\n        }\n        bool _2090;\n        if (!_2082)\n        {\n            _2090 = abs(_2069) > 0.5;\n        }\n        else\n        {\n            _2090 = _2082;\n        }\n        if (_2090)\n        {\n            continue;\n        }\n        float _2105 = clamp(dot(geo_normal, normalize(_2064)) * _2022.z, 0.0, 1.0);\n        if (_2105 <= 0.0)\n        {\n            continue;\n        }\n        float _2125 = (clamp((0.5 - abs(_2069)) * 10.0, 0.0, 1.0) * _2105) * _2022.x;\n        vec2 _2133 = vec2(_2055 + 0.5, 0.5 - _2062);\n        vec2 _2143 = vec2(dot(_2050, _1939), dot(_2057, _1939));\n        vec2 _2153 = vec2(dot(_2050, _1942), dot(_2057, _1942));\n        int param_8 = _2017 + 5;\n        vec4 _2158 = fa_light_texel(param_8);\n        int param_9 = _2017 + 3;\n        vec4 _2163 = fa_light_texel(param_9);\n        int param_10 = _2017 + 4;\n        vec4 _2168 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2158.xyz;\n        bool _2178 = _2163.z > _2163.x;\n        if (_2178)\n        {\n            vec4 param_11 = _2163;\n            vec2 param_12 = _2133;\n            vec2 param_13 = _1967;\n            vec2 param_14 = _2143;\n            vec2 param_15 = _2153;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1977 > 0.5) && (_1977 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2204 = fa_dc_to_linear(param_16);\n                vec4 _10871 = tx;\n                _10871.x = _2204.x;\n                _10871.y = _2204.y;\n                _10871.z = _2204.z;\n                tx = _10871;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2125 * tex_a) * _2158.w, 0.0, 1.0)));\n        if (_2168.z > _2168.x)\n        {\n            vec4 param_17 = _2168;\n            vec2 param_18 = _2133;\n            vec2 param_19 = _1967;\n            vec2 param_20 = _2143;\n            vec2 param_21 = _2153;\n            vec4 _2248 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1977 > 1.5)\n            {\n                vec3 param_22 = _2248.xyz;\n                vec3 _2258 = fa_dc_to_srgb(param_22);\n                _2252 = _2258;\n            }\n            else\n            {\n                _2252 = _2248.xyz;\n            }\n            vec3 _2267 = (_2252 * 2.0) - vec3(1.0);\n            vec2 _2272 = _2267.xy * _2022.y;\n            vec3 _2294 = (normalize(_2050) * _2272.x) + (normalize(_2057) * _2272.y);\n            vec3 _2297 = normalize(normal);\n            normal = normalize(mix(_2297, normalize((_2297 * max(_2267.z, 0.0500000007450580596923828125)) + (_2294 - (_2297 * dot(_2297, _2294)))), vec3(clamp(_2125 * (_2178 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8192 = ix < org.x;\n    bool _8201;\n    if (!_8192)\n    {\n        _8201 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8201 = _8192;\n    }\n    bool _8209;\n    if (!_8201)\n    {\n        _8209 = iz < org.y;\n    }\n    else\n    {\n        _8209 = _8201;\n    }\n    bool _8218;\n    if (!_8209)\n    {\n        _8218 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8218 = _8209;\n    }\n    if (_8218)\n    {\n        return 0.0;\n    }\n    int _8228 = ((ix & 31) * 32) + (iz & 31);\n    int _8233 = base + (_8228 >> 2);\n    vec4 _8244 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8233 & 1023, _8233 >> 10), 0);\n    int _8247 = _8228 & 3;\n    float _8251;\n    if (_8247 == 0)\n    {\n        _8251 = _8244.x;\n    }\n    else\n    {\n        float _8259;\n        if (_8247 == 1)\n        {\n            _8259 = _8244.y;\n        }\n        else\n        {\n            float _8267;\n            if (_8247 == 2)\n            {\n                _8267 = _8244.z;\n            }\n            else\n            {\n                _8267 = _8244.w;\n            }\n            _8259 = _8267;\n        }\n        _8251 = _8259;\n    }\n    return float(y < (_8251 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8297 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8302 = _8297.xz - vec2(0.5);\n    vec2 _8305 = floor(_8302);\n    vec2 _8309 = _8302 - _8305;\n    int _8313 = int(_8305.x);\n    int _8317 = int(_8305.y);\n    int _8321 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8329 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8313;\n    int param_1 = _8317;\n    float _8337 = _8297.y;\n    float param_2 = _8337;\n    int param_3 = _8321;\n    ivec2 param_4 = _8329;\n    int _8345 = _8313 + 1;\n    int param_5 = _8345;\n    int param_6 = _8317;\n    float param_7 = _8337;\n    int param_8 = _8321;\n    ivec2 param_9 = _8329;\n    int _8359 = _8317 + 1;\n    int param_10 = _8313;\n    int param_11 = _8359;\n    float param_12 = _8337;\n    int param_13 = _8321;\n    ivec2 param_14 = _8329;\n    int param_15 = _8345;\n    int param_16 = _8359;\n    float param_17 = _8337;\n    int param_18 = _8321;\n    ivec2 param_19 = _8329;\n    float _8389 = _8309.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8389), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8389), _8309.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7979 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _7989 = _7979 + vec3(dot(_7979, _7979.yzx + vec3(33.3300018310546875)));\n    return fract((_7989.x + _7989.y) * _7989.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8003 = floor(p);\n    vec2 _8006 = fract(p);\n    vec2 _8014 = (_8006 * _8006) * (vec2(3.0) - (_8006 * 2.0));\n    vec2 _8019 = mod(_8003, vec2(period));\n    vec2 _8026 = mod(_8003 + vec2(1.0), vec2(period));\n    vec2 param = _8019;\n    vec2 param_1 = vec2(_8026.x, _8019.y);\n    float _8038 = _8014.x;\n    vec2 param_2 = vec2(_8019.x, _8026.y);\n    vec2 param_3 = _8026;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8038), mix(fa_hash21(param_2), fa_hash21(param_3), _8038), _8014.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8081 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8081 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8089 = xz * 3.0;\n    vec2 _8095 = mod(floor(_8089), vec2(3840.0));\n    vec2 param = _8095 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8113 = fract(_8089) - vec2(0.5);\n    vec2 param_1 = _8095 + vec2(3.0);\n    vec2 param_2 = _8095 + vec2(29.0);\n    vec2 _8131 = _8113 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8095 + vec2(17.0);\n    float _8143 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8146 = length(_8131);\n    float _8151 = _8146 - (_8143 * 0.3499999940395355224609375);\n    return (_8131 / vec2(max(_8146, 9.9999997473787516355514526367188e-05))) * ((sin(_8151 * 70.0) * (((1.0 - _8143) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8151)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8113.x), abs(_8113.y))))) * _8081);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8405 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8405;\n    float _8409 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8409;\n    float _8413 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8413;\n    if (((_8405 <= 0.0) && (_8409 <= 0.0)) && (_8413 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8431 = 1.0 - fa_shelter(param);\n    float _8433 = wet;\n    float _8434 = _8433 * _8431;\n    wet = _8434;\n    float _8436 = snow;\n    float _8437 = _8436 * _8431;\n    snow = _8437;\n    float _8439 = pud;\n    float _8440 = _8439 * _8431;\n    pud = _8440;\n    if (((_8434 <= 0.0) && (_8437 <= 0.0)) && (_8440 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8455 = s.normal;\n    float _8459 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8455).y);\n    float _8462 = s.metallic;\n    float _8464 = 1.0 - clamp(_8462, 0.0, 1.0);\n    float _8468 = 1.0 - _8459;\n    float _8469 = wet * _8468;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8469) * _8464));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8469);\n    float _8492 = (0.300000011920928955078125 * _8469) * _8464;\n    if (_8492 > s.clearcoat)\n    {\n        s.clearcoat = _8492;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8505;\n    if (pud > 0.0)\n    {\n        _8505 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8505 = 0.0;\n    }\n    if (_8505 > 0.0)\n    {\n        vec2 _8523 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8523 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8523 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8557 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8505) * _8468;\n        if (_8557 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8557));\n            float _8572 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8572 > 0.0)\n            {\n                vec2 param_5 = _8523;\n                float param_6 = _8572;\n                float param_7 = fa_footprint;\n                vec2 _8584 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8584.x, 0.0, _8584.y) * _8557);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8557));\n            s.metallic *= (1.0 - _8557);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8557);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8557);\n            s.clearcoat = max(s.clearcoat, _8557);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8459 * 0.949999988079071044921875));\n    s.metallic *= _8468;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8459);\n    s.clearcoat *= _8468;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8673 = float(3 << rootLevel);\n    float span = _8673;\n    vec3 _8679 = floor(rel / vec3(_8673));\n    bool _8682 = any(lessThan(_8679, vec3(0.0)));\n    bool _8690;\n    if (!_8682)\n    {\n        _8690 = any(greaterThanEqual(_8679, dims));\n    }\n    else\n    {\n        _8690 = _8682;\n    }\n    if (_8690)\n    {\n        return 0;\n    }\n    int _8710 = int((_8679.x + (dims.x * (_8679.y + (dims.y * _8679.z)))) + 0.5);\n    int param = base + (_8710 / 4);\n    int code = int(fa_light_texel(param)[_8710 & 3]);\n    vec3 org = _8679 * span;\n    int _8728 = rootLevel + 2;\n    for (int k = 0; (k < _8728) && (code > 0); k++)\n    {\n        float _8741 = span;\n        float _8742 = _8741 * 0.5;\n        span = _8742;\n        vec3 _8744 = org;\n        vec3 _8749 = step(_8744 + vec3(_8742), rel);\n        org = _8744 + (_8749 * _8742);\n        int _8767 = int(((_8749.x + (2.0 * _8749.y)) + (4.0 * _8749.z)) + 0.5);\n        int param_1 = (base + code) + (_8767 / 4);\n        code = int(fa_light_texel(param_1)[_8767 & 3]);\n    }\n    int _8784;\n    if (code < 0)\n    {\n        _8784 = -code;\n    }\n    else\n    {\n        _8784 = 0;\n    }\n    return _8784;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5556 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5559 = _5556.x;\n    float _5561 = _5556.z;\n    vec2 e = vec2(_5559, _5561);\n    if (_5556.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5561)) * ((_5559 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5559)) * ((_5561 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8799 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8807 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8815 = fa_light_texel(param_2);\n    float _8819 = max(_8799.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8827 = (fa_world_pos - _8799.xyz) / vec3(_8819);\n    int _8834 = region + int(_8815.x + 0.5);\n    int param_3 = _8834;\n    vec3 param_4 = _8827;\n    vec3 param_5 = _8807.xyz;\n    int param_6 = int(_8807.w + 0.5);\n    int _8848 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8848 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8863 = _8827 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8867 = _8834 + _8848;\n    int param_7 = _8867;\n    vec4 _8869 = fa_light_texel(param_7);\n    bool _8873 = _8869.x < 0.0;\n    int _8876;\n    if (_8873)\n    {\n        _8876 = min(int(_8869.y + 0.5), 8);\n    }\n    else\n    {\n        _8876 = 1;\n    }\n    float _8890 = 0.3257350027561187744140625 * n.y;\n    float _8894 = 0.3257350027561187744140625 * n.z;\n    float _8898 = 0.3257350027561187744140625 * n.x;\n    float _8905 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8912 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8921 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8928 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8941 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8951 = 8 + int(_8815.w);\n    int _8963;\n    float _9120;\n    float _9133;\n    float _9147;\n    for (int i = 0; i < _8876; i++)\n    {\n        if (_8873)\n        {\n            int param_8 = (_8867 + 1) + (i / 4);\n            _8963 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8963 = _8848;\n        }\n        vec4 brick = _8869;\n        if (_8873)\n        {\n            int param_9 = _8834 + _8963;\n            brick = fa_light_texel(param_9);\n        }\n        int _8996 = int(brick.x + 0.5);\n        int _8999 = _8996 & 15;\n        float _9003 = float(1 << _8999);\n        bool _9006 = !_8873;\n        bool _9012;\n        if (_9006)\n        {\n            _9012 = (_8996 & 16) != 0;\n        }\n        else\n        {\n            _9012 = _9006;\n        }\n        bool _9016 = (_8996 & 32) != 0;\n        vec3 spot = _8827;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8873)\n        {\n            vec3 _9025 = spot;\n            vec3 _9034 = clamp(_9025, brick.yzw, brick.yzw + vec3(3.0 * _9003));\n            float _9041 = 1.0 - (length(_9025 - _9034) / _9003);\n            within = _9041;\n            spot = _9034;\n            if (!(_9041 > 0.0))\n            {\n                continue;\n            }\n            float _9051 = 1.0 - within;\n            pull = within / max(_9051 * _9051, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8819 * _9003;\n            info.x = float(_8999);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9078 = (spot - brick.yzw) / vec3(_9003);\n        vec3 _9081 = floor(_9078);\n        vec3 _9083 = clamp(_9081, vec3(0.0), vec3(2.0));\n        vec3 _9088 = clamp(_9078 - _9083, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _8951; k++)\n        {\n            float _9106 = float(k & 1);\n            float _9110 = float((k >> 1) & 1);\n            float _9114 = float((k >> 2) & 1);\n            if (_9106 > 0.5)\n            {\n                _9120 = _9088.x;\n            }\n            else\n            {\n                _9120 = 1.0 - _9088.x;\n            }\n            if (_9110 > 0.5)\n            {\n                _9133 = _9088.y;\n            }\n            else\n            {\n                _9133 = 1.0 - _9088.y;\n            }\n            if (_9114 > 0.5)\n            {\n                _9147 = _9088.z;\n            }\n            else\n            {\n                _9147 = 1.0 - _9088.z;\n            }\n            float w = (_9120 * _9133) * _9147;\n            vec3 _9161 = _9083 + vec3(_9106, _9110, _9114);\n            int _9174 = int(((_9161.x + (4.0 * _9161.y)) + (16.0 * _9161.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8834 + _8963) + 1) + (_9174 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9194 = int(blocks[_9174 & 3]);\n            if (_9194 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9194 < 0))\n            {\n                continue;\n            }\n            vec2 _9222 = vec2(float(_9194 % 102) * 10.0, 1024.0 + (float(_9194 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9016)\n            {\n                vec2 param_11 = _9222 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9248 = ((_8863 - (brick.yzw + (_9161 * _9003))) * _8819) - moved;\n            float _9251 = length(_9248);\n            if (_9251 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9260 = _9248 / vec3(_9251);\n                float _9267 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9260, n)) * 0.5);\n                w *= (_9267 * _9267);\n                if (!_9012)\n                {\n                    vec3 param_12 = _9260;\n                    vec2 param_13 = (_9222 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9289 = fa_gi_fetch(param_13);\n                    float _9296 = min(_9251 / _8815.y, 1.0);\n                    float _9299 = _9289.x;\n                    if (_9296 > _9299)\n                    {\n                        float _9312 = max(_9289.y - (_9299 * _9299), 0.0);\n                        float _9317 = _9296 - _9299;\n                        float _9326 = _9312 / max(_9312 + (_9317 * _9317), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9326 * _9326) * _9326);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9222 + vec2(0.5, 10.5);\n            vec4 _9347 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9222 + vec2(1.5, 10.5);\n            vec4 _9353 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9222 + vec2(2.5, 10.5);\n            vec4 _9359 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9222 + vec2(3.5, 10.5);\n            vec4 _9365 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9222 + vec2(4.5, 10.5);\n            vec4 _9371 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9222 + vec2(5.5, 10.5);\n            vec4 _9378 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9222 + vec2(6.5, 10.5);\n            here += ((((((((((_9347.xyz * 0.2820948064327239990234375) + (vec3(_9347.w, _9353.xy) * _8890)) + (vec3(_9353.zw, _9359.x) * _8894)) + (_9359.yzw * _8898)) + (_9365.xyz * _8905)) + (vec3(_9365.w, _9371.xy) * _8912)) + (vec3(_9371.zw, _9378.x) * _8921)) + (_9378.yzw * _8928)) + (fa_gi_fetch(param_20).xyz * _8941)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9471 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9471 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9471 / total));\n        weights += _9471;\n        if (_9006 || (_9471 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9081, vec3(1.0)), 2.0);\n        }\n        if (_8873 && (_9471 > strongest))\n        {\n            strongest = _9471;\n            spacing = _8819 * _9003;\n            info.x = float(_8999);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8815.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9545 = !moving;\n    bool _9552;\n    if (_9545)\n    {\n        _9552 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9552 = _9545;\n    }\n    if (_9552)\n    {\n        return;\n    }\n    vec4 _9557 = slot;\n    float _9559 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9557;\n    spacing = _9559;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9568 = left * layer.w;\n    bool _9571 = !(left > 0.001000000047497451305389404296875);\n    bool _9578;\n    if (!_9571)\n    {\n        _9578 = !(_9568 > 0.0);\n    }\n    else\n    {\n        _9578 = _9571;\n    }\n    if (_9578)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9568);\n    left -= _9568;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9596 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _9601 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9601) && (i < 8); i++)\n    {\n        int param = _9596;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _9644 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _9644;\n        if (!(_9644.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9601 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_param_color(vec3 c)\n{\n    vec3 _567 = max(c, vec3(0.0));\n    vec3 _587 = mix(pow((_567 + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), _567 * vec3(0.077399380505084991455078125), step(_567, vec3(0.040449999272823333740234375)));\n    bvec3 _603 = bvec3(fa_mesh_fs_params[55].z > 0.5);\n    return vec3(_603.x ? _587.x : c.x, _603.y ? _587.y : c.y, _603.z ? _587.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6076;\n    if (fa_lm.z > 0.5)\n    {\n        _6076 = 0.0;\n    }\n    else\n    {\n        _6076 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6092 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6076 >= 1.0) && (!_6092))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6107 = fa_light_texel(param_1);\n    bool _6122;\n    if (_6092)\n    {\n        _6122 = (int(_6107.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6122 = _6092;\n    }\n    if (_6122)\n    {\n        return 0.0;\n    }\n    bool _6127 = _6076 < 1.0;\n    bool _6133;\n    if (_6127)\n    {\n        _6133 = _6107.w > 0.5;\n    }\n    else\n    {\n        _6133 = _6127;\n    }\n    return _6133 ? _6076 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _886 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _899 = (c - (ru * hx)) - p;\n        vec3 _905 = ru * (2.0 * hx);\n        float _911 = max(dot(_905, _905), 9.9999999392252902907785028219223e-09);\n        float _915 = dot(_899, _905);\n        float t = clamp((-_915) / _911, 0.0, 1.0);\n        if (_886)\n        {\n            float _930 = dot(r, _905);\n            float _936 = _911 - (_930 * _930);\n            if (abs(_936) > (9.9999997473787516355514526367188e-06 * _911))\n            {\n                t = clamp(((dot(r, _899) * _930) - _915) / _936, 0.0, 1.0);\n            }\n        }\n        return (p + _899) + (_905 * t);\n    }\n    vec3 q = p;\n    float _968 = dot(r, axis);\n    bool _976;\n    if (_886)\n    {\n        _976 = abs(_968) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _976 = _886;\n    }\n    if (_976)\n    {\n        float _986 = dot(c - p, axis) / _968;\n        if (_986 > 0.0)\n        {\n            q = p + (r * _986);\n        }\n    }\n    vec3 _999 = q - c;\n    vec2 xy = vec2(dot(_999, ru), dot(_999, uu));\n    if (shape > 0.5)\n    {\n        float _1014 = length(xy);\n        if (_1014 > hx)\n        {\n            xy *= (hx / _1014);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _806 = dot(d, right);\n    float _810 = dot(d, up);\n    float _821;\n    if (((_806 * _806) + (_810 * _810)) > 1.0000000133514319600180897396058e-10)\n    {\n        _821 = atan(_810, _806) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _821 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_821 - floor(_821)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _609 = abs(d);\n    float _611 = _609.x;\n    float _613 = _609.y;\n    bool _614 = _611 >= _613;\n    bool _622;\n    if (_614)\n    {\n        _622 = _611 >= _609.z;\n    }\n    else\n    {\n        _622 = _614;\n    }\n    int _623;\n    if (_622)\n    {\n        _623 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _636;\n        if (_613 >= _609.z)\n        {\n            _636 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _636 = (d.z > 0.0) ? 4 : 5;\n        }\n        _623 = _636;\n    }\n    return _623;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1052 = fa_light_base(param);\n    bool _1056 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1052;\n    vec4 _1060 = fa_light_texel(param_1);\n    int param_2 = _1052 + 1;\n    vec4 _1065 = fa_light_texel(param_2);\n    float _1068 = _1065.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1078 = _1056 && (_1068 > 2.5);\n    fa_light_is_area = _1078;\n    bool _1080 = _1068 < 0.5;\n    vec3 l;\n    if (_1080)\n    {\n        l = normalize(_1060.xyz);\n        if (_1056)\n        {\n            int param_3 = _1052 + 6;\n            vec4 _1094 = fa_light_texel(param_3);\n            if (_1094.z > 0.5)\n            {\n                int param_4 = _1052 + 4;\n                vec4 _1104 = fa_light_texel(param_4);\n                int param_5 = _1052 + 5;\n                vec4 _1109 = fa_light_texel(param_5);\n                vec2 param_6 = _1094.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1104.xyz) * _1104.w, (-dot(world_pos, _1109.xyz)) * _1109.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1139 = _1060.xyz;\n        vec3 _1141 = _1139 - world_pos;\n        vec3 to_light = _1141;\n        float _1144 = length(_1141);\n        float reach = _1144;\n        bool front = true;\n        if (_1078)\n        {\n            int param_8 = _1052 + 7;\n            reach = max(_1144 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1052 + 4;\n            vec4 _1168 = fa_light_texel(param_9);\n            int param_10 = _1052 + 5;\n            vec4 _1173 = fa_light_texel(param_10);\n            int param_11 = _1052 + 6;\n            vec4 _1178 = fa_light_texel(param_11);\n            float _1179 = _1178.w;\n            int param_12 = _1052 + 2;\n            vec3 _1186 = normalize(fa_light_texel(param_12).xyz);\n            bool _1188 = _1179 > 1.5;\n            bool _1196;\n            if (!_1188)\n            {\n                _1196 = dot(_1186, to_light) < 0.0;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            front = _1196;\n            vec3 r = vec3(0.0);\n            bool _1202 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1213;\n            if (_1202)\n            {\n                _1213 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1213 = _1202;\n            }\n            vec4 _1214;\n            if (_1213)\n            {\n                _1214 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1214 = fa_mesh_fs_params[0];\n            }\n            vec3 _1227 = _1214.xyz - world_pos;\n            bool _1231 = dot(n, n) > 0.5;\n            bool _1239;\n            if (_1231)\n            {\n                _1239 = dot(_1227, _1227) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1239 = _1231;\n            }\n            if (_1239)\n            {\n                r = reflect(-normalize(_1227), normalize(n));\n            }\n            vec3 param_13 = _1139;\n            vec3 param_14 = _1186;\n            vec3 param_15 = _1168.xyz;\n            vec3 param_16 = _1173.xyz;\n            float param_17 = _1168.w;\n            float param_18 = _1173.w;\n            float param_19 = _1179;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1275 = length(to_light);\n        dist = _1275;\n        l = to_light / vec3(max(_1275, 9.9999997473787516355514526367188e-05));\n        float _1289 = reach / max(_1060.w, 0.001000000047497451305389404296875);\n        float _1295 = clamp(1.0 - (_1289 * _1289), 0.0, 1.0);\n        float _1297;\n        if (front)\n        {\n            _1297 = _1295 * _1295;\n        }\n        else\n        {\n            _1297 = 0.0;\n        }\n        atten = _1297;\n        bool _1308 = _1068 < 2.5;\n        if ((_1068 > 1.5) && _1308)\n        {\n            int param_22 = _1052 + 2;\n            vec4 _1316 = fa_light_texel(param_22);\n            float _1326 = _1316.w;\n            int param_23 = _1052 + 3;\n            vec4 _1331 = fa_light_texel(param_23);\n            float _1332 = _1331.x;\n            float cos_inner = _1332;\n            if (_1332 > 1.5)\n            {\n                cos_inner = mix(_1326, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1326, cos_inner, dot(-l, normalize(_1316.xyz)));\n        }\n        if (_1056 && (_1068 < 1.5))\n        {\n            int param_24 = _1052 + 6;\n            vec4 _1356 = fa_light_texel(param_24);\n            if (_1356.z > 0.5)\n            {\n                vec3 _1364 = -to_light;\n                int param_25 = _1052 + 4;\n                int param_26 = _1052 + 5;\n                vec3 _1378 = fa_light_texel(param_25).xyz;\n                vec3 _1382 = fa_light_texel(param_26).xyz;\n                vec3 _1391 = vec3(dot(_1364, _1378), dot(_1364, _1382), dot(_1364, cross(_1378, _1382)));\n                vec3 param_27 = _1391;\n                int _1395 = fa_cube_face(param_27);\n                int param_28 = _1395;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1422 = vec2(dot(_1391, cross(param_29, param_30)), dot(_1391, param_30)) / vec2(max(dot(_1391, param_29), 9.9999997473787516355514526367188e-05));\n                int _1426 = _1395 / 3;\n                vec2 param_31 = _1356.xy + (vec2(float(_1395 - (_1426 * 3)), float(_1426)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1422.x), 0.5 - (0.5 * _1422.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1052 + 7;\n            vec4 _1456 = fa_light_texel(param_33);\n            if (_1456.z > 0.5)\n            {\n                int param_34 = _1052 + 2;\n                int param_35 = _1052 + 4;\n                int param_36 = _1052 + 5;\n                vec2 param_37 = _1456.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1056 && _1308)\n            {\n                int param_42 = _1052 + 6;\n                vec4 _1503 = fa_light_texel(param_42);\n                int param_43 = _1052 + 7;\n                vec4 _1508 = fa_light_texel(param_43);\n                bool _1511 = _1503.z > 0.5;\n                bool _1518;\n                if (!_1511)\n                {\n                    _1518 = _1508.z > 0.5;\n                }\n                else\n                {\n                    _1518 = _1511;\n                }\n                if (_1518)\n                {\n                    int param_44 = _1052 + 2;\n                    vec4 _1525 = fa_light_texel(param_44);\n                    vec3 _1529 = normalize(_1525.xyz);\n                    int param_45 = _1052 + 4;\n                    vec4 _1534 = fa_light_texel(param_45);\n                    int param_46 = _1052 + 5;\n                    vec4 _1539 = fa_light_texel(param_46);\n                    if (_1511)\n                    {\n                        vec3 _1547 = -to_light;\n                        float _1554 = _1525.w;\n                        float _1570 = 0.5 / max(dot(_1547, _1529) * (sqrt(max(1.0 - (_1554 * _1554), 0.0)) / max(_1554, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1503.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1547, _1534.xyz) * _1570), 0.5 - (dot(_1547, _1539.xyz) * _1570));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1508.z > 0.5)\n                    {\n                        vec2 param_49 = _1508.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1529;\n                        vec3 param_52 = _1534.xyz;\n                        vec3 param_53 = _1539.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10717 = _1065.xyz * atten;\n    if (_1056)\n    {\n        _10717 *= fa_light_tint;\n    }\n    int _1639;\n    if (_1080)\n    {\n        _1639 = 0;\n    }\n    else\n    {\n        _1639 = ((_1068 > 1.5) && (_1068 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10717, atten, 1.0, dist, _1639);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _6203 = n < 0;\n    bool _6210;\n    if (!_6203)\n    {\n        _6210 = n >= fa_light_count();\n    }\n    else\n    {\n        _6210 = _6203;\n    }\n    if (_6210)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6218 = fa_cl_light(param);\n    int param_1 = _6218;\n    float _6222 = fa_baked_keep(param_1);\n    if (_6222 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6218;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _6238 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_6238.direction, _6238.color * _6222, _6238.attenuation * _6222, _6238.shadow, _6238._distance, _6238.type);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5026 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5033 = texelFetch(fa_screen_tex_fa_shadow_smp, _5026, 0);\n    bool _5036 = _5033.w > 0.5;\n    bool _5046;\n    if (_5036)\n    {\n        _5046 = abs(d - _5033.x) <= tol;\n    }\n    else\n    {\n        _5046 = _5036;\n    }\n    if (_5046)\n    {\n        best = min(best, mod(floor(_5033.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5026;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3223 = int(face.y + 0.5);\n    int _3234 = 32 >> _3223;\n    int _3237 = 32 >> ((want < _3223) ? _3223 : want);\n    int n = _3237;\n    vec2 _3249 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3261 = ivec2(clamp(floor(_3249 * float(_3237)), vec2(0.0), vec2(float(_3237 - 1))));\n    ivec2 page = _3261;\n    int _3279 = (((((_3234 * _3234) - (_3237 * _3237)) * 4) / 3) + (_3261.y * _3237)) + _3261.x;\n    int param = int(face.x + 0.5) + (_3279 >> 2);\n    vec4 _3289 = fa_light_texel(param);\n    int _3292 = _3279 & 3;\n    float _3296;\n    if (_3292 == 0)\n    {\n        _3296 = _3289.x;\n    }\n    else\n    {\n        float _3304;\n        if (_3292 == 1)\n        {\n            _3304 = _3289.y;\n        }\n        else\n        {\n            float _3312;\n            if (_3292 == 2)\n            {\n                _3312 = _3289.z;\n            }\n            else\n            {\n                _3312 = _3289.w;\n            }\n            _3304 = _3312;\n        }\n        _3296 = _3304;\n    }\n    if (_3296 < 0.5)\n    {\n        return -1;\n    }\n    int _3331 = int(_3296 + 0.5);\n    int _3335 = (_3331 >> 14) & 15;\n    int _3337 = 32 >> _3335;\n    n = _3337;\n    float _3340 = float(_3337);\n    page = ivec2(clamp(floor(_3249 * _3340), vec2(0.0), vec2(float(_3337 - 1))));\n    int _3352 = (_3331 & 16383) - 1;\n    int _3357 = int(fa_shadows[44].w + 0.5);\n    float _3368 = ((2.0 * face.z) * q.z) / (_3340 * 128.0);\n    float _3373;\n    if (biases.y > 0.0)\n    {\n        _3373 = biases.y;\n    }\n    else\n    {\n        _3373 = 1.5 * _3368;\n    }\n    vec3 _3387 = q + (dq * _3373);\n    float _3395 = _3387.z;\n    int _3415 = _3352 / _3357;\n    vec2 _3425 = vec2(float(_3352 - (_3415 * _3357)), float(_3415)) * 136.0;\n    uv = ((_3425 + vec2(4.0)) + clamp(((((_3387.xy / vec2((2.0 * face.z) * max(_3395, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3425 + vec2(0.5)) / fa_shadows[46].xy, (_3425 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3455;\n    if (biases.x > 0.0)\n    {\n        _3455 = biases.x;\n    }\n    else\n    {\n        _3455 = 1.5 * _3368;\n    }\n    z = vec4(_3395 - (_3455 * (1.0 + (0.5 * biases.z))), _3368, (_3368 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3331 >> 18);\n    return _3335;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2435 = fa_shadow_depth(param, param_1);\n    float _2439;\n    if (conv.x < 0.5)\n    {\n        _2439 = _2435;\n    }\n    else\n    {\n        _2439 = (conv.y * conv.z) / (conv.z - (_2435 * (conv.z - conv.y)));\n    }\n    return _2439;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2337;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2337 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2337 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2337, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2485 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2491 = vec2(cos(_2485), sin(_2485));\n    vec2 dir = _2491;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2500;\n        if (k < 0.0)\n        {\n            _2500 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2500 = k;\n        }\n        float _2523 = clamp((_2500 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2541 = sqrt((float(i) + 0.5) * 0.0625) * _2523;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2541));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2555 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2555 < (zr - (_2541 * plane)))\n            {\n                sum += _2555;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2583 = sum / cnt;\n        float _2593;\n        if (k < 0.0)\n        {\n            _2593 = (-k) / max(_2583, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2593 = k;\n        }\n        fa_shadow_want = ((max(zr - _2583, 0.0) * unit) * _2593) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2491;\n    }\n    float lit = 0.0;\n    int _2627 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2627; i_1++)\n    {\n        float _2646 = sqrt((float(i_1) + 0.5) / float(_2627)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2646));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2646 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2627);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3489 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3496;\n    if (!_3489)\n    {\n        _3496 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3496 = _3489;\n    }\n    if (_3496)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3509 = fa_light_texel(param);\n    float _3510 = _3509.x;\n    if (_3510 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3519 = int(_3510 + 0.5);\n    int param_1 = _3519;\n    vec4 _3523 = fa_light_texel(param_1);\n    int param_2 = _3519 + 1;\n    vec4 _3528 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3531 = _3523.y;\n    if (_3531 > 0.0)\n    {\n        float _3548 = 1.0 - smoothstep(0.75 * _3531, _3531, length(world - fa_shadows[27].xyz));\n        fade = _3548;\n        if (_3548 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3556 = _3523.x;\n    bool _3557 = _3556 > 2.5;\n    int face = 0;\n    bool _3561 = _3556 > 3.5;\n    bool _3573;\n    if (!_3561)\n    {\n        bool _3566 = !_3557;\n        bool _3572;\n        if (_3566)\n        {\n            _3572 = _3556 > 1.5;\n        }\n        else\n        {\n            _3572 = _3566;\n        }\n        _3573 = _3572;\n    }\n    else\n    {\n        _3573 = _3561;\n    }\n    if (_3573)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3587 = clamp(dot(n, l), 0.0, 1.0);\n    float _3593 = sqrt(1.0 - (_3587 * _3587));\n    int _3598 = int(_3523.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3557)\n    {\n        int param_4 = _3519 + 2;\n        vec4 _3617 = fa_light_texel(param_4);\n        int param_5 = (_3519 + 3) + face;\n        vec4 _3624 = fa_light_texel(param_5);\n        if (_3624.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3635 = world - lpos;\n        vec3 axis;\n        if (_3561)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3635;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3593;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3519 + 4;\n            vec3 _3665 = fa_light_texel(param_12).xyz;\n            int param_13 = _3519 + 5;\n            vec3 _3671 = fa_light_texel(param_13).xyz;\n            int param_14 = _3519 + 6;\n            vec3 _3677 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3635, _3665), dot(_3635, _3671), dot(_3635, _3677));\n            vec3 _3697 = vec3(dot(n, _3665), dot(n, _3671), dot(n, _3677));\n            axis = _3697;\n            dq = _3697 * _3593;\n        }\n        planes = _3617.xy;\n        bool _3707 = q.z < _3617.x;\n        bool _3716;\n        if (!_3707)\n        {\n            _3716 = q.z > planes.y;\n        }\n        else\n        {\n            _3716 = _3707;\n        }\n        bool _3729;\n        if (!_3716)\n        {\n            _3729 = abs(q.x) > (_3617.w * q.z);\n        }\n        else\n        {\n            _3729 = _3716;\n        }\n        bool _3742;\n        if (!_3729)\n        {\n            _3742 = abs(q.y) > (_3617.w * q.z);\n        }\n        else\n        {\n            _3742 = _3729;\n        }\n        if (_3742)\n        {\n            return 1.0;\n        }\n        float _3749 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3528.xy, min(sqrt(1.0 - (_3749 * _3749)) / max(abs(dot(n, _3635)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3624.xy, _3617.w, 0.0);\n        int _3822 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3617.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3528.z)), int(_3624.z + 0.5), 5);\n        own = _3822;\n        bool _3827 = (_3598 == 2) && (_3822 < 5);\n        wide = _3827;\n        tries = _3827 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3836 = (_3519 + 2) + (face * 6);\n        int param_15 = _3836;\n        int param_16 = _3836 + 1;\n        int param_17 = _3836 + 3;\n        vec4 _3850 = fa_light_texel(param_17);\n        int param_18 = _3836 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3836 + 5;\n        vec4 _3859 = fa_light_texel(param_19);\n        float _3871 = _3859.x * max(dot(_3850, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3888 = clamp(dot(n, _3850.xyz), -1.0, 1.0);\n        float _3907 = min(sqrt(1.0 - (_3888 * _3888)) / max(abs(dot(n, world - lpos)) / max(dot(_3850, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3910 = _3528.y;\n        float _3912;\n        if (_3910 > 0.0)\n        {\n            _3912 = _3910;\n        }\n        else\n        {\n            _3912 = 1.5 * _3871;\n        }\n        vec4 _3932 = vec4(world + (n * (_3912 * _3593)), 1.0);\n        float _3936 = dot(_3850, _3932);\n        if (_3936 < _3859.y)\n        {\n            return 1.0;\n        }\n        vec2 _3953 = vec2(dot(fa_light_texel(param_15), _3932), dot(fa_light_texel(param_16), _3932)) / vec2(_3936);\n        uv = _3953;\n        bool _3958 = _3953.x < rect.x;\n        bool _3967;\n        if (!_3958)\n        {\n            _3967 = uv.x > rect.z;\n        }\n        else\n        {\n            _3967 = _3958;\n        }\n        bool _3976;\n        if (!_3967)\n        {\n            _3976 = uv.y < rect.y;\n        }\n        else\n        {\n            _3976 = _3967;\n        }\n        bool _3985;\n        if (!_3976)\n        {\n            _3985 = uv.y > rect.w;\n        }\n        else\n        {\n            _3985 = _3976;\n        }\n        if (_3985)\n        {\n            return 1.0;\n        }\n        float _3991 = _3528.x;\n        float _3993;\n        if (_3991 > 0.0)\n        {\n            _3993 = _3991;\n        }\n        else\n        {\n            _3993 = 1.5 * _3871;\n        }\n        z = vec4(_3936 - (_3993 * (1.0 + (0.5 * _3907))), _3871, (_3871 * min(_3907, 3.0)) * 0.5, 0.0);\n        planes = _3859.yz;\n    }\n    float s = -1.0;\n    int _4033;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4065;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3557)\n        {\n            if (wide)\n            {\n                _4033 = min((own + 2), 5);\n            }\n            else\n            {\n                _4033 = own;\n            }\n            int param_20 = _4033;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4054 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4054;\n            if (_4054 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4065 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4065 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3598;\n        float param_37 = _3523.w;\n        float param_38 = _4065;\n        float _4108 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4108 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4108;\n        if (_3557)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4128;\n    if (s < 0.0)\n    {\n        _4128 = 1.0;\n    }\n    else\n    {\n        _4128 = mix(1.0, s, fade);\n    }\n    return _4128;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5066 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5072;\n    if (_5066)\n    {\n        _5072 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5072 = _5066;\n    }\n    bool _5078;\n    if (_5072)\n    {\n        _5078 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5078 = _5072;\n    }\n    if (_5078)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5090 = fa_light_texel(param);\n        float _5091 = _5090.z;\n        if (_5091 > 0.5)\n        {\n            traced = true;\n            float _5104 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5109 = fa_rt_slope;\n            float _5110 = ((0.00200000009499490261077880859375 * _5104) + 0.00999999977648258209228515625) + _5109;\n            vec4 _5116 = vec4(world, 1.0);\n            float _5121 = dot(fa_mesh_fs_params[28], _5116);\n            if (_5121 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5138 = vec2(dot(fa_mesh_fs_params[26], _5116), dot(fa_mesh_fs_params[27], _5116)) / vec2(_5121);\n                float _5143 = (_5138.x * 0.5) + 0.5;\n                float _5147;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5147 = (_5138.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5147 = 0.5 - (_5138.y * 0.5);\n                }\n                bool _5163 = _5143 >= 0.0;\n                bool _5169;\n                if (_5163)\n                {\n                    _5169 = _5143 < 1.0;\n                }\n                else\n                {\n                    _5169 = _5163;\n                }\n                bool _5175;\n                if (_5169)\n                {\n                    _5175 = _5147 >= 0.0;\n                }\n                else\n                {\n                    _5175 = _5169;\n                }\n                bool _5181;\n                if (_5175)\n                {\n                    _5181 = _5147 < 1.0;\n                }\n                else\n                {\n                    _5181 = _5175;\n                }\n                if (_5181)\n                {\n                    ivec2 _5188 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5199 = clamp(ivec2(vec2(_5143, _5147) * fa_mesh_fs_params[24].zw), ivec2(0), _5188 - ivec2(1));\n                    bool _5202 = _5091 < 1.5;\n                    float _5203;\n                    if (_5202)\n                    {\n                        _5203 = 1.0;\n                    }\n                    else\n                    {\n                        _5203 = (_5091 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5217 = texelFetch(fa_screen_tex_fa_shadow_smp, _5199, 0);\n                    bool _5220 = _5217.w > 0.5;\n                    bool _5230;\n                    if (_5220)\n                    {\n                        _5230 = abs(_5104 - _5217.x) <= _5110;\n                    }\n                    else\n                    {\n                        _5230 = _5220;\n                    }\n                    if (_5230)\n                    {\n                        best = mod(floor(_5217.z / _5203), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5199;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5199 + ivec2(-1);\n                        ivec2 param_2 = _5188;\n                        float param_3 = _5104;\n                        float param_4 = _5110;\n                        float param_5 = _5203;\n                        float param_6 = best;\n                        float _5255 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5255;\n                        ivec2 param_7 = _5199 + ivec2(0, -1);\n                        ivec2 param_8 = _5188;\n                        float param_9 = _5104;\n                        float param_10 = _5110;\n                        float param_11 = _5203;\n                        float param_12 = _5255;\n                        float _5270 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5270;\n                        ivec2 param_13 = _5199 + ivec2(1, -1);\n                        ivec2 param_14 = _5188;\n                        float param_15 = _5104;\n                        float param_16 = _5110;\n                        float param_17 = _5203;\n                        float param_18 = _5270;\n                        float _5285 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5285;\n                        ivec2 param_19 = _5199 + ivec2(-1, 0);\n                        ivec2 param_20 = _5188;\n                        float param_21 = _5104;\n                        float param_22 = _5110;\n                        float param_23 = _5203;\n                        float param_24 = _5285;\n                        float _5300 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5300;\n                        ivec2 param_25 = _5199 + ivec2(1, 0);\n                        ivec2 param_26 = _5188;\n                        float param_27 = _5104;\n                        float param_28 = _5110;\n                        float param_29 = _5203;\n                        float param_30 = _5300;\n                        float _5315 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5315;\n                        ivec2 param_31 = _5199 + ivec2(-1, 1);\n                        ivec2 param_32 = _5188;\n                        float param_33 = _5104;\n                        float param_34 = _5110;\n                        float param_35 = _5203;\n                        float param_36 = _5315;\n                        float _5330 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5330;\n                        ivec2 param_37 = _5199 + ivec2(0, 1);\n                        ivec2 param_38 = _5188;\n                        float param_39 = _5104;\n                        float param_40 = _5110;\n                        float param_41 = _5203;\n                        float param_42 = _5330;\n                        float _5345 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5345;\n                        ivec2 param_43 = _5199 + ivec2(1);\n                        ivec2 param_44 = _5188;\n                        float param_45 = _5104;\n                        float param_46 = _5110;\n                        float param_47 = _5203;\n                        float param_48 = _5345;\n                        float _5360 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5360;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5379 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5188.x, 0), 0);\n                        float _5383;\n                        if (_5202)\n                        {\n                            _5383 = _5379.y;\n                        }\n                        else\n                        {\n                            float _5391;\n                            if (_5091 < 2.5)\n                            {\n                                _5391 = _5379.z;\n                            }\n                            else\n                            {\n                                _5391 = _5379.w;\n                            }\n                            _5383 = _5391;\n                        }\n                        if (_5383 < 16777214.0)\n                        {\n                            float param_49 = _5383;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5410 = !traced;\n    bool _5417;\n    if (!_5410)\n    {\n        _5417 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5417 = _5410;\n    }\n    if (_5417)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5430 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5430;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2376;\n    if (i == 0)\n    {\n        _2376 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2394;\n        if (i == 1)\n        {\n            _2394 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2402;\n            if (i == 2)\n            {\n                _2402 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2402 = fa_shadows[24].w;\n            }\n            _2394 = _2402;\n        }\n        _2376 = _2394;\n    }\n    return _2376;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2692 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2697 = clamp(dot(n, l), 0.0, 1.0);\n    float _2703 = sqrt(1.0 - (_2697 * _2697));\n    float _2711 = min(_2703 / max(_2697, 0.20000000298023223876953125), 4.0);\n    float _2716;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2716 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2716 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2741 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2716 * _2703)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2741.xy;\n    z = vec4(0.0);\n    float _2749 = _2741.x;\n    bool _2752 = _2749 < rect.x;\n    bool _2761;\n    if (!_2752)\n    {\n        _2761 = _2749 > rect.z;\n    }\n    else\n    {\n        _2761 = _2752;\n    }\n    bool _2770;\n    if (!_2761)\n    {\n        _2770 = _2741.y < rect.y;\n    }\n    else\n    {\n        _2770 = _2761;\n    }\n    bool _2779;\n    if (!_2770)\n    {\n        _2779 = _2741.y > rect.w;\n    }\n    else\n    {\n        _2779 = _2770;\n    }\n    bool _2786;\n    if (!_2779)\n    {\n        _2786 = _2741.z > 1.0;\n    }\n    else\n    {\n        _2786 = _2779;\n    }\n    if (_2786)\n    {\n        return false;\n    }\n    float _2795;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2795 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2795 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2741.z - ((_2795 * (1.0 + (0.5 * _2711))) / _2692), fa_shadows[ci * 1 + 20].x, _2692, ((fa_shadows[ci * 1 + 20].x * min(_2711, 3.0)) * 0.5) / _2692);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2845 = fa_vsm_texel(param);\n    int _2848 = entry & 3;\n    float _2851;\n    if (_2848 == 0)\n    {\n        _2851 = _2845.x;\n    }\n    else\n    {\n        float _2859;\n        if (_2848 == 1)\n        {\n            _2859 = _2845.y;\n        }\n        else\n        {\n            float _2867;\n            if (_2848 == 2)\n            {\n                _2867 = _2845.z;\n            }\n            else\n            {\n                _2867 = _2845.w;\n            }\n            _2859 = _2867;\n        }\n        _2851 = _2859;\n    }\n    return _2851;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2894 = 0.125 * exp2(float(level));\n    float _2900 = exp2(float(got - level));\n    float _2923 = _2894 * _2900;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2894)) + vec2(0.5))) / vec2(_2900)) * _2923), _2923, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2942 = 0.125 * exp2(float(level));\n    vec2 _2951 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2942));\n    float _2953 = _2951.x;\n    bool _2954 = _2953 < 0.0;\n    bool _2961;\n    if (!_2954)\n    {\n        _2961 = _2951.y < 0.0;\n    }\n    else\n    {\n        _2961 = _2954;\n    }\n    bool _2968;\n    if (!_2961)\n    {\n        _2968 = _2953 >= 64.0;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    bool _2975;\n    if (!_2968)\n    {\n        _2975 = _2951.y >= 64.0;\n    }\n    else\n    {\n        _2975 = _2968;\n    }\n    if (_2975)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2991 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2951)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2991.y * 64) + _2991.x;\n    float _3003 = fa_vsm_entry(param, param_1);\n    if (_3003 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3015 = (int(_3003 + 0.5) >> 14) & 15;\n    if (_3015 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3015;\n        vec2 param_4 = _2951;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3003);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2951 * _2942), _2942, _3003);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3052 = int(found.w + 0.5);\n    int _3060 = (_3052 & 16383) - 1;\n    int _3066 = int(fa_shadows[44].w + 0.5);\n    float _3070 = found.z * 0.0078125;\n    float _3075;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3075 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3075 = found.z * 0.01171875;\n    }\n    float _3088 = _3075 * b.z;\n    int _3114 = _3060 / _3066;\n    vec2 _3125 = vec2(float(_3060 - (_3114 * _3066)), float(_3114)) * 136.0;\n    uv = ((_3125 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3088)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3125 + vec2(0.5)) / fa_shadows[46].xy, (_3125 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3159 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3164;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3164 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3164 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3088)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3164 * (1.0 + (0.5 * b.w))) / _3159), _3070, _3159, ((_3070 * min(b.w, 3.0)) * 0.5) / _3159);\n    fa_vsm_fresh = float(_3052 >> 18);\n    return (_3052 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4148 = int(fa_shadows[25].x + 0.5);\n    if (_4148 < 1)\n    {\n        return 1.0;\n    }\n    bool _4157 = fa_shadows[29].y > 0.5;\n    float _4167 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4170;\n    if (_4157)\n    {\n        _4170 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4148 - 1;\n        _4170 = fa_shadow_split_at(param);\n    }\n    if (_4167 > _4170)\n    {\n        return 1.0;\n    }\n    int _4192 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4157)\n    {\n        int _4209 = int(fa_shadows[45].w + 0.5);\n        float _4224 = log2(max(((fa_shadows[45].x * _4167) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4229 = clamp(int(floor(_4224)), 0, _4209);\n        own = _4229;\n        if (((fa_shadows[25].y > 0.0) && (_4224 > 0.0)) && (_4229 < _4209))\n        {\n            t = clamp((fract(_4224) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4254 = (_4192 == 2) && (own < _4209);\n        wide = _4254;\n        int _4256;\n        if (_4254)\n        {\n            _4256 = min((own + 2), _4209);\n        }\n        else\n        {\n            _4256 = own;\n        }\n        m = _4256;\n        end = _4209 + 1;\n        tries = _4209 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4272 = _4148 > 1;\n        bool _4279;\n        if (_4272)\n        {\n            _4279 = _4167 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4279 = _4272;\n        }\n        if (_4279)\n        {\n            m = 1;\n        }\n        bool _4283 = _4148 > 2;\n        bool _4290;\n        if (_4283)\n        {\n            _4290 = _4167 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4290 = _4283;\n        }\n        if (_4290)\n        {\n            m = 2;\n        }\n        bool _4294 = _4148 > 3;\n        bool _4301;\n        if (_4294)\n        {\n            _4301 = _4167 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4301 = _4294;\n        }\n        if (_4301)\n        {\n            m = 3;\n        }\n        int _4305 = min(_4148, 4);\n        end = _4305;\n        tries = _4305;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4157)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4341 = clamp(dot(n, l), 0.0, 1.0);\n        float _4347 = sqrt(1.0 - (_4341 * _4341));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4347, min(_4347 / max(_4341, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4440;\n    int _4511;\n    float _4539;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4157)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4394 = fa_vsm_page_at(param_1, param_2);\n            float _4396 = _4394.w;\n            bool _4397 = _4396 >= 0.0;\n            has = _4397;\n            none = (_4396 > (-1.5)) && (!_4397);\n            if (_4397)\n            {\n                vec4 param_3 = _4394;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4417 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4417;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4433 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4433;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4440 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4440 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4192;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4440;\n            float _4482 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4482;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4511 = end;\n            }\n            else\n            {\n                _4511 = m + 1;\n            }\n            m = _4511;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4157)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4539 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4539 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4558 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4539, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4167 - (fa_shadow_split_at(param_29) - _4558)) / _4558, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4157)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4157)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4607 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4167 - (fa_shadows[24].x - _4607)) / _4607, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4628;\n        if ((found + 1) < _4148)\n        {\n            _4628 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4628 = 1.0;\n        }\n        s = mix(s, _4628, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4817 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4823;\n    if (_4817)\n    {\n        _4823 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4823 = _4817;\n    }\n    if (_4823)\n    {\n        float _4837 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4845 = vec4(fa_world_pos, 1.0);\n        float _4851 = dot(fa_mesh_fs_params[28], _4845);\n        if (_4851 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4870 = vec2(dot(fa_mesh_fs_params[26], _4845), dot(fa_mesh_fs_params[27], _4845)) / vec2(_4851);\n            float _4875 = (_4870.x * 0.5) + 0.5;\n            float _4879;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4879 = (_4870.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4879 = 0.5 - (_4870.y * 0.5);\n            }\n            bool _4895 = _4875 >= 0.0;\n            bool _4901;\n            if (_4895)\n            {\n                _4901 = _4875 < 1.0;\n            }\n            else\n            {\n                _4901 = _4895;\n            }\n            bool _4907;\n            if (_4901)\n            {\n                _4907 = _4879 >= 0.0;\n            }\n            else\n            {\n                _4907 = _4901;\n            }\n            bool _4913;\n            if (_4907)\n            {\n                _4913 = _4879 < 1.0;\n            }\n            else\n            {\n                _4913 = _4907;\n            }\n            if (_4913)\n            {\n                ivec2 _4929 = clamp(ivec2(vec2(_4875, _4879) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4937 = texelFetch(fa_screen_tex_fa_shadow_smp, _4929, 0);\n                bool _4940 = _4937.w > 0.5;\n                bool _4956;\n                if (_4940)\n                {\n                    _4956 = abs(_4837 - _4937.x) <= (((0.00200000009499490261077880859375 * _4837) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4956 = _4940;\n                }\n                if (_4956)\n                {\n                    rt_hit = true;\n                    rt_vis = _4937.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4976 = texelFetch(fa_screen_tex_fa_shadow_smp, _4929 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4977 = _4976.x;\n                        if (_4977 < 16777214.0)\n                        {\n                            float param = _4977;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4990 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _4990)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5003 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5003;\n    }\n    if (rt_hit)\n    {\n        float _5008;\n        if (_4990)\n        {\n            _5008 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5008 = rt_vis;\n        }\n        return _5008;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5802 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5809;\n    if (!_5802)\n    {\n        _5809 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5809 = _5802;\n    }\n    if (_5809)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5822 = fa_light_texel(param);\n    float _5823 = _5822.y;\n    float len = _5823;\n    if (_5823 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5833 = fa_mesh_fs_params[71].x > 0.0;\n    bool _5841;\n    if (_5833)\n    {\n        _5841 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _5841 = _5833;\n    }\n    vec4 _5842;\n    if (_5841)\n    {\n        _5842 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _5842 = fa_mesh_fs_params[0];\n    }\n    float _5853 = length(world - _5842.xyz);\n    float _5862 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5853);\n    if (_5862 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5868 = len;\n    float _5871 = min(_5868, 0.89999997615814208984375 * dist);\n    len = _5871;\n    float _5877 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5853);\n    float _5882 = _5877 + (0.5 * _5871);\n    vec3 _5888 = world + (gn * _5877);\n    float _5890 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5951;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5905 = (float(k) + _5890) * 0.083333335816860198974609375;\n        vec3 _5913 = _5888 + (l * (_5905 * len));\n        vec4 _5919 = vec4(_5913, 1.0);\n        float _5924 = dot(fa_mesh_fs_params[28], _5919);\n        if (_5924 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5942 = vec2(dot(fa_mesh_fs_params[26], _5919), dot(fa_mesh_fs_params[27], _5919)) / vec2(_5924);\n        float _5946 = _5942.x * 0.5;\n        float _5947 = _5946 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5951 = (_5942.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5951 = 0.5 - (_5942.y * 0.5);\n        }\n        bool _5967 = _5947 < 0.0;\n        bool _5974;\n        if (!_5967)\n        {\n            _5974 = _5947 >= 1.0;\n        }\n        else\n        {\n            _5974 = _5967;\n        }\n        bool _5981;\n        if (!_5974)\n        {\n            _5981 = _5951 < 0.0;\n        }\n        else\n        {\n            _5981 = _5974;\n        }\n        bool _5988;\n        if (!_5981)\n        {\n            _5988 = _5951 >= 1.0;\n        }\n        else\n        {\n            _5988 = _5981;\n        }\n        if (_5988)\n        {\n            break;\n        }\n        vec4 _6012 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5947, _5951) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6012.w < 0.5)\n        {\n            continue;\n        }\n        float _6030 = (dot(fa_mesh_fs_params[29].xyz, _5913) + fa_mesh_fs_params[29].w) - _6012.x;\n        if ((_6030 > _5877) && (_6030 < _5882))\n        {\n            occ = max(occ, (1.0 - (_5905 * _5905)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5947, 0.5 - _5946), min(_5951, 1.0 - _5951))));\n        }\n    }\n    return 1.0 - (occ * _5862);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _6253 = n < 0;\n    bool _6260;\n    if (!_6253)\n    {\n        _6260 = n >= fa_light_count();\n    }\n    else\n    {\n        _6260 = _6253;\n    }\n    if (_6260)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _6267 = fa_cl_light(param);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    vec3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        vec3 _6282 = normalize(fa_light_texel(param_1).xyz);\n        l = _6282;\n        vec3 param_2 = i.world_normal;\n        vec3 param_3 = _6282;\n        float _6288 = fa_shadow_factor(param_2, param_3);\n        sh = _6288 * dot(fa_rt_tint, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n    }\n    else\n    {\n        if (_6267 < fa_cl_ndir)\n        {\n            int param_4 = _6267;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _6267;\n            int param_7 = fa_light_base(param_6);\n            vec3 _6317 = fa_light_texel(param_7).xyz;\n            vec3 _6322 = _6317 - i.world_pos;\n            float _6324 = length(_6322);\n            dist = _6324;\n            vec3 _6329 = _6322 / vec3(max(_6324, 9.9999997473787516355514526367188e-05));\n            l = _6329;\n            int param_8 = _6267;\n            vec3 param_9 = _6317;\n            vec3 param_10 = i.world_pos;\n            vec3 param_11 = i.world_normal;\n            vec3 param_12 = _6329;\n            float _6342 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _6342 * dot(fa_rt_tint, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n        }\n    }\n    if (fa_mesh_fs_params[24].x > 0.5)\n    {\n        int param_13 = _6267;\n        vec3 param_14 = i.world_pos;\n        vec3 param_15 = i.world_normal;\n        vec3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5536 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5536;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5652 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5657 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5652 > 0.0005000000237487256526947021484375)\n    {\n        if (_5657)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5652;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5652;\n        }\n    }\n    bool _5708 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5708)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5739 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5739)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5657 || _5708) || _5739)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    vec3 _6439 = normalize(s.normal);\n    vec3 param = fa_material[8].xyz;\n    vec3 _6453 = toonShade;\n    vec3 _6460 = (fa_param_color(param) * _6453) * mix(vec3(1.0), s.albedo, vec3(fa_material[9].x));\n    float _6465 = clamp(fa_material[11].x, 0.0, 0.999000012874603271484375);\n    vec3 lit = vec3(0.0);\n    vec3 direct = vec3(0.0);\n    int _6469 = fa_light_count();\n    vec3 _6521;\n    for (int k = 0; k < _6469; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6484 = fa_light_unshadowed(param_1, param_2);\n        float _6500 = clamp((((dot(_6439, _6484.direction) + fa_material[10].x) + 1.0) - _6465) / (2.0 - (2.0 * _6465)), 0.0, 1.0);\n        float band = _6500;\n        if (_6500 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6509 = fa_light_shadow(param_3, param_4);\n            band *= _6509;\n        }\n        direct += (_6484.color * band);\n        if (_6484.type == 0)\n        {\n            _6521 = mix(_6460, s.albedo, vec3(band));\n        }\n        else\n        {\n            _6521 = s.albedo * band;\n        }\n        lit += (_6521 * _6484.color);\n    }\n    vec3 param_5 = _6439;\n    vec3 param_6 = vec3(0.0, 1.0, 0.0);\n    vec3 param_7 = vec3(0.0, -1.0, 0.0);\n    vec3 _6561 = mix(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5, vec3(fa_material[0].x)) * s.occlusion;\n    vec3 param_8 = fa_material[1].xyz;\n    vec3 param_9 = fa_material[4].xyz;\n    return (lit + (_6561 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0 - dot(_6439, i.view_dir)) + fa_material[5].x, 0.0, 1.0), max(fa_material[7].x, 0.001000000047497451305389404296875)))) * (toonRim * mix(vec3(1.0), direct + _6561, vec3(fa_material[6].x))));\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4672 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4675;\n            if (_4672 == 0)\n            {\n                _4675 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4683;\n                if (_4672 == 1)\n                {\n                    _4683 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4691;\n                    if (_4672 == 2)\n                    {\n                        _4691 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4699;\n                        if (_4672 == 3)\n                        {\n                            _4699 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4708 = bvec3(_4672 == 4);\n                            _4699 = vec3(_4708.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4708.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4708.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4691 = _4699;\n                    }\n                    _4683 = _4691;\n                }\n                _4675 = _4683;\n            }\n            paint = mix(_4675, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4730 = int(fa_shadows[25].x + 0.5);\n    float _4740 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4743 = _4730 > 0;\n    bool _4752;\n    if (_4743)\n    {\n        int param = _4730 - 1;\n        _4752 = _4740 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4752 = _4743;\n    }\n    if (_4752)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4756 = _4730 > 1;\n        bool _4763;\n        if (_4756)\n        {\n            _4763 = _4740 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4763 = _4756;\n        }\n        if (_4763)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4767 = _4730 > 2;\n        bool _4774;\n        if (_4767)\n        {\n            _4774 = _4740 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4774 = _4767;\n        }\n        if (_4774)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4778 = _4730 > 3;\n        bool _4785;\n        if (_4778)\n        {\n            _4785 = _4740 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4785 = _4778;\n        }\n        if (_4785)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9893 = int(fa_pv_info.x + 0.5);\n    vec3 _9897;\n    if (_9893 == 0)\n    {\n        _9897 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _9904;\n        if (_9893 == 1)\n        {\n            _9904 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _9914 = bvec3(_9893 == 2);\n            _9904 = vec3(_9914.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _9914.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _9914.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _9897 = _9904;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9897 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7067 = ivec2(frag) & ivec2(3);\n    int _7070 = _7067.x;\n    int _7073 = _7067.y;\n    int _7074 = _7073 & 1;\n    int _7087 = _7073 >> 1;\n    return (float((4 * ((2 * ((_7070 & 1) ^ _7074)) + _7074)) + ((2 * ((_7070 >> 1) ^ _7087)) + _7087)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7109 = fa_mesh_fs_params[55].z > 0.5;\n    if (_7109)\n    {\n        vec3 param = c;\n        vec3 _7114 = fa_linear_to_srgb(param);\n        c = _7114;\n    }\n    float _7119 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _7124;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _7134;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _7134 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _7134 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7134, 0.0);\n        _7124 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7124 = 0.5;\n    }\n    c = floor((c * _7119) + vec3(_7124)) / vec3(_7119);\n    if (_7109)\n    {\n        vec3 param_2 = c;\n        vec3 _7164 = fa_srgb_to_linear(param_2);\n        c = _7164;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10500 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10500 = -_10500;\n    }\n    vec2 param = fa_uv;\n    vec2 _9970 = fa_retro_uv(param);\n    vec4 _10503 = fa_vertex_color;\n    bool _9978 = fa_vertex_color.w < (-0.5);\n    if (_9978)\n    {\n        _10503 = vec4(1.0);\n    }\n    bool _9986 = fa_mesh_fs_params[71].x > 0.0;\n    bool _9994;\n    if (_9986)\n    {\n        _9994 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _9994 = _9986;\n    }\n    vec4 _9995;\n    if (_9994)\n    {\n        _9995 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _9995 = fa_mesh_fs_params[0];\n    }\n    vec3 _10007 = normalize(_9995.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10500, fa_world_tangent, _9970, _10503, _10007, gl_FrontFacing);\n    Surface _10015 = fa_standard_surface(param_2);\n    vec3 _10531 = _10015.albedo;\n    float _10532 = _10015.alpha;\n    vec3 _10533 = _10015.normal;\n    float _10534 = _10015.metallic;\n    float _10535 = _10015.roughness;\n    float _10536 = _10015.occlusion;\n    vec3 _10537 = _10015.emission;\n    float _10538 = _10015.clearcoat;\n    float _10539 = _10015.clearcoat_roughness;\n    vec3 _10540 = _10015.sheen_color;\n    float _10541 = _10015.sheen_roughness;\n    float _10542 = _10015.anisotropy;\n    float _10543 = _10015.anisotropy_rotation;\n    float _10544 = _10015.specular;\n    float _10545 = _10015.ior;\n    vec3 _10546 = _10015.specular_color;\n    float _10547 = _10015.transmission;\n    float _10548 = _10015.thickness;\n    vec3 _10549 = _10015.attenuation_color;\n    float _10550 = _10015.attenuation_distance;\n    float _10551 = _10015.hair;\n    float _10552 = _10015.hair_shift;\n    float _10553 = _10015.hair_secondary_shift;\n    vec3 _10554 = _10015.hair_secondary_color;\n    float _10555 = _10015.hair_wrap;\n    vec2 _10556 = _10015.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10500, fa_world_tangent, _9970, _10503, _10007, gl_FrontFacing);\n    Surface param_4 = _10015;\n    surface(param_3, param_4);\n    _10531 = param_4.albedo;\n    _10532 = param_4.alpha;\n    _10533 = param_4.normal;\n    _10534 = param_4.metallic;\n    _10535 = param_4.roughness;\n    _10536 = param_4.occlusion;\n    _10537 = param_4.emission;\n    _10538 = param_4.clearcoat;\n    _10539 = param_4.clearcoat_roughness;\n    _10540 = param_4.sheen_color;\n    _10541 = param_4.sheen_roughness;\n    _10542 = param_4.anisotropy;\n    _10543 = param_4.anisotropy_rotation;\n    _10544 = param_4.specular;\n    _10545 = param_4.ior;\n    _10546 = param_4.specular_color;\n    _10547 = param_4.transmission;\n    _10548 = param_4.thickness;\n    _10549 = param_4.attenuation_color;\n    _10550 = param_4.attenuation_distance;\n    _10551 = param_4.hair;\n    _10552 = param_4.hair_shift;\n    _10553 = param_4.hair_secondary_shift;\n    _10554 = param_4.hair_secondary_color;\n    _10555 = param_4.hair_wrap;\n    _10556 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10500;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10531 = param_7;\n    _10533 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10531, _10532, _10533, _10534, _10535, _10536, _10537, _10538, _10539, _10540, _10541, _10542, _10543, _10544, _10545, _10546, _10547, _10548, _10549, _10550, _10551, _10552, _10553, _10554, _10555, _10556);\n        vec3 param_10 = _10500;\n        fa_apply_weather(param_9, param_10);\n        _10531 = param_9.albedo;\n        _10532 = param_9.alpha;\n        _10533 = param_9.normal;\n        _10534 = param_9.metallic;\n        _10535 = param_9.roughness;\n        _10536 = param_9.occlusion;\n        _10537 = param_9.emission;\n        _10538 = param_9.clearcoat;\n        _10539 = param_9.clearcoat_roughness;\n        _10540 = param_9.sheen_color;\n        _10541 = param_9.sheen_roughness;\n        _10542 = param_9.anisotropy;\n        _10543 = param_9.anisotropy_rotation;\n        _10544 = param_9.specular;\n        _10545 = param_9.ior;\n        _10546 = param_9.specular_color;\n        _10547 = param_9.transmission;\n        _10548 = param_9.thickness;\n        _10549 = param_9.attenuation_color;\n        _10550 = param_9.attenuation_distance;\n        _10551 = param_9.hair;\n        _10552 = param_9.hair_shift;\n        _10553 = param_9.hair_secondary_shift;\n        _10554 = param_9.hair_secondary_color;\n        _10555 = param_9.hair_wrap;\n        _10556 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (_9978)\n    {\n        vec3 _10059;\n        if (fa_mesh_fs_params[55].z > 0.5)\n        {\n            vec3 param_11 = fa_vertex_color.xyz;\n            vec3 _10065 = fa_srgb_to_linear(param_11);\n            _10059 = _10065;\n        }\n        else\n        {\n            _10059 = fa_vertex_color.xyz;\n        }\n        result = _10059;\n    }\n    else\n    {\n        if (fa_mesh_fs_params[3].w > 0.5)\n        {\n            result = _10531;\n        }\n        else\n        {\n            vec3 _10084 = _10533;\n            vec3 _10085 = normalize(_10084);\n            bool _10091 = fa_mesh_fs_params[54].y > 0.5;\n            bool _10097;\n            if (_10091)\n            {\n                _10097 = fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _10097 = _10091;\n            }\n            if (_10097)\n            {\n                vec3 param_12 = _10085;\n                vec3 param_13 = _10007;\n                fa_pv_apply(param_12, param_13);\n            }\n            _10533 = _10085;\n            SurfaceInput param_14 = SurfaceInput(fa_world_pos, _10500, fa_world_tangent, _9970, _10503, _10007, gl_FrontFacing);\n            Surface param_15 = Surface(_10531, _10532, _10085, _10534, _10535, _10536, _10537, _10538, _10539, _10540, _10541, _10542, _10543, _10544, _10545, _10546, _10547, _10548, _10549, _10550, _10551, _10552, _10553, _10554, _10555, _10556);\n            vec3 _10112 = lighting(param_14, param_15);\n            result = _10112;\n        }\n    }\n    if (!_9978)\n    {\n        result += _10537;\n    }\n    vec3 param_16 = result;\n    vec3 param_17 = fa_world_pos;\n    vec3 _10127 = fa_shadow_debug(param_16, param_17);\n    result = _10127;\n    vec3 param_18 = _10127;\n    result = fa_pv_debug(param_18);\n    bool _10133 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10140;\n    if (!_10133)\n    {\n        _10140 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10140 = _10133;\n    }\n    if (_10140)\n    {\n        bool _10156;\n        if (_9986)\n        {\n            _10156 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10156 = _9986;\n        }\n        vec4 _10157;\n        if (_10156)\n        {\n            _10157 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _10157 = fa_mesh_fs_params[0];\n        }\n        vec3 _10167 = fa_world_pos - _10157.xyz;\n        float _10173 = dot(_10167, fa_mesh_fs_params[9].xyz);\n        bool _10177 = fa_mesh_fs_params[9].w > 0.5;\n        float _10178;\n        if (_10177)\n        {\n            _10178 = _10173;\n        }\n        else\n        {\n            _10178 = length(_10167);\n        }\n        float _10190 = _10178 - fa_mesh_fs_params[8].x;\n        if (_10190 > 0.0)\n        {\n            float _10199 = fa_mesh_fs_params[7].w * _10190;\n            float tau = _10199 * _10199;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10215;\n                if (_10177)\n                {\n                    _10215 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10173);\n                }\n                else\n                {\n                    bool _10235;\n                    if (_9986)\n                    {\n                        _10235 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _10235 = _9986;\n                    }\n                    vec4 _10236;\n                    if (_10235)\n                    {\n                        _10236 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _10236 = fa_mesh_fs_params[0];\n                    }\n                    _10215 = _10236.y;\n                }\n                float _10255 = mix(_10215, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10178, 0.0, 1.0));\n                float _10259 = fa_world_pos.y - _10255;\n                float _10264 = _10255 - fa_mesh_fs_params[8].z;\n                float _10269 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10272 = _10264 <= 0.0;\n                bool _10273 = !_10272;\n                bool _10279;\n                if (_10273)\n                {\n                    _10279 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10279 = _10272;\n                }\n                float _10280;\n                if (_10279)\n                {\n                    _10280 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10280 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10264, 80.0));\n                }\n                bool _10307;\n                if (_10273)\n                {\n                    _10307 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10307 = _10272;\n                }\n                float _10308;\n                if (_10307)\n                {\n                    _10308 = fa_mesh_fs_params[8].y * _10264;\n                }\n                else\n                {\n                    _10308 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10264, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10333 = _10269 <= 0.0;\n                bool _10340;\n                if (!_10333)\n                {\n                    _10340 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10340 = _10333;\n                }\n                float _10341;\n                if (_10340)\n                {\n                    _10341 = fa_mesh_fs_params[8].y * _10269;\n                }\n                else\n                {\n                    _10341 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10269, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10368;\n                if (abs(_10259) < 0.001000000047497451305389404296875)\n                {\n                    _10368 = _10280;\n                }\n                else\n                {\n                    _10368 = (_10341 - _10308) / _10259;\n                }\n                tau += (_10190 * max(_10368, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_10178 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_19 = result;\n        vec3 _10438 = fa_retro_depth(param_19);\n        result = _10438;\n    }\n    fa_frag_color = vec4(result, _10532);\n}\n\n",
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
            "inst_name": "_593",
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
            "inst_name": "_2388",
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
            "inst_name": "_6446",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(fa_skin[0].y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    vec4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexID >= _421)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _478;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        vec4 _473 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _478 = _473.xy;\n        }\n        else\n        {\n            _478 = _473.zw;\n        }\n        int _496 = ((int(_478.x) * _421) + gl_VertexID) * _438;\n        int param_2 = _496;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _478.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _496 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _478.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _496 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _478.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _555 = tangent;\n    vec3 _557 = _555.xyz + dt;\n    tangent.x = _557.x;\n    tangent.y = _557.y;\n    tangent.z = _557.z;\n    bool _571;\n    if (shading)\n    {\n        _571 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _571 = shading;\n    }\n    if (_571)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_430 & 2) != 0)\n        {\n            vec4 _587 = tangent;\n            vec4 _589 = tangent;\n            vec4 _594 = tangent;\n            vec3 _596 = _594.xyz * inversesqrt(max(dot(_587.xyz, _589.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _596.x;\n            tangent.y = _596.y;\n            tangent.z = _596.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _228 = cross(model[1].xyz, model[2].xyz);\n    float _232 = (dot(model[0].xyz, _228) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_228 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _232, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _232), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _311 = max(fa_material_vs[3].x, 0.0);\n    float _315 = length(v.world_normal);\n    if ((_311 <= 0.0) || (_315 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_315)) * _311);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _107 = fa_mesh_vs_params[11].x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        vec2 _128 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        vec2 _144 = (floor(((_129.xy / vec2(_132)) * _128) + vec2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _156;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _628 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _816 = _628.world_pos;\n    fa_world_pos = _816;\n    fa_world_normal = _628.world_normal;\n    fa_world_tangent = _628.world_tangent;\n    fa_vertex_color = _628.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_816, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _628;\n        vec4 param_7 = clip;\n        vec3 param_8 = _816;\n        vec4 _670 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _670;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _681 = fa_retro_snap(param_9);\n    clip = _681;\n    vec2 param_10 = _628.uv;\n    vec4 param_11 = _681;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_99",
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
            "inst_name": "_307",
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
            "inst_name": "_389",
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
            "inst_name": "_593",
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
            "inst_name": "_2388",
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
            "inst_name": "_6446",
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
            "inst_name": "_593",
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
            "inst_name": "_2388",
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
            "inst_name": "_6446",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _194 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_194 >> 16) & 255), float((_194 >> 8) & 255), float(_194 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _651 = int(fa_skin[0].y);\n    return (_651 == (-2)) ? fa_anim_header : _651;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _661 = fa_morph_header();\n    if (_661 < 0)\n    {\n        return;\n    }\n    int param = _661;\n    vec4 _670 = fa_pal_texel(param);\n    int _676 = min(int(_670.x), 64);\n    int _680 = int(_670.y);\n    int _685 = max(int(_670.z), 1);\n    int _689 = int(_670.w);\n    int _692 = _689 & 1;\n    int _693 = 1 + _692;\n    int _697 = _693 + ((_689 >> 1) & 1);\n    if (gl_VertexID >= _680)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _737;\n    for (int i = 0; i < _676; i++)\n    {\n        int param_1 = (_661 + 1) + (i >> 1);\n        vec4 _732 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _737 = _732.xy;\n        }\n        else\n        {\n            _737 = _732.zw;\n        }\n        int _755 = ((int(_737.x) * _680) + gl_VertexID) * _697;\n        int param_2 = _755;\n        int param_3 = _685;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _737.y);\n        if (shading)\n        {\n            if (_692 != 0)\n            {\n                int param_4 = _755 + 1;\n                int param_5 = _685;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _737.y);\n            }\n            if ((_689 & 2) != 0)\n            {\n                int param_6 = _755 + _693;\n                int param_7 = _685;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _737.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _814 = tangent;\n    vec3 _816 = _814.xyz + dt;\n    tangent.x = _816.x;\n    tangent.y = _816.y;\n    tangent.z = _816.z;\n    bool _830;\n    if (shading)\n    {\n        _830 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _830 = shading;\n    }\n    if (_830)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_689 & 2) != 0)\n        {\n            vec4 _846 = tangent;\n            vec4 _848 = tangent;\n            vec4 _853 = tangent;\n            vec3 _855 = _853.xyz * inversesqrt(max(dot(_846.xyz, _848.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _855.x;\n            tangent.y = _855.y;\n            tangent.z = _855.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _392 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _392) & 65535u);\n    return float((weights[i >> 1] >> _392) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _439 = int(fa_skin[1].x);\n    if (_439 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _456 = uintBitsToFloat(weights[i]);\n            int _469 = base + ((int(joints[i]) + ((_456 < 0.0) ? 256 : 0)) * 3);\n            float _472 = abs(_456);\n            int param = _469;\n            r0 += (fa_pal_texel(param) * _472);\n            int param_1 = _469 + 1;\n            r1 += (fa_pal_texel(param_1) * _472);\n            int param_2 = _469 + 2;\n            r2 += (fa_pal_texel(param_2) * _472);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _439)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _523 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_523 == 0.0)\n            {\n                break;\n            }\n            int _534 = base + (param_6 * 3);\n            total += _523;\n            int param_7 = _534;\n            r0 += (fa_pal_texel(param_7) * _523);\n            int param_8 = _534 + 1;\n            r1 += (fa_pal_texel(param_8) * _523);\n            int param_9 = _534 + 2;\n            r2 += (fa_pal_texel(param_9) * _523);\n        }\n        if ((_439 < 8) && (total > 0.0))\n        {\n            vec4 _572 = vec4(total);\n            r0 /= _572;\n            r1 /= _572;\n            r2 /= _572;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _243 = cross(model[1].xyz, model[2].xyz);\n    float _247 = (dot(model[0].xyz, _243) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_243 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _247, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _247), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _326 = max(fa_material_vs[3].x, 0.0);\n    float _330 = length(v.world_normal);\n    if ((_326 <= 0.0) || (_330 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_330)) * _326);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _122 = fa_mesh_vs_params[11].x > 0.0;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        vec2 _143 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _144 = p;\n        float _147 = p.w;\n        float _158 = p.w;\n        vec2 _159 = (floor(((_144.xy / vec2(_147)) * _143) + vec2(0.5)) / _143) * _158;\n        p.x = _159.x;\n        p.y = _159.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _171;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _171 = uv * p.w;\n    }\n    else\n    {\n        _171 = uv;\n    }\n    return _171;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _887 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1085 = _887.world_pos;\n    fa_world_pos = _1085;\n    fa_world_normal = _887.world_normal;\n    fa_world_tangent = _887.world_tangent;\n    fa_vertex_color = _887.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1085, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _887;\n        vec4 param_7 = clip;\n        vec3 param_8 = _1085;\n        vec4 _929 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _929;\n        fa_vertex_color = vec4(fa_material_vs[2].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _940 = fa_retro_snap(param_9);\n    clip = _940;\n    vec2 param_10 = _887.uv;\n    vec4 param_11 = _940;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1042 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1042;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_322",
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
            "inst_name": "_426",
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
            "inst_name": "_593",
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
            "inst_name": "_2388",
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
            "inst_name": "_6446",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _732;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _732 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _732 = uv;\n    }\n    return _732;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _284;\n    if (info.x < 0.0)\n    {\n        _284 = (-1.0) - info.x;\n    }\n    else\n    {\n        _284 = info.x;\n    }\n    int _295 = int(_284);\n    int param = _295 + (level >> 1);\n    vec4 _302 = fa_vt_texel(param);\n    vec2 _307;\n    if ((level & 1) == 0)\n    {\n        _307 = _302.xy;\n    }\n    else\n    {\n        _307 = _302.zw;\n    }\n    vec2 _326 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _329 = fract(uv);\n    vec2 _344 = min(floor((_329 * _326) * vec2(0.0078125)), ceil(_326 * vec2(0.0078125)) - vec2(1.0));\n    int _360 = (int(_307.x) + (int(_344.y) * int(_307.y))) + int(_344.x);\n    int param_1 = (_295 + 8) + (_360 >> 2);\n    vec4 _369 = fa_vt_texel(param_1);\n    int _372 = _360 & 3;\n    float _376;\n    if (_372 == 0)\n    {\n        _376 = _369.x;\n    }\n    else\n    {\n        float _384;\n        if (_372 == 1)\n        {\n            _384 = _369.y;\n        }\n        else\n        {\n            float _392;\n            if (_372 == 2)\n            {\n                _392 = _369.z;\n            }\n            else\n            {\n                _392 = _369.w;\n            }\n            _384 = _392;\n        }\n        _376 = _384;\n    }\n    float _406 = max(_376 - 1.0, 0.0);\n    float _411 = floor(_406 * 0.000244140625);\n    float _416 = _406 - (_411 * 4096.0);\n    float _421 = floor(_416 * 0.015625);\n    vec2 _437 = max(floor(info.yz * exp2(-_411)), vec2(1.0));\n    return vec4((((vec2(_416 - (_421 * 64.0), _421) * 136.0) + vec2(4.0)) + clamp((_329 * _437) - (min(floor(_344 * exp2(float(level) - _411)), ceil(_437 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _437 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _494 = dx * info.yz;\n    vec2 _499 = dy * info.yz;\n    float _503 = dot(_494, _494);\n    float _507 = dot(_499, _499);\n    float _529 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _539 = clamp((0.5 * log2(max(max(min(_503, _507), max(_503, _507) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _529);\n    float _542 = floor(_539);\n    weight = _539 - _542;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_542);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_542 + 1.0, _529));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _569 = dx * tap.zw;\n    vec2 _574 = dy * tap.zw;\n    float _582 = max(length(_569), length(_574)) * side;\n    float _586;\n    if (_582 > 4.0)\n    {\n        _586 = 4.0 / _582;\n    }\n    else\n    {\n        _586 = 1.0;\n    }\n    return vec4(_569 * _586, _574 * _586);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _628 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _634 = min(_628, vec2(128.0) - _628);\n    vec3 _649 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _659 = bvec3(min(_634.x, _634.y) < 2.0);\n    return vec4(vec3(_659.x ? vec3(0.0).x : _649.x, _659.y ? vec3(0.0).y : _649.y, _659.z ? vec3(0.0).z : _649.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _716 = fa_linear_to_srgb(param);\n        c = _716;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _724 = fa_srgb_to_linear(param_1);\n            c = _724;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _113;\n    if (i.front_facing)\n    {\n        _113 = i.world_normal;\n    }\n    else\n    {\n        _113 = -i.world_normal;\n    }\n    vec3 _137 = normalize(i.world_tangent.xyz - (_113 * dot(_113, i.world_tangent.xyz)));\n    vec3 _165 = normalize(((_137 * m.x) + ((cross(_113, _137) * i.world_tangent.w) * m.y)) + (_113 * m.z));\n    vec3 _168;\n    if (i.front_facing)\n    {\n        _168 = _165;\n    }\n    else\n    {\n        _168 = -_165;\n    }\n    return _168;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _759 = dFdx(i.uv);\n    vec2 _763 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _759;\n        vec2 param_3 = _763;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _759;\n        vec2 param_9 = _763;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _804 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _759;\n        vec2 param_13 = _763;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _815 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _804.xy, _804.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _815.xy, _815.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _874 = fa_tex_fix(param_21, param_22);\n    vec4 _2028 = base_t;\n    _2028.x = _874.x;\n    _2028.y = _874.y;\n    _2028.z = _874.z;\n    base_t = _2028;\n    vec4 _889 = (_2028 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1958 = i.world_normal;\n    vec2 _1981 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _911 = dFdx(i.uv);\n        vec2 _915 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _911;\n            vec2 param_26 = _915;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _911;\n            vec2 param_32 = _915;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _954 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _911;\n            vec2 param_36 = _915;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _965 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _954.xy, _954.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _965.xy, _965.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _1024 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_1024 * 2.0) - vec3(1.0);\n        bool _1031 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1038;\n        if (_1031)\n        {\n            _1038 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1038 = _1031;\n        }\n        if (_1038)\n        {\n            _1981 = m.xy;\n        }\n        else\n        {\n            vec3 _1047 = m;\n            vec2 _1049 = _1047.xy * fa_mesh_fs_params[6].x;\n            vec3 _2037 = _1047;\n            _2037.x = _1049.x;\n            _2037.y = _1049.y;\n            m = _2037;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _2037;\n            _1958 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1063 = dFdx(i.uv);\n    vec2 _1067 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1063;\n        vec2 param_51 = _1067;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1063;\n        vec2 param_57 = _1067;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1106 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1063;\n        vec2 param_61 = _1067;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1117 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1106.xy, _1106.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1117.xy, _1117.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1175 = fa_tex_fix(param_69, param_70);\n    vec4 _2041 = mrt;\n    _2041.x = _1175.x;\n    _2041.y = _1175.y;\n    _2041.z = _1175.z;\n    mrt = _2041;\n    vec2 _1200 = dFdx(i.uv);\n    vec2 _1204 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1200;\n        vec2 param_74 = _1204;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1200;\n        vec2 param_80 = _1204;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1243 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1200;\n        vec2 param_84 = _1204;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1254 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1243.xy, _1243.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1254.xy, _1254.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1314 = fa_tex_fix(param_92, param_93);\n    vec2 _1326 = dFdx(i.uv);\n    vec2 _1330 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1326;\n        vec2 param_97 = _1330;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1326;\n        vec2 param_103 = _1330;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1369 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1326;\n        vec2 param_107 = _1330;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1380 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1369.xy, _1369.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1380.xy, _1380.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1444 = fa_tex_fix(param_115, param_116);\n    float _1963 = fa_mesh_fs_params[20].x;\n    float _1964 = fa_mesh_fs_params[20].y;\n    float _1967 = fa_mesh_fs_params[20].z;\n    float _1966 = fa_mesh_fs_params[21].w;\n    float _1969 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1963 *= _1314.y;\n            _1964 *= _1314.z;\n            _1966 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1967 *= mrt.x;\n            _1969 *= mrt.w;\n        }\n    }\n    return Surface(_889.xyz, _889.w, _1958, clamp(fa_mesh_fs_params[5].x * _1175.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1175.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1314.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1444), _1963, _1964, fa_mesh_fs_params[21].xyz, _1966, _1967, fa_mesh_fs_params[20].w, _1969, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1981);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _181 = normalize(s.normal);\n    vec3 _196 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_196, _181), -dot(cross(i.view_dir, _196), _181)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1829 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1829 = -_1829;\n    }\n    vec2 param = fa_uv;\n    vec2 _1612 = fa_retro_uv(param);\n    bool _1620 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1628;\n    if (_1620)\n    {\n        _1628 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1628 = _1620;\n    }\n    vec4 _1629;\n    if (_1628)\n    {\n        _1629 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1629 = fa_mesh_fs_params[0];\n    }\n    vec3 _1642 = normalize(_1629.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1829, fa_world_tangent, _1612, fa_vertex_color, _1642, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1829, fa_world_tangent, _1612, fa_vertex_color, _1642, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1657 = normalize(param_3.normal);\n    vec3 _1672 = normalize(vec3(dot(fa_pre_r0, _1657), dot(fa_pre_r1, _1657), dot(fa_pre_r2, _1657)));\n    float _1684 = _1672.z;\n    vec2 e = _1672.xy / vec2((abs(_1672.x) + abs(_1672.y)) + abs(_1684));\n    if (_1684 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1726 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1733;\n    if (_1726)\n    {\n        _1733 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1733 = _1726;\n    }\n    if (_1733)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_234",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _201 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_201 >> 16) & 255), float((_201 >> 8) & 255), float(_201 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _418 = int(fa_skin[0].y);\n    return (_418 == (-2)) ? fa_anim_header : _418;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _428 = fa_morph_header();\n    if (_428 < 0)\n    {\n        return;\n    }\n    int param = _428;\n    vec4 _437 = fa_pal_texel(param);\n    int _443 = min(int(_437.x), 64);\n    int _447 = int(_437.y);\n    int _452 = max(int(_437.z), 1);\n    int _456 = int(_437.w);\n    int _459 = _456 & 1;\n    int _460 = 1 + _459;\n    int _464 = _460 + ((_456 >> 1) & 1);\n    if (gl_VertexID >= _447)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _504;\n    for (int i = 0; i < _443; i++)\n    {\n        int param_1 = (_428 + 1) + (i >> 1);\n        vec4 _499 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _504 = _499.xy;\n        }\n        else\n        {\n            _504 = _499.zw;\n        }\n        int _522 = ((int(_504.x) * _447) + gl_VertexID) * _464;\n        int param_2 = _522;\n        int param_3 = _452;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _504.y);\n        if (shading)\n        {\n            if (_459 != 0)\n            {\n                int param_4 = _522 + 1;\n                int param_5 = _452;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _504.y);\n            }\n            if ((_456 & 2) != 0)\n            {\n                int param_6 = _522 + _460;\n                int param_7 = _452;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _504.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _581 = tangent;\n    vec3 _583 = _581.xyz + dt;\n    tangent.x = _583.x;\n    tangent.y = _583.y;\n    tangent.z = _583.z;\n    bool _597;\n    if (shading)\n    {\n        _597 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _597 = shading;\n    }\n    if (_597)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_456 & 2) != 0)\n        {\n            vec4 _613 = tangent;\n            vec4 _615 = tangent;\n            vec4 _620 = tangent;\n            vec3 _622 = _620.xyz * inversesqrt(max(dot(_613.xyz, _615.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _622.x;\n            tangent.y = _622.y;\n            tangent.z = _622.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _337 = max(fa_material_vs[3].x, 0.0);\n    float _341 = length(v.world_normal);\n    if ((_337 <= 0.0) || (_341 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_341)) * _337);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _129 = fa_mesh_vs_params[11].x > 0.0;\n    bool _136;\n    if (_129)\n    {\n        _136 = p.w > 0.0;\n    }\n    else\n    {\n        _136 = _129;\n    }\n    if (_136)\n    {\n        vec2 _150 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        vec2 _166 = (floor(((_151.xy / vec2(_154)) * _150) + vec2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _178;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _649 = fa_pal_texel(param);\n    int _654 = min(int(_649.x), 64);\n    int _658 = int(_649.y);\n    int _663 = max(int(_649.z), 1);\n    int _667 = int(_649.w);\n    int _675 = (1 + (_667 & 1)) + ((_667 >> 1) & 1);\n    if (gl_VertexID >= _658)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _706;\n    for (int i = 0; i < _654; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _701 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int param_2 = ((int(_706.x) * _658) + gl_VertexID) * _675;\n        int param_3 = _663;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _706.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _742 = int(fa_skin[0].z);\n    int hp = _742;\n    if (_742 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1162 = _870.world_pos;\n    mat4 _873 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _880 = vec4(_1162, 1.0);\n    fa_world_pos = _1162;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _880;\n    vec3 seen = _1162;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _870;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _915 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _915;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _920 = fa_retro_snap(param_9);\n    clip = _920;\n    vec2 param_10 = _870.uv;\n    vec4 param_11 = _920;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_873 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_873[0].x, _873[1].x, _873[2].x);\n    fa_pre_r1 = vec3(_873[0].y, _873[1].y, _873[2].y);\n    fa_pre_r2 = vec3(_873[0].z, _873[1].z, _873[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_855)\n    {\n        vec4 _983 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _880).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1162 + (fa_prev_model() * _983).xyz) - (model * _983).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_122",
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
            "inst_name": "_333",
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
            "inst_name": "_415",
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
            "inst_name": "_851",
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
            "inst_name": "_234",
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
            "inst_name": "_234",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[12];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _901 = int(fa_skin[0].y);\n    return (_901 == (-2)) ? fa_anim_header : _901;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _911 = fa_morph_header();\n    if (_911 < 0)\n    {\n        return;\n    }\n    int param = _911;\n    vec4 _920 = fa_pal_texel(param);\n    int _926 = min(int(_920.x), 64);\n    int _930 = int(_920.y);\n    int _935 = max(int(_920.z), 1);\n    int _939 = int(_920.w);\n    int _942 = _939 & 1;\n    int _943 = 1 + _942;\n    int _947 = _943 + ((_939 >> 1) & 1);\n    if (gl_VertexID >= _930)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _987;\n    for (int i = 0; i < _926; i++)\n    {\n        int param_1 = (_911 + 1) + (i >> 1);\n        vec4 _982 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _987 = _982.xy;\n        }\n        else\n        {\n            _987 = _982.zw;\n        }\n        int _1005 = ((int(_987.x) * _930) + gl_VertexID) * _947;\n        int param_2 = _1005;\n        int param_3 = _935;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _987.y);\n        if (shading)\n        {\n            if (_942 != 0)\n            {\n                int param_4 = _1005 + 1;\n                int param_5 = _935;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _987.y);\n            }\n            if ((_939 & 2) != 0)\n            {\n                int param_6 = _1005 + _943;\n                int param_7 = _935;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _987.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1064 = tangent;\n    vec3 _1066 = _1064.xyz + dt;\n    tangent.x = _1066.x;\n    tangent.y = _1066.y;\n    tangent.z = _1066.z;\n    bool _1080;\n    if (shading)\n    {\n        _1080 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1080 = shading;\n    }\n    if (_1080)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_939 & 2) != 0)\n        {\n            vec4 _1096 = tangent;\n            vec4 _1098 = tangent;\n            vec4 _1103 = tangent;\n            vec3 _1105 = _1103.xyz * inversesqrt(max(dot(_1096.xyz, _1098.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1105.x;\n            tangent.y = _1105.y;\n            tangent.z = _1105.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _426 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _426) & 65535u);\n    return float((weights[i >> 1] >> _426) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _472 = int(fa_skin[1].x);\n    if (_472 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _489 = uintBitsToFloat(weights[i]);\n            int _502 = base + ((int(joints[i]) + ((_489 < 0.0) ? 256 : 0)) * 3);\n            float _505 = abs(_489);\n            int param = _502;\n            r0 += (fa_pal_texel(param) * _505);\n            int param_1 = _502 + 1;\n            r1 += (fa_pal_texel(param_1) * _505);\n            int param_2 = _502 + 2;\n            r2 += (fa_pal_texel(param_2) * _505);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _472)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _556 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_556 == 0.0)\n            {\n                break;\n            }\n            int _567 = base + (param_6 * 3);\n            total += _556;\n            int param_7 = _567;\n            r0 += (fa_pal_texel(param_7) * _556);\n            int param_8 = _567 + 1;\n            r1 += (fa_pal_texel(param_8) * _556);\n            int param_9 = _567 + 2;\n            r2 += (fa_pal_texel(param_9) * _556);\n        }\n        if ((_472 < 8) && (total > 0.0))\n        {\n            vec4 _605 = vec4(total);\n            r0 /= _605;\n            r1 /= _605;\n            r2 /= _605;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _279 = cross(model[1].xyz, model[2].xyz);\n    float _283 = (dot(model[0].xyz, _279) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_279 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _283, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _283), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _360 = max(fa_material_vs[3].x, 0.0);\n    float _364 = length(v.world_normal);\n    if ((_360 <= 0.0) || (_364 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_364)) * _360);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _152 = fa_mesh_vs_params[11].x > 0.0;\n    bool _159;\n    if (_152)\n    {\n        _159 = p.w > 0.0;\n    }\n    else\n    {\n        _159 = _152;\n    }\n    if (_159)\n    {\n        vec2 _173 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _174 = p;\n        float _177 = p.w;\n        float _188 = p.w;\n        vec2 _189 = (floor(((_174.xy / vec2(_177)) * _173) + vec2(0.5)) / _173) * _188;\n        p.x = _189.x;\n        p.y = _189.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _201;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _201 = uv * p.w;\n    }\n    else\n    {\n        _201 = uv;\n    }\n    return _201;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _690 = int(fa_skin[1].x);\n    if (_690 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _707 = uintBitsToFloat(weights[i]);\n            int _719 = base + ((int(joints[i]) + ((_707 < 0.0) ? 256 : 0)) * 3);\n            float _722 = abs(_707);\n            int param = _719;\n            r0 += (fa_prev_pal_texel(param) * _722);\n            int param_1 = _719 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _722);\n            int param_2 = _719 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _722);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _690)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _773 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_773 == 0.0)\n            {\n                break;\n            }\n            int _784 = base + (param_6 * 3);\n            total += _773;\n            int param_7 = _784;\n            r0 += (fa_prev_pal_texel(param_7) * _773);\n            int param_8 = _784 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _773);\n            int param_9 = _784 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _773);\n        }\n        if ((_690 < 8) && (total > 0.0))\n        {\n            vec4 _822 = vec4(total);\n            r0 /= _822;\n            r1 /= _822;\n            r2 /= _822;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1132 = fa_pal_texel(param);\n    int _1137 = min(int(_1132.x), 64);\n    int _1141 = int(_1132.y);\n    int _1146 = max(int(_1132.z), 1);\n    int _1150 = int(_1132.w);\n    int _1158 = (1 + (_1150 & 1)) + ((_1150 >> 1) & 1);\n    if (gl_VertexID >= _1141)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1189;\n    for (int i = 0; i < _1137; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1184 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1189 = _1184.xy;\n        }\n        else\n        {\n            _1189 = _1184.zw;\n        }\n        int param_2 = ((int(_1189.x) * _1141) + gl_VertexID) * _1158;\n        int param_3 = _1146;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1189.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1225 = int(fa_skin[0].z);\n    int hp = _1225;\n    if (_1225 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1532 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1532) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1661 = _1348.world_pos;\n    mat4 _1351 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1358 = vec4(_1661, 1.0);\n    fa_world_pos = _1661;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1358;\n    vec3 seen = _1661;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _1348;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _1393 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1393;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _1398 = fa_retro_snap(param_9);\n    clip = _1398;\n    vec2 param_10 = _1348.uv;\n    vec4 param_11 = _1398;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_1351 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_1351[0].x, _1351[1].x, _1351[2].x);\n    fa_pre_r1 = vec3(_1351[0].y, _1351[1].y, _1351[2].y);\n    fa_pre_r2 = vec3(_1351[0].z, _1351[1].z, _1351[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1333)\n    {\n        vec4 _1461 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1358).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1661 + (fa_prev_model() * _1461).xyz) - (model * _1461).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1614 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1614;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_146",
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
            "inst_name": "_356",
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
            "inst_name": "_460",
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
            "inst_name": "_1329",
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
            "inst_name": "_234",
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
