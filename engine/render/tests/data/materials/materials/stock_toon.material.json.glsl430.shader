{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[12];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\nlayout(binding = 9) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 12) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 13) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7063;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _7063 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7063 = uv;\n    }\n    return _7063;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1669 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1676;\n    if (!_1669)\n    {\n        _1676 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1676 = _1669;\n    }\n    bool _1684;\n    if (!_1676)\n    {\n        _1684 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1684 = _1676;\n    }\n    bool _1691;\n    if (!_1684)\n    {\n        _1691 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1691 = _1684;\n    }\n    bool _1698;\n    if (!_1691)\n    {\n        _1698 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1698 = _1691;\n    }\n    if (_1698)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1708 = vec4(world_pos, 1.0);\n    float _1714 = dot(fa_mesh_fs_params[16], _1708);\n    if (!(_1714 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1736 = vec2(dot(fa_mesh_fs_params[14], _1708), dot(fa_mesh_fs_params[15], _1708)) / vec2(_1714);\n    int _1740 = int(fa_mesh_fs_params[18].x);\n    int _1744 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1744) + clamp(int(floor(((_1736.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1744 - 1)) * _1740)) + clamp(int(floor(((_1736.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1740 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1820 = fa_cluster_texel(param);\n    return ivec2(int(_1820.x), int(_1820.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6158 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6161 = fwidth(_6158);\n    bool _6164 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6171;\n    if (!_6164)\n    {\n        _6171 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6171 = _6164;\n    }\n    if (_6171)\n    {\n        fa_rt_slope = min(1.5 * _6161, 0.100000001490116119384765625 * _6158);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6186 = fa_cluster_lookup(param);\n    fa_cl_slot = _6186.x;\n    fa_cl_local = _6186.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _6640;\n    if (info.x < 0.0)\n    {\n        _6640 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6640 = info.x;\n    }\n    int _6651 = int(_6640);\n    int param = _6651 + (level >> 1);\n    vec4 _6658 = fa_vt_texel(param);\n    vec2 _6663;\n    if ((level & 1) == 0)\n    {\n        _6663 = _6658.xy;\n    }\n    else\n    {\n        _6663 = _6658.zw;\n    }\n    vec2 _6681 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _6684 = fract(uv);\n    vec2 _6698 = min(floor((_6684 * _6681) * vec2(0.0078125)), ceil(_6681 * vec2(0.0078125)) - vec2(1.0));\n    int _6714 = (int(_6663.x) + (int(_6698.y) * int(_6663.y))) + int(_6698.x);\n    int param_1 = (_6651 + 8) + (_6714 >> 2);\n    vec4 _6722 = fa_vt_texel(param_1);\n    int _6725 = _6714 & 3;\n    float _6729;\n    if (_6725 == 0)\n    {\n        _6729 = _6722.x;\n    }\n    else\n    {\n        float _6737;\n        if (_6725 == 1)\n        {\n            _6737 = _6722.y;\n        }\n        else\n        {\n            float _6745;\n            if (_6725 == 2)\n            {\n                _6745 = _6722.z;\n            }\n            else\n            {\n                _6745 = _6722.w;\n            }\n            _6737 = _6745;\n        }\n        _6729 = _6737;\n    }\n    float _6759 = max(_6729 - 1.0, 0.0);\n    float _6764 = floor(_6759 * 0.000244140625);\n    float _6769 = _6759 - (_6764 * 4096.0);\n    float _6773 = floor(_6769 * 0.015625);\n    vec2 _6789 = max(floor(info.yz * exp2(-_6764)), vec2(1.0));\n    return vec4((((vec2(_6769 - (_6773 * 64.0), _6773) * 136.0) + vec2(4.0)) + clamp((_6684 * _6789) - (min(floor(_6698 * exp2(float(level) - _6764)), ceil(_6789 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _6789 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _6842 = dx * info.yz;\n    vec2 _6847 = dy * info.yz;\n    float _6851 = dot(_6842, _6842);\n    float _6855 = dot(_6847, _6847);\n    float _6876 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6885 = clamp((0.5 * log2(max(max(min(_6851, _6855), max(_6851, _6855) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _6876);\n    float _6888 = floor(_6885);\n    weight = _6885 - _6888;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_6888);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_6888 + 1.0, _6876));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _6915 = dx * tap.zw;\n    vec2 _6920 = dy * tap.zw;\n    float _6928 = max(length(_6915), length(_6920)) * side;\n    float _6932;\n    if (_6928 > 4.0)\n    {\n        _6932 = 4.0 / _6928;\n    }\n    else\n    {\n        _6932 = 1.0;\n    }\n    return vec4(_6915 * _6932, _6920 * _6932);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _6974 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _6980 = min(_6974, vec2(128.0) - _6974);\n    vec3 _6994 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _7002 = bvec3(min(_6980.x, _6980.y) < 2.0);\n    return vec4(vec3(_7002.x ? vec3(0.0).x : _6994.x, _7002.y ? vec3(0.0).y : _6994.y, _7002.z ? vec3(0.0).z : _6994.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7047 = fa_linear_to_srgb(param);\n        c = _7047;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7055 = fa_srgb_to_linear(param_1);\n            c = _7055;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _513;\n    if (i.front_facing)\n    {\n        _513 = i.world_normal;\n    }\n    else\n    {\n        _513 = -i.world_normal;\n    }\n    vec3 _537 = normalize(i.world_tangent.xyz - (_513 * dot(_513, i.world_tangent.xyz)));\n    vec3 _564 = normalize(((_537 * m.x) + ((cross(_513, _537) * i.world_tangent.w) * m.y)) + (_513 * m.z));\n    vec3 _567;\n    if (i.front_facing)\n    {\n        _567 = _564;\n    }\n    else\n    {\n        _567 = -_564;\n    }\n    return _567;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _7191 = dFdx(i.uv);\n    vec2 _7195 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _7191;\n        vec2 param_3 = _7195;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _7191;\n        vec2 param_9 = _7195;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _7235 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _7191;\n        vec2 param_13 = _7195;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _7246 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _7235.xy, _7235.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _7246.xy, _7246.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _7305 = fa_tex_fix(param_21, param_22);\n    vec4 _11783 = base_t;\n    _11783.x = _7305.x;\n    _11783.y = _7305.y;\n    _11783.z = _7305.z;\n    base_t = _11783;\n    vec4 _7319 = (_11783 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11506 = i.world_normal;\n    vec2 _11529 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _7339 = dFdx(i.uv);\n        vec2 _7343 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _7339;\n            vec2 param_26 = _7343;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _7339;\n            vec2 param_32 = _7343;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _7382 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _7339;\n            vec2 param_36 = _7343;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _7393 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _7382.xy, _7382.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _7393.xy, _7393.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _7452 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_7452 * 2.0) - vec3(1.0);\n        bool _7459 = fa_mesh_fs_params[58].w > 0.5;\n        bool _7466;\n        if (_7459)\n        {\n            _7466 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _7466 = _7459;\n        }\n        if (_7466)\n        {\n            _11529 = m.xy;\n        }\n        else\n        {\n            vec3 _7475 = m;\n            vec2 _7477 = _7475.xy * fa_mesh_fs_params[6].x;\n            vec3 _11792 = _7475;\n            _11792.x = _7477.x;\n            _11792.y = _7477.y;\n            m = _11792;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _11792;\n            _11506 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _7491 = dFdx(i.uv);\n    vec2 _7495 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _7491;\n        vec2 param_51 = _7495;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _7491;\n        vec2 param_57 = _7495;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _7534 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _7491;\n        vec2 param_61 = _7495;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _7545 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _7534.xy, _7534.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _7545.xy, _7545.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _7603 = fa_tex_fix(param_69, param_70);\n    vec4 _11796 = mrt;\n    _11796.x = _7603.x;\n    _11796.y = _7603.y;\n    _11796.z = _7603.z;\n    mrt = _11796;\n    vec2 _7627 = dFdx(i.uv);\n    vec2 _7631 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _7627;\n        vec2 param_74 = _7631;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _7627;\n        vec2 param_80 = _7631;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _7670 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _7627;\n        vec2 param_84 = _7631;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _7681 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _7670.xy, _7670.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _7681.xy, _7681.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _7740 = fa_tex_fix(param_92, param_93);\n    vec2 _7752 = dFdx(i.uv);\n    vec2 _7756 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _7752;\n        vec2 param_97 = _7756;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _7752;\n        vec2 param_103 = _7756;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _7795 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _7752;\n        vec2 param_107 = _7756;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _7806 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _7795.xy, _7795.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _7806.xy, _7806.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _7876 = fa_tex_fix(param_115, param_116);\n    float _11511 = fa_mesh_fs_params[20].x;\n    float _11512 = fa_mesh_fs_params[20].y;\n    float _11515 = fa_mesh_fs_params[20].z;\n    float _11514 = fa_mesh_fs_params[21].w;\n    float _11517 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11511 *= _7740.y;\n            _11512 *= _7740.z;\n            _11514 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11515 *= mrt.x;\n            _11517 *= mrt.w;\n        }\n    }\n    return Surface(_7319.xyz, _7319.w, _11506, clamp(fa_mesh_fs_params[5].x * _7603.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7603.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7740.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7876), _11511, _11512, fa_mesh_fs_params[21].xyz, _11514, _11515, fa_mesh_fs_params[20].w, _11517, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _11529);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _6385 = normalize(s.normal);\n    vec3 _6398 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_6398, _6385), -dot(cross(i.view_dir, _6398), _6385)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _9967 = fa_light_texel(param);\n    vec2 _9972;\n    if ((level & 1) == 0)\n    {\n        _9972 = _9967.xy;\n    }\n    else\n    {\n        _9972 = _9967.zw;\n    }\n    vec2 _9990 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10004 = min(floor((uv * _9990) * vec2(0.0078125)), ceil(_9990 * vec2(0.0078125)) - vec2(1.0));\n    int _10020 = (int(_9972.x) + (int(_10004.y) * int(_9972.y))) + int(_10004.x);\n    int param_1 = (base_levels + 8) + (_10020 >> 2);\n    vec4 _10028 = fa_light_texel(param_1);\n    int _10031 = _10020 & 3;\n    float _10035;\n    if (_10031 == 0)\n    {\n        _10035 = _10028.x;\n    }\n    else\n    {\n        float _10043;\n        if (_10031 == 1)\n        {\n            _10043 = _10028.y;\n        }\n        else\n        {\n            float _10051;\n            if (_10031 == 2)\n            {\n                _10051 = _10028.z;\n            }\n            else\n            {\n                _10051 = _10028.w;\n            }\n            _10043 = _10051;\n        }\n        _10035 = _10043;\n    }\n    float _10065 = max(_10035 - 1.0, 0.0);\n    float _10069 = floor(_10065 * 0.000244140625);\n    float _10074 = _10065 - (_10069 * 4096.0);\n    float _10078 = floor(_10074 * 0.015625);\n    vec2 _10094 = max(floor(g0.yz * exp2(-_10069)), vec2(1.0));\n    return vec4(((vec2(_10074 - (_10078 * 64.0), _10078) * 136.0) + vec2(4.0)) + clamp((uv * _10094) - (min(floor(_10004 * exp2(float(level) - _10069)), ceil(_10094 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _10094);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _10141 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _10141 - 1;\n    vec4 _10146 = fa_light_texel(param);\n    int param_1 = _10141;\n    vec4 _10151 = fa_light_texel(param_1);\n    int param_2 = _10141 + 1;\n    vec4 _10156 = fa_light_texel(param_2);\n    int param_3 = _10141 + 2;\n    vec4 _10161 = fa_light_texel(param_3);\n    int param_4 = _10141 + 3;\n    vec4 _10166 = fa_light_texel(param_4);\n    int param_5 = _10141 + 4;\n    vec4 _10171 = fa_light_texel(param_5);\n    vec4 _10177 = vec4(world, 1.0);\n    float _10184 = dot(_10151, _10177);\n    vec3 _10191 = dFdx(world);\n    vec3 _10194 = dFdy(world);\n    vec2 _10199 = _10166.xy;\n    vec2 _10202 = (vec3(dot(_10146, _10177), _10184, dot(_10156, _10177)).xz * _10199) + vec2(0.5);\n    bool _10206 = any(lessThan(_10202, vec2(0.0)));\n    bool _10213;\n    if (!_10206)\n    {\n        _10213 = any(greaterThan(_10202, vec2(1.0)));\n    }\n    else\n    {\n        _10213 = _10206;\n    }\n    if (_10213)\n    {\n        return;\n    }\n    vec3 _10219 = _10146.xyz;\n    vec3 _10223 = _10156.xyz;\n    vec2 _10231 = _10161.yz;\n    vec2 _10232 = (vec2(dot(_10219, _10191), dot(_10223, _10191)) * _10199) * _10231;\n    vec2 _10248 = (vec2(dot(_10219, _10194), dot(_10223, _10194)) * _10199) * _10231;\n    float _10252 = dot(_10232, _10232);\n    float _10256 = dot(_10248, _10248);\n    vec4 param_6 = _10161;\n    int param_7 = int(_10161.x + 0.5);\n    vec2 param_8 = _10202;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_10252, _10256), max(_10252, _10256) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10166.z - 1.0));\n    vec4 _10289 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _10294 = _10289.xy - vec2(0.5);\n    vec2 _10297 = floor(_10294);\n    ivec2 _10298 = ivec2(_10297);\n    vec2 _10309 = _10294 - _10297;\n    vec4 _10316 = texelFetch(fa_emissive_tex_fa_smp, _10298, 0);\n    vec4 _10324 = texelFetch(fa_emissive_tex_fa_smp, _10298 + ivec2(1, 0), 0);\n    vec4 _10332 = texelFetch(fa_emissive_tex_fa_smp, _10298 + ivec2(0, 1), 0);\n    vec4 _10340 = texelFetch(fa_emissive_tex_fa_smp, _10298 + ivec2(1), 0);\n    ivec2 _10347 = _10298 + ivec2(int(_10161.w + 0.5), 0);\n    vec4 _10349 = texelFetch(fa_emissive_tex_fa_smp, _10347, 0);\n    vec4 _10359 = texelFetch(fa_emissive_tex_fa_smp, _10347 + ivec2(1, 0), 0);\n    vec4 _10369 = texelFetch(fa_emissive_tex_fa_smp, _10347 + ivec2(0, 1), 0);\n    vec4 _10379 = texelFetch(fa_emissive_tex_fa_smp, _10347 + ivec2(1), 0);\n    float _10390 = ((_10316.w * 65280.0) + (_10349.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10399 = ((_10324.w * 65280.0) + (_10359.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10408 = ((_10332.w * 65280.0) + (_10369.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10417 = ((_10340.w * 65280.0) + (_10379.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10424 = _10309.x;\n    float _10432 = _10309.y;\n    float _10435 = _10171.y;\n    float _10450 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_10184 - (_10171.x + (mix(mix(_10390, _10399, _10424), mix(_10408, _10417, _10424), _10432) * _10435))) * _10171.z);\n    if (_10450 <= 0.0)\n    {\n        return;\n    }\n    vec4 _10461 = vec4(_10424);\n    vec4 _10471 = vec4(_10432);\n    vec4 _10472 = mix(mix(_10316, _10324, _10461), mix(_10332, _10340, _10461), _10471);\n    vec4 _10489 = mix(mix(_10349, _10359, _10461), mix(_10369, _10379, _10461), _10471);\n    vec2 _10499 = vec2(1.0) / max(_10199 * _10289.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _10537 = (_10489.xy * 2.0) - vec2(1.0);\n    vec3 _10557 = (normalize(vec3(-((mix(_10399 - _10390, _10417 - _10408, _10432) * _10435) / _10499.x), 1.0, -((mix(_10408 - _10390, _10417 - _10399, _10424) * _10435) / _10499.y))) * sqrt(max(1.0 - dot(_10537, _10537), 0.0))) + vec3(_10537.x, 0.0, _10537.y);\n    vec3 _10582;\n    if (_10166.w > 0.5)\n    {\n        vec3 param_10 = _10472.xyz;\n        float param_11 = 1.0;\n        vec3 _10589 = fa_tex_fix(param_10, param_11);\n        _10582 = _10589;\n    }\n    else\n    {\n        _10582 = _10472.xyz;\n    }\n    vec3 _10595 = vec3(_10450);\n    s.albedo = mix(s.albedo, _10582, _10595);\n    s.normal = normalize(mix(s.normal, normalize(((_10219 * _10557.x) + (_10151.xyz * _10557.y)) + (_10223 * _10557.z)), _10595));\n    s.roughness = mix(s.roughness, _10489.z, _10450);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1893 = rect.zw - rect.xy;\n    vec2 _1897 = _1893 * atlas;\n    vec2 _1901 = ddx * _1897;\n    vec2 _1905 = ddy * _1897;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1893), clamp(0.5 * log2(max(max(dot(_1901, _1901), dot(_1905, _1905)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1938 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1945;\n    if (!_1938)\n    {\n        _1945 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1945 = _1938;\n    }\n    if (_1945)\n    {\n        return;\n    }\n    vec3 _1951 = dFdx(world_pos);\n    vec3 _1954 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1958 = fa_cluster_texel(param);\n    int _1962 = int(_1958.w);\n    if (_1962 < 1)\n    {\n        return;\n    }\n    int _1972 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1972;\n    vec4 _1976 = fa_light_texel(param_1);\n    vec2 _1979 = _1976.yz;\n    int _1983 = int(_1976.w);\n    int param_2 = _1972 + 1;\n    vec4 _1988 = fa_light_texel(param_2);\n    float _1989 = _1988.x;\n    int _1995 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1999 = int(_1958.z);\n    vec3 _2264;\n    for (int k = 0; k < _1962; k++)\n    {\n        int _2012 = _1999 + k;\n        int param_3 = _1983 + (_2012 >> 2);\n        int _2029 = (_1972 + 2) + (int(fa_light_texel(param_3)[_2012 & 3]) * 7);\n        int param_4 = _2029 + 6;\n        vec4 _2034 = fa_light_texel(param_4);\n        if (((int(_2034.w + 0.5) >> _1995) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2029;\n        vec4 _2049 = fa_light_texel(param_5);\n        int param_6 = _2029 + 1;\n        vec4 _2054 = fa_light_texel(param_6);\n        int param_7 = _2029 + 2;\n        vec4 _2059 = fa_light_texel(param_7);\n        vec3 _2062 = _2049.xyz;\n        float _2067 = dot(_2062, world_pos) + _2049.w;\n        vec3 _2069 = _2054.xyz;\n        float _2074 = dot(_2069, world_pos) + _2054.w;\n        vec3 _2076 = _2059.xyz;\n        float _2081 = dot(_2076, world_pos) + _2059.w;\n        bool _2086 = abs(_2067) > 0.5;\n        bool _2094;\n        if (!_2086)\n        {\n            _2094 = abs(_2074) > 0.5;\n        }\n        else\n        {\n            _2094 = _2086;\n        }\n        bool _2102;\n        if (!_2094)\n        {\n            _2102 = abs(_2081) > 0.5;\n        }\n        else\n        {\n            _2102 = _2094;\n        }\n        if (_2102)\n        {\n            continue;\n        }\n        float _2117 = clamp(dot(geo_normal, normalize(_2076)) * _2034.z, 0.0, 1.0);\n        if (_2117 <= 0.0)\n        {\n            continue;\n        }\n        float _2137 = (clamp((0.5 - abs(_2081)) * 10.0, 0.0, 1.0) * _2117) * _2034.x;\n        vec2 _2145 = vec2(_2067 + 0.5, 0.5 - _2074);\n        vec2 _2155 = vec2(dot(_2062, _1951), dot(_2069, _1951));\n        vec2 _2165 = vec2(dot(_2062, _1954), dot(_2069, _1954));\n        int param_8 = _2029 + 5;\n        vec4 _2170 = fa_light_texel(param_8);\n        int param_9 = _2029 + 3;\n        vec4 _2175 = fa_light_texel(param_9);\n        int param_10 = _2029 + 4;\n        vec4 _2180 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2170.xyz;\n        bool _2190 = _2175.z > _2175.x;\n        if (_2190)\n        {\n            vec4 param_11 = _2175;\n            vec2 param_12 = _2145;\n            vec2 param_13 = _1979;\n            vec2 param_14 = _2155;\n            vec2 param_15 = _2165;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1989 > 0.5) && (_1989 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2216 = fa_dc_to_linear(param_16);\n                vec4 _11607 = tx;\n                _11607.x = _2216.x;\n                _11607.y = _2216.y;\n                _11607.z = _2216.z;\n                tx = _11607;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2137 * tex_a) * _2170.w, 0.0, 1.0)));\n        if (_2180.z > _2180.x)\n        {\n            vec4 param_17 = _2180;\n            vec2 param_18 = _2145;\n            vec2 param_19 = _1979;\n            vec2 param_20 = _2155;\n            vec2 param_21 = _2165;\n            vec4 _2260 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1989 > 1.5)\n            {\n                vec3 param_22 = _2260.xyz;\n                vec3 _2270 = fa_dc_to_srgb(param_22);\n                _2264 = _2270;\n            }\n            else\n            {\n                _2264 = _2260.xyz;\n            }\n            vec3 _2279 = (_2264 * 2.0) - vec3(1.0);\n            vec2 _2284 = _2279.xy * _2034.y;\n            vec3 _2306 = (normalize(_2062) * _2284.x) + (normalize(_2069) * _2284.y);\n            vec3 _2309 = normalize(normal);\n            normal = normalize(mix(_2309, normalize((_2309 * max(_2279.z, 0.0500000007450580596923828125)) + (_2306 - (_2309 * dot(_2309, _2306)))), vec3(clamp(_2137 * (_2190 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8210 = ix < org.x;\n    bool _8219;\n    if (!_8210)\n    {\n        _8219 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8219 = _8210;\n    }\n    bool _8227;\n    if (!_8219)\n    {\n        _8227 = iz < org.y;\n    }\n    else\n    {\n        _8227 = _8219;\n    }\n    bool _8236;\n    if (!_8227)\n    {\n        _8236 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8236 = _8227;\n    }\n    if (_8236)\n    {\n        return 0.0;\n    }\n    int _8246 = ((ix & 31) * 32) + (iz & 31);\n    int _8251 = base + (_8246 >> 2);\n    vec4 _8262 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8251 & 1023, _8251 >> 10), 0);\n    int _8265 = _8246 & 3;\n    float _8269;\n    if (_8265 == 0)\n    {\n        _8269 = _8262.x;\n    }\n    else\n    {\n        float _8277;\n        if (_8265 == 1)\n        {\n            _8277 = _8262.y;\n        }\n        else\n        {\n            float _8285;\n            if (_8265 == 2)\n            {\n                _8285 = _8262.z;\n            }\n            else\n            {\n                _8285 = _8262.w;\n            }\n            _8277 = _8285;\n        }\n        _8269 = _8277;\n    }\n    return float(y < (_8269 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8315 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8320 = _8315.xz - vec2(0.5);\n    vec2 _8323 = floor(_8320);\n    vec2 _8327 = _8320 - _8323;\n    int _8331 = int(_8323.x);\n    int _8335 = int(_8323.y);\n    int _8339 = int(fa_mesh_fs_params[68].x);\n    ivec2 _8347 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _8331;\n    int param_1 = _8335;\n    float _8355 = _8315.y;\n    float param_2 = _8355;\n    int param_3 = _8339;\n    ivec2 param_4 = _8347;\n    int _8363 = _8331 + 1;\n    int param_5 = _8363;\n    int param_6 = _8335;\n    float param_7 = _8355;\n    int param_8 = _8339;\n    ivec2 param_9 = _8347;\n    int _8377 = _8335 + 1;\n    int param_10 = _8331;\n    int param_11 = _8377;\n    float param_12 = _8355;\n    int param_13 = _8339;\n    ivec2 param_14 = _8347;\n    int param_15 = _8363;\n    int param_16 = _8377;\n    float param_17 = _8355;\n    int param_18 = _8339;\n    ivec2 param_19 = _8347;\n    float _8407 = _8327.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8407), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8407), _8327.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _7997 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8007 = _7997 + vec3(dot(_7997, _7997.yzx + vec3(33.3300018310546875)));\n    return fract((_8007.x + _8007.y) * _8007.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8021 = floor(p);\n    vec2 _8024 = fract(p);\n    vec2 _8032 = (_8024 * _8024) * (vec2(3.0) - (_8024 * 2.0));\n    vec2 _8037 = mod(_8021, vec2(period));\n    vec2 _8044 = mod(_8021 + vec2(1.0), vec2(period));\n    vec2 param = _8037;\n    vec2 param_1 = vec2(_8044.x, _8037.y);\n    float _8056 = _8032.x;\n    vec2 param_2 = vec2(_8037.x, _8044.y);\n    vec2 param_3 = _8044;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8056), mix(fa_hash21(param_2), fa_hash21(param_3), _8056), _8032.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8099 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8099 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8107 = xz * 3.0;\n    vec2 _8113 = mod(floor(_8107), vec2(3840.0));\n    vec2 param = _8113 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8131 = fract(_8107) - vec2(0.5);\n    vec2 param_1 = _8113 + vec2(3.0);\n    vec2 param_2 = _8113 + vec2(29.0);\n    vec2 _8149 = _8131 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8113 + vec2(17.0);\n    float _8161 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8164 = length(_8149);\n    float _8169 = _8164 - (_8161 * 0.3499999940395355224609375);\n    return (_8149 / vec2(max(_8164, 9.9999997473787516355514526367188e-05))) * ((sin(_8169 * 70.0) * (((1.0 - _8161) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8169)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8131.x), abs(_8131.y))))) * _8099);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8423 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _8423;\n    float _8427 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _8427;\n    float _8431 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _8431;\n    if (((_8423 <= 0.0) && (_8427 <= 0.0)) && (_8431 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8449 = 1.0 - fa_shelter(param);\n    float _8451 = wet;\n    float _8452 = _8451 * _8449;\n    wet = _8452;\n    float _8454 = snow;\n    float _8455 = _8454 * _8449;\n    snow = _8455;\n    float _8457 = pud;\n    float _8458 = _8457 * _8449;\n    pud = _8458;\n    if (((_8452 <= 0.0) && (_8455 <= 0.0)) && (_8458 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8473 = s.normal;\n    float _8477 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8473).y);\n    float _8480 = s.metallic;\n    float _8482 = 1.0 - clamp(_8480, 0.0, 1.0);\n    float _8486 = 1.0 - _8477;\n    float _8487 = wet * _8486;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8487) * _8482));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8487);\n    float _8510 = (0.300000011920928955078125 * _8487) * _8482;\n    if (_8510 > s.clearcoat)\n    {\n        s.clearcoat = _8510;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8523;\n    if (pud > 0.0)\n    {\n        _8523 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8523 = 0.0;\n    }\n    if (_8523 > 0.0)\n    {\n        vec2 _8541 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8541 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8541 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8575 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8523) * _8486;\n        if (_8575 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8575));\n            float _8590 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_8590 > 0.0)\n            {\n                vec2 param_5 = _8541;\n                float param_6 = _8590;\n                float param_7 = fa_footprint;\n                vec2 _8602 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8602.x, 0.0, _8602.y) * _8575);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8575));\n            s.metallic *= (1.0 - _8575);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8575);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8575);\n            s.clearcoat = max(s.clearcoat, _8575);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8477 * 0.949999988079071044921875));\n    s.metallic *= _8486;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8477);\n    s.clearcoat *= _8486;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _8691 = float(3 << rootLevel);\n    float span = _8691;\n    vec3 _8697 = floor(rel / vec3(_8691));\n    bool _8700 = any(lessThan(_8697, vec3(0.0)));\n    bool _8708;\n    if (!_8700)\n    {\n        _8708 = any(greaterThanEqual(_8697, dims));\n    }\n    else\n    {\n        _8708 = _8700;\n    }\n    if (_8708)\n    {\n        return 0;\n    }\n    int _8728 = int((_8697.x + (dims.x * (_8697.y + (dims.y * _8697.z)))) + 0.5);\n    int param = base + (_8728 / 4);\n    int code = int(fa_light_texel(param)[_8728 & 3]);\n    vec3 org = _8697 * span;\n    int _8746 = rootLevel + 2;\n    for (int k = 0; (k < _8746) && (code > 0); k++)\n    {\n        float _8759 = span;\n        float _8760 = _8759 * 0.5;\n        span = _8760;\n        vec3 _8762 = org;\n        vec3 _8767 = step(_8762 + vec3(_8760), rel);\n        org = _8762 + (_8767 * _8760);\n        int _8785 = int(((_8767.x + (2.0 * _8767.y)) + (4.0 * _8767.z)) + 0.5);\n        int param_1 = (base + code) + (_8785 / 4);\n        code = int(fa_light_texel(param_1)[_8785 & 3]);\n    }\n    int _8802;\n    if (code < 0)\n    {\n        _8802 = -code;\n    }\n    else\n    {\n        _8802 = 0;\n    }\n    return _8802;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5568 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5571 = _5568.x;\n    float _5573 = _5568.z;\n    vec2 e = vec2(_5571, _5573);\n    if (_5568.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5573)) * ((_5571 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5571)) * ((_5573 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _8817 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _8825 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _8833 = fa_light_texel(param_2);\n    float _8837 = max(_8817.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8845 = (fa_world_pos - _8817.xyz) / vec3(_8837);\n    int _8852 = region + int(_8833.x + 0.5);\n    int param_3 = _8852;\n    vec3 param_4 = _8845;\n    vec3 param_5 = _8825.xyz;\n    int param_6 = int(_8825.w + 0.5);\n    int _8866 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8866 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _8881 = _8845 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8885 = _8852 + _8866;\n    int param_7 = _8885;\n    vec4 _8887 = fa_light_texel(param_7);\n    bool _8891 = _8887.x < 0.0;\n    int _8894;\n    if (_8891)\n    {\n        _8894 = min(int(_8887.y + 0.5), 8);\n    }\n    else\n    {\n        _8894 = 1;\n    }\n    float _8908 = 0.3257350027561187744140625 * n.y;\n    float _8912 = 0.3257350027561187744140625 * n.z;\n    float _8916 = 0.3257350027561187744140625 * n.x;\n    float _8923 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8930 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8939 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8946 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8959 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8969 = 8 + int(_8833.w);\n    int _8981;\n    float _9138;\n    float _9151;\n    float _9165;\n    for (int i = 0; i < _8894; i++)\n    {\n        if (_8891)\n        {\n            int param_8 = (_8885 + 1) + (i / 4);\n            _8981 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8981 = _8866;\n        }\n        vec4 brick = _8887;\n        if (_8891)\n        {\n            int param_9 = _8852 + _8981;\n            brick = fa_light_texel(param_9);\n        }\n        int _9014 = int(brick.x + 0.5);\n        int _9017 = _9014 & 15;\n        float _9021 = float(1 << _9017);\n        bool _9024 = !_8891;\n        bool _9030;\n        if (_9024)\n        {\n            _9030 = (_9014 & 16) != 0;\n        }\n        else\n        {\n            _9030 = _9024;\n        }\n        bool _9034 = (_9014 & 32) != 0;\n        vec3 spot = _8845;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8891)\n        {\n            vec3 _9043 = spot;\n            vec3 _9052 = clamp(_9043, brick.yzw, brick.yzw + vec3(3.0 * _9021));\n            float _9059 = 1.0 - (length(_9043 - _9052) / _9021);\n            within = _9059;\n            spot = _9052;\n            if (!(_9059 > 0.0))\n            {\n                continue;\n            }\n            float _9069 = 1.0 - within;\n            pull = within / max(_9069 * _9069, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8837 * _9021;\n            info.x = float(_9017);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _9096 = (spot - brick.yzw) / vec3(_9021);\n        vec3 _9099 = floor(_9096);\n        vec3 _9101 = clamp(_9099, vec3(0.0), vec3(2.0));\n        vec3 _9106 = clamp(_9096 - _9101, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _8969; k++)\n        {\n            float _9124 = float(k & 1);\n            float _9128 = float((k >> 1) & 1);\n            float _9132 = float((k >> 2) & 1);\n            if (_9124 > 0.5)\n            {\n                _9138 = _9106.x;\n            }\n            else\n            {\n                _9138 = 1.0 - _9106.x;\n            }\n            if (_9128 > 0.5)\n            {\n                _9151 = _9106.y;\n            }\n            else\n            {\n                _9151 = 1.0 - _9106.y;\n            }\n            if (_9132 > 0.5)\n            {\n                _9165 = _9106.z;\n            }\n            else\n            {\n                _9165 = 1.0 - _9106.z;\n            }\n            float w = (_9138 * _9151) * _9165;\n            vec3 _9179 = _9101 + vec3(_9124, _9128, _9132);\n            int _9192 = int(((_9179.x + (4.0 * _9179.y)) + (16.0 * _9179.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8852 + _8981) + 1) + (_9192 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9212 = int(blocks[_9192 & 3]);\n            if (_9212 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9212 < 0))\n            {\n                continue;\n            }\n            vec2 _9240 = vec2(float(_9212 % 102) * 10.0, 1024.0 + (float(_9212 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_9034)\n            {\n                vec2 param_11 = _9240 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _9266 = ((_8881 - (brick.yzw + (_9179 * _9021))) * _8837) - moved;\n            float _9269 = length(_9266);\n            if (_9269 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _9278 = _9266 / vec3(_9269);\n                float _9285 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9278, n)) * 0.5);\n                w *= (_9285 * _9285);\n                if (!_9030)\n                {\n                    vec3 param_12 = _9278;\n                    vec2 param_13 = (_9240 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _9307 = fa_gi_fetch(param_13);\n                    float _9314 = min(_9269 / _8833.y, 1.0);\n                    float _9317 = _9307.x;\n                    if (_9314 > _9317)\n                    {\n                        float _9330 = max(_9307.y - (_9317 * _9317), 0.0);\n                        float _9335 = _9314 - _9317;\n                        float _9344 = _9330 / max(_9330 + (_9335 * _9335), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9344 * _9344) * _9344);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _9240 + vec2(0.5, 10.5);\n            vec4 _9365 = fa_gi_fetch(param_14);\n            vec2 param_15 = _9240 + vec2(1.5, 10.5);\n            vec4 _9371 = fa_gi_fetch(param_15);\n            vec2 param_16 = _9240 + vec2(2.5, 10.5);\n            vec4 _9377 = fa_gi_fetch(param_16);\n            vec2 param_17 = _9240 + vec2(3.5, 10.5);\n            vec4 _9383 = fa_gi_fetch(param_17);\n            vec2 param_18 = _9240 + vec2(4.5, 10.5);\n            vec4 _9389 = fa_gi_fetch(param_18);\n            vec2 param_19 = _9240 + vec2(5.5, 10.5);\n            vec4 _9396 = fa_gi_fetch(param_19);\n            vec2 param_20 = _9240 + vec2(6.5, 10.5);\n            here += ((((((((((_9365.xyz * 0.2820948064327239990234375) + (vec3(_9365.w, _9371.xy) * _8908)) + (vec3(_9371.zw, _9377.x) * _8912)) + (_9377.yzw * _8916)) + (_9383.xyz * _8923)) + (vec3(_9383.w, _9389.xy) * _8930)) + (vec3(_9389.zw, _9396.x) * _8939)) + (_9396.yzw * _8946)) + (fa_gi_fetch(param_20).xyz * _8959)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9489 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9489 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9489 / total));\n        weights += _9489;\n        if (_9024 || (_9489 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9099, vec3(1.0)), 2.0);\n        }\n        if (_8891 && (_9489 > strongest))\n        {\n            strongest = _9489;\n            spacing = _8837 * _9021;\n            info.x = float(_9017);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _8833.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _9563 = !moving;\n    bool _9570;\n    if (_9563)\n    {\n        _9570 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9570 = _9563;\n    }\n    if (_9570)\n    {\n        return;\n    }\n    vec4 _9575 = slot;\n    float _9577 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9575;\n    spacing = _9577;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _9586 = left * layer.w;\n    bool _9589 = !(left > 0.001000000047497451305389404296875);\n    bool _9596;\n    if (!_9589)\n    {\n        _9596 = !(_9586 > 0.0);\n    }\n    else\n    {\n        _9596 = _9589;\n    }\n    if (_9596)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9586);\n    left -= _9586;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _9614 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _9619 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _9619) && (i < 8); i++)\n    {\n        int param = _9614;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _9662 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _9662;\n        if (!(_9662.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9619 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_param_color(vec3 c)\n{\n    vec3 _579 = max(c, vec3(0.0));\n    vec3 _599 = mix(pow((_579 + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), _579 * vec3(0.077399380505084991455078125), step(_579, vec3(0.040449999272823333740234375)));\n    bvec3 _615 = bvec3(fa_mesh_fs_params[55].z > 0.5);\n    return vec3(_615.x ? _599.x : c.x, _615.y ? _599.y : c.y, _615.z ? _599.z : c.z);\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6088;\n    if (fa_lm.z > 0.5)\n    {\n        _6088 = 0.0;\n    }\n    else\n    {\n        _6088 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6104 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_6088 >= 1.0) && (!_6104))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _6119 = fa_light_texel(param_1);\n    bool _6134;\n    if (_6104)\n    {\n        _6134 = (int(_6119.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6134 = _6104;\n    }\n    if (_6134)\n    {\n        return 0.0;\n    }\n    bool _6139 = _6088 < 1.0;\n    bool _6145;\n    if (_6139)\n    {\n        _6145 = _6119.w > 0.5;\n    }\n    else\n    {\n        _6145 = _6139;\n    }\n    return _6145 ? _6088 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _898 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _911 = (c - (ru * hx)) - p;\n        vec3 _917 = ru * (2.0 * hx);\n        float _923 = max(dot(_917, _917), 9.9999999392252902907785028219223e-09);\n        float _927 = dot(_911, _917);\n        float t = clamp((-_927) / _923, 0.0, 1.0);\n        if (_898)\n        {\n            float _942 = dot(r, _917);\n            float _948 = _923 - (_942 * _942);\n            if (abs(_948) > (9.9999997473787516355514526367188e-06 * _923))\n            {\n                t = clamp(((dot(r, _911) * _942) - _927) / _948, 0.0, 1.0);\n            }\n        }\n        return (p + _911) + (_917 * t);\n    }\n    vec3 q = p;\n    float _980 = dot(r, axis);\n    bool _988;\n    if (_898)\n    {\n        _988 = abs(_980) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _988 = _898;\n    }\n    if (_988)\n    {\n        float _998 = dot(c - p, axis) / _980;\n        if (_998 > 0.0)\n        {\n            q = p + (r * _998);\n        }\n    }\n    vec3 _1011 = q - c;\n    vec2 xy = vec2(dot(_1011, ru), dot(_1011, uu));\n    if (shape > 0.5)\n    {\n        float _1026 = length(xy);\n        if (_1026 > hx)\n        {\n            xy *= (hx / _1026);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _818 = dot(d, right);\n    float _822 = dot(d, up);\n    float _833;\n    if (((_818 * _818) + (_822 * _822)) > 1.0000000133514319600180897396058e-10)\n    {\n        _833 = atan(_822, _818) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _833 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_833 - floor(_833)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _621 = abs(d);\n    float _623 = _621.x;\n    float _625 = _621.y;\n    bool _626 = _623 >= _625;\n    bool _634;\n    if (_626)\n    {\n        _634 = _623 >= _621.z;\n    }\n    else\n    {\n        _634 = _626;\n    }\n    int _635;\n    if (_634)\n    {\n        _635 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _648;\n        if (_625 >= _621.z)\n        {\n            _648 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _648 = (d.z > 0.0) ? 4 : 5;\n        }\n        _635 = _648;\n    }\n    return _635;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1064 = fa_light_base(param);\n    bool _1068 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1064;\n    vec4 _1072 = fa_light_texel(param_1);\n    int param_2 = _1064 + 1;\n    vec4 _1077 = fa_light_texel(param_2);\n    float _1080 = _1077.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1090 = _1068 && (_1080 > 2.5);\n    fa_light_is_area = _1090;\n    bool _1092 = _1080 < 0.5;\n    vec3 l;\n    if (_1092)\n    {\n        l = normalize(_1072.xyz);\n        if (_1068)\n        {\n            int param_3 = _1064 + 6;\n            vec4 _1106 = fa_light_texel(param_3);\n            if (_1106.z > 0.5)\n            {\n                int param_4 = _1064 + 4;\n                vec4 _1116 = fa_light_texel(param_4);\n                int param_5 = _1064 + 5;\n                vec4 _1121 = fa_light_texel(param_5);\n                vec2 param_6 = _1106.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1116.xyz) * _1116.w, (-dot(world_pos, _1121.xyz)) * _1121.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1151 = _1072.xyz;\n        vec3 _1153 = _1151 - world_pos;\n        vec3 to_light = _1153;\n        float _1156 = length(_1153);\n        float reach = _1156;\n        bool front = true;\n        if (_1090)\n        {\n            int param_8 = _1064 + 7;\n            reach = max(_1156 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1064 + 4;\n            vec4 _1180 = fa_light_texel(param_9);\n            int param_10 = _1064 + 5;\n            vec4 _1185 = fa_light_texel(param_10);\n            int param_11 = _1064 + 6;\n            vec4 _1190 = fa_light_texel(param_11);\n            float _1191 = _1190.w;\n            int param_12 = _1064 + 2;\n            vec3 _1198 = normalize(fa_light_texel(param_12).xyz);\n            bool _1200 = _1191 > 1.5;\n            bool _1208;\n            if (!_1200)\n            {\n                _1208 = dot(_1198, to_light) < 0.0;\n            }\n            else\n            {\n                _1208 = _1200;\n            }\n            front = _1208;\n            vec3 r = vec3(0.0);\n            bool _1214 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1225;\n            if (_1214)\n            {\n                _1225 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1225 = _1214;\n            }\n            vec4 _1226;\n            if (_1225)\n            {\n                _1226 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1226 = fa_mesh_fs_params[0];\n            }\n            vec3 _1239 = _1226.xyz - world_pos;\n            bool _1243 = dot(n, n) > 0.5;\n            bool _1251;\n            if (_1243)\n            {\n                _1251 = dot(_1239, _1239) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1251 = _1243;\n            }\n            if (_1251)\n            {\n                r = reflect(-normalize(_1239), normalize(n));\n            }\n            vec3 param_13 = _1151;\n            vec3 param_14 = _1198;\n            vec3 param_15 = _1180.xyz;\n            vec3 param_16 = _1185.xyz;\n            float param_17 = _1180.w;\n            float param_18 = _1185.w;\n            float param_19 = _1191;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1287 = length(to_light);\n        dist = _1287;\n        l = to_light / vec3(max(_1287, 9.9999997473787516355514526367188e-05));\n        float _1301 = reach / max(_1072.w, 0.001000000047497451305389404296875);\n        float _1307 = clamp(1.0 - (_1301 * _1301), 0.0, 1.0);\n        float _1309;\n        if (front)\n        {\n            _1309 = _1307 * _1307;\n        }\n        else\n        {\n            _1309 = 0.0;\n        }\n        atten = _1309;\n        bool _1320 = _1080 < 2.5;\n        if ((_1080 > 1.5) && _1320)\n        {\n            int param_22 = _1064 + 2;\n            vec4 _1328 = fa_light_texel(param_22);\n            float _1338 = _1328.w;\n            int param_23 = _1064 + 3;\n            vec4 _1343 = fa_light_texel(param_23);\n            float _1344 = _1343.x;\n            float cos_inner = _1344;\n            if (_1344 > 1.5)\n            {\n                cos_inner = mix(_1338, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1338, cos_inner, dot(-l, normalize(_1328.xyz)));\n        }\n        if (_1068 && (_1080 < 1.5))\n        {\n            int param_24 = _1064 + 6;\n            vec4 _1368 = fa_light_texel(param_24);\n            if (_1368.z > 0.5)\n            {\n                vec3 _1376 = -to_light;\n                int param_25 = _1064 + 4;\n                int param_26 = _1064 + 5;\n                vec3 _1390 = fa_light_texel(param_25).xyz;\n                vec3 _1394 = fa_light_texel(param_26).xyz;\n                vec3 _1403 = vec3(dot(_1376, _1390), dot(_1376, _1394), dot(_1376, cross(_1390, _1394)));\n                vec3 param_27 = _1403;\n                int _1407 = fa_cube_face(param_27);\n                int param_28 = _1407;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1434 = vec2(dot(_1403, cross(param_29, param_30)), dot(_1403, param_30)) / vec2(max(dot(_1403, param_29), 9.9999997473787516355514526367188e-05));\n                int _1438 = _1407 / 3;\n                vec2 param_31 = _1368.xy + (vec2(float(_1407 - (_1438 * 3)), float(_1438)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1434.x), 0.5 - (0.5 * _1434.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1064 + 7;\n            vec4 _1468 = fa_light_texel(param_33);\n            if (_1468.z > 0.5)\n            {\n                int param_34 = _1064 + 2;\n                int param_35 = _1064 + 4;\n                int param_36 = _1064 + 5;\n                vec2 param_37 = _1468.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1068 && _1320)\n            {\n                int param_42 = _1064 + 6;\n                vec4 _1515 = fa_light_texel(param_42);\n                int param_43 = _1064 + 7;\n                vec4 _1520 = fa_light_texel(param_43);\n                bool _1523 = _1515.z > 0.5;\n                bool _1530;\n                if (!_1523)\n                {\n                    _1530 = _1520.z > 0.5;\n                }\n                else\n                {\n                    _1530 = _1523;\n                }\n                if (_1530)\n                {\n                    int param_44 = _1064 + 2;\n                    vec4 _1537 = fa_light_texel(param_44);\n                    vec3 _1541 = normalize(_1537.xyz);\n                    int param_45 = _1064 + 4;\n                    vec4 _1546 = fa_light_texel(param_45);\n                    int param_46 = _1064 + 5;\n                    vec4 _1551 = fa_light_texel(param_46);\n                    if (_1523)\n                    {\n                        vec3 _1559 = -to_light;\n                        float _1566 = _1537.w;\n                        float _1582 = 0.5 / max(dot(_1559, _1541) * (sqrt(max(1.0 - (_1566 * _1566), 0.0)) / max(_1566, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1515.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1559, _1546.xyz) * _1582), 0.5 - (dot(_1559, _1551.xyz) * _1582));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1520.z > 0.5)\n                    {\n                        vec2 param_49 = _1520.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1541;\n                        vec3 param_52 = _1546.xyz;\n                        vec3 param_53 = _1551.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11453 = _1077.xyz * atten;\n    if (_1068)\n    {\n        _11453 *= fa_light_tint;\n    }\n    int _1651;\n    if (_1092)\n    {\n        _1651 = 0;\n    }\n    else\n    {\n        _1651 = ((_1080 > 1.5) && (_1080 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11453, atten, 1.0, dist, _1651);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _6215 = n < 0;\n    bool _6222;\n    if (!_6215)\n    {\n        _6222 = n >= fa_light_count();\n    }\n    else\n    {\n        _6222 = _6215;\n    }\n    if (_6222)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6230 = fa_cl_light(param);\n    int param_1 = _6230;\n    float _6234 = fa_baked_keep(param_1);\n    if (_6234 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6230;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _6250 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_6250.direction, _6250.color * _6234, _6250.attenuation * _6234, _6250.shadow, _6250._distance, _6250.type);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5038 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5045 = texelFetch(fa_screen_tex_fa_shadow_smp, _5038, 0);\n    bool _5048 = _5045.w > 0.5;\n    bool _5058;\n    if (_5048)\n    {\n        _5058 = abs(d - _5045.x) <= tol;\n    }\n    else\n    {\n        _5058 = _5048;\n    }\n    if (_5058)\n    {\n        best = min(best, mod(floor(_5045.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5038;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3235 = int(face.y + 0.5);\n    int _3246 = 32 >> _3235;\n    int _3249 = 32 >> ((want < _3235) ? _3235 : want);\n    int n = _3249;\n    vec2 _3261 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3273 = ivec2(clamp(floor(_3261 * float(_3249)), vec2(0.0), vec2(float(_3249 - 1))));\n    ivec2 page = _3273;\n    int _3291 = (((((_3246 * _3246) - (_3249 * _3249)) * 4) / 3) + (_3273.y * _3249)) + _3273.x;\n    int param = int(face.x + 0.5) + (_3291 >> 2);\n    vec4 _3301 = fa_light_texel(param);\n    int _3304 = _3291 & 3;\n    float _3308;\n    if (_3304 == 0)\n    {\n        _3308 = _3301.x;\n    }\n    else\n    {\n        float _3316;\n        if (_3304 == 1)\n        {\n            _3316 = _3301.y;\n        }\n        else\n        {\n            float _3324;\n            if (_3304 == 2)\n            {\n                _3324 = _3301.z;\n            }\n            else\n            {\n                _3324 = _3301.w;\n            }\n            _3316 = _3324;\n        }\n        _3308 = _3316;\n    }\n    if (_3308 < 0.5)\n    {\n        return -1;\n    }\n    int _3343 = int(_3308 + 0.5);\n    int _3347 = (_3343 >> 14) & 15;\n    int _3349 = 32 >> _3347;\n    n = _3349;\n    float _3352 = float(_3349);\n    page = ivec2(clamp(floor(_3261 * _3352), vec2(0.0), vec2(float(_3349 - 1))));\n    int _3364 = (_3343 & 16383) - 1;\n    int _3369 = int(fa_shadows[44].w + 0.5);\n    float _3380 = ((2.0 * face.z) * q.z) / (_3352 * 128.0);\n    float _3385;\n    if (biases.y > 0.0)\n    {\n        _3385 = biases.y;\n    }\n    else\n    {\n        _3385 = 1.5 * _3380;\n    }\n    vec3 _3399 = q + (dq * _3385);\n    float _3407 = _3399.z;\n    int _3427 = _3364 / _3369;\n    vec2 _3437 = vec2(float(_3364 - (_3427 * _3369)), float(_3427)) * 136.0;\n    uv = ((_3437 + vec2(4.0)) + clamp(((((_3399.xy / vec2((2.0 * face.z) * max(_3407, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3437 + vec2(0.5)) / fa_shadows[46].xy, (_3437 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3467;\n    if (biases.x > 0.0)\n    {\n        _3467 = biases.x;\n    }\n    else\n    {\n        _3467 = 1.5 * _3380;\n    }\n    z = vec4(_3407 - (_3467 * (1.0 + (0.5 * biases.z))), _3380, (_3380 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3343 >> 18);\n    return _3347;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2447 = fa_shadow_depth(param, param_1);\n    float _2451;\n    if (conv.x < 0.5)\n    {\n        _2451 = _2447;\n    }\n    else\n    {\n        _2451 = (conv.y * conv.z) / (conv.z - (_2447 * (conv.z - conv.y)));\n    }\n    return _2451;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2349;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2349 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2349 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2349, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2497 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2503 = vec2(cos(_2497), sin(_2497));\n    vec2 dir = _2503;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2512;\n        if (k < 0.0)\n        {\n            _2512 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2512 = k;\n        }\n        float _2535 = clamp((_2512 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2553 = sqrt((float(i) + 0.5) * 0.0625) * _2535;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2553));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2567 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2567 < (zr - (_2553 * plane)))\n            {\n                sum += _2567;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2595 = sum / cnt;\n        float _2605;\n        if (k < 0.0)\n        {\n            _2605 = (-k) / max(_2595, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2605 = k;\n        }\n        fa_shadow_want = ((max(zr - _2595, 0.0) * unit) * _2605) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2503;\n    }\n    float lit = 0.0;\n    int _2639 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2639; i_1++)\n    {\n        float _2658 = sqrt((float(i_1) + 0.5) / float(_2639)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2658));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2658 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2639);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3501 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3508;\n    if (!_3501)\n    {\n        _3508 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3508 = _3501;\n    }\n    if (_3508)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3521 = fa_light_texel(param);\n    float _3522 = _3521.x;\n    if (_3522 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3531 = int(_3522 + 0.5);\n    int param_1 = _3531;\n    vec4 _3535 = fa_light_texel(param_1);\n    int param_2 = _3531 + 1;\n    vec4 _3540 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3543 = _3535.y;\n    if (_3543 > 0.0)\n    {\n        float _3560 = 1.0 - smoothstep(0.75 * _3543, _3543, length(world - fa_shadows[27].xyz));\n        fade = _3560;\n        if (_3560 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3568 = _3535.x;\n    bool _3569 = _3568 > 2.5;\n    int face = 0;\n    bool _3573 = _3568 > 3.5;\n    bool _3585;\n    if (!_3573)\n    {\n        bool _3578 = !_3569;\n        bool _3584;\n        if (_3578)\n        {\n            _3584 = _3568 > 1.5;\n        }\n        else\n        {\n            _3584 = _3578;\n        }\n        _3585 = _3584;\n    }\n    else\n    {\n        _3585 = _3573;\n    }\n    if (_3585)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3599 = clamp(dot(n, l), 0.0, 1.0);\n    float _3605 = sqrt(1.0 - (_3599 * _3599));\n    int _3610 = int(_3535.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3569)\n    {\n        int param_4 = _3531 + 2;\n        vec4 _3629 = fa_light_texel(param_4);\n        int param_5 = (_3531 + 3) + face;\n        vec4 _3636 = fa_light_texel(param_5);\n        if (_3636.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3647 = world - lpos;\n        vec3 axis;\n        if (_3573)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3647;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3605;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3531 + 4;\n            vec3 _3677 = fa_light_texel(param_12).xyz;\n            int param_13 = _3531 + 5;\n            vec3 _3683 = fa_light_texel(param_13).xyz;\n            int param_14 = _3531 + 6;\n            vec3 _3689 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3647, _3677), dot(_3647, _3683), dot(_3647, _3689));\n            vec3 _3709 = vec3(dot(n, _3677), dot(n, _3683), dot(n, _3689));\n            axis = _3709;\n            dq = _3709 * _3605;\n        }\n        planes = _3629.xy;\n        bool _3719 = q.z < _3629.x;\n        bool _3728;\n        if (!_3719)\n        {\n            _3728 = q.z > planes.y;\n        }\n        else\n        {\n            _3728 = _3719;\n        }\n        bool _3741;\n        if (!_3728)\n        {\n            _3741 = abs(q.x) > (_3629.w * q.z);\n        }\n        else\n        {\n            _3741 = _3728;\n        }\n        bool _3754;\n        if (!_3741)\n        {\n            _3754 = abs(q.y) > (_3629.w * q.z);\n        }\n        else\n        {\n            _3754 = _3741;\n        }\n        if (_3754)\n        {\n            return 1.0;\n        }\n        float _3761 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3540.xy, min(sqrt(1.0 - (_3761 * _3761)) / max(abs(dot(n, _3647)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3636.xy, _3629.w, 0.0);\n        int _3834 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3629.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3540.z)), int(_3636.z + 0.5), 5);\n        own = _3834;\n        bool _3839 = (_3610 == 2) && (_3834 < 5);\n        wide = _3839;\n        tries = _3839 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3848 = (_3531 + 2) + (face * 6);\n        int param_15 = _3848;\n        int param_16 = _3848 + 1;\n        int param_17 = _3848 + 3;\n        vec4 _3862 = fa_light_texel(param_17);\n        int param_18 = _3848 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3848 + 5;\n        vec4 _3871 = fa_light_texel(param_19);\n        float _3883 = _3871.x * max(dot(_3862, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3900 = clamp(dot(n, _3862.xyz), -1.0, 1.0);\n        float _3919 = min(sqrt(1.0 - (_3900 * _3900)) / max(abs(dot(n, world - lpos)) / max(dot(_3862, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3922 = _3540.y;\n        float _3924;\n        if (_3922 > 0.0)\n        {\n            _3924 = _3922;\n        }\n        else\n        {\n            _3924 = 1.5 * _3883;\n        }\n        vec4 _3944 = vec4(world + (n * (_3924 * _3605)), 1.0);\n        float _3948 = dot(_3862, _3944);\n        if (_3948 < _3871.y)\n        {\n            return 1.0;\n        }\n        vec2 _3965 = vec2(dot(fa_light_texel(param_15), _3944), dot(fa_light_texel(param_16), _3944)) / vec2(_3948);\n        uv = _3965;\n        bool _3970 = _3965.x < rect.x;\n        bool _3979;\n        if (!_3970)\n        {\n            _3979 = uv.x > rect.z;\n        }\n        else\n        {\n            _3979 = _3970;\n        }\n        bool _3988;\n        if (!_3979)\n        {\n            _3988 = uv.y < rect.y;\n        }\n        else\n        {\n            _3988 = _3979;\n        }\n        bool _3997;\n        if (!_3988)\n        {\n            _3997 = uv.y > rect.w;\n        }\n        else\n        {\n            _3997 = _3988;\n        }\n        if (_3997)\n        {\n            return 1.0;\n        }\n        float _4003 = _3540.x;\n        float _4005;\n        if (_4003 > 0.0)\n        {\n            _4005 = _4003;\n        }\n        else\n        {\n            _4005 = 1.5 * _3883;\n        }\n        z = vec4(_3948 - (_4005 * (1.0 + (0.5 * _3919))), _3883, (_3883 * min(_3919, 3.0)) * 0.5, 0.0);\n        planes = _3871.yz;\n    }\n    float s = -1.0;\n    int _4045;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4077;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3569)\n        {\n            if (wide)\n            {\n                _4045 = min((own + 2), 5);\n            }\n            else\n            {\n                _4045 = own;\n            }\n            int param_20 = _4045;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4066 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4066;\n            if (_4066 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4077 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4077 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3610;\n        float param_37 = _3535.w;\n        float param_38 = _4077;\n        float _4120 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4120 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4120;\n        if (_3569)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4140;\n    if (s < 0.0)\n    {\n        _4140 = 1.0;\n    }\n    else\n    {\n        _4140 = mix(1.0, s, fade);\n    }\n    return _4140;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5078 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5084;\n    if (_5078)\n    {\n        _5084 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5084 = _5078;\n    }\n    bool _5090;\n    if (_5084)\n    {\n        _5090 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5090 = _5084;\n    }\n    if (_5090)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5102 = fa_light_texel(param);\n        float _5103 = _5102.z;\n        if (_5103 > 0.5)\n        {\n            traced = true;\n            float _5116 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5121 = fa_rt_slope;\n            float _5122 = ((0.00200000009499490261077880859375 * _5116) + 0.00999999977648258209228515625) + _5121;\n            vec4 _5128 = vec4(world, 1.0);\n            float _5133 = dot(fa_mesh_fs_params[28], _5128);\n            if (_5133 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5150 = vec2(dot(fa_mesh_fs_params[26], _5128), dot(fa_mesh_fs_params[27], _5128)) / vec2(_5133);\n                float _5155 = (_5150.x * 0.5) + 0.5;\n                float _5159;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5159 = (_5150.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5159 = 0.5 - (_5150.y * 0.5);\n                }\n                bool _5175 = _5155 >= 0.0;\n                bool _5181;\n                if (_5175)\n                {\n                    _5181 = _5155 < 1.0;\n                }\n                else\n                {\n                    _5181 = _5175;\n                }\n                bool _5187;\n                if (_5181)\n                {\n                    _5187 = _5159 >= 0.0;\n                }\n                else\n                {\n                    _5187 = _5181;\n                }\n                bool _5193;\n                if (_5187)\n                {\n                    _5193 = _5159 < 1.0;\n                }\n                else\n                {\n                    _5193 = _5187;\n                }\n                if (_5193)\n                {\n                    ivec2 _5200 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5211 = clamp(ivec2(vec2(_5155, _5159) * fa_mesh_fs_params[24].zw), ivec2(0), _5200 - ivec2(1));\n                    bool _5214 = _5103 < 1.5;\n                    float _5215;\n                    if (_5214)\n                    {\n                        _5215 = 1.0;\n                    }\n                    else\n                    {\n                        _5215 = (_5103 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5229 = texelFetch(fa_screen_tex_fa_shadow_smp, _5211, 0);\n                    bool _5232 = _5229.w > 0.5;\n                    bool _5242;\n                    if (_5232)\n                    {\n                        _5242 = abs(_5116 - _5229.x) <= _5122;\n                    }\n                    else\n                    {\n                        _5242 = _5232;\n                    }\n                    if (_5242)\n                    {\n                        best = mod(floor(_5229.z / _5215), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5211;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5211 + ivec2(-1);\n                        ivec2 param_2 = _5200;\n                        float param_3 = _5116;\n                        float param_4 = _5122;\n                        float param_5 = _5215;\n                        float param_6 = best;\n                        float _5267 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5267;\n                        ivec2 param_7 = _5211 + ivec2(0, -1);\n                        ivec2 param_8 = _5200;\n                        float param_9 = _5116;\n                        float param_10 = _5122;\n                        float param_11 = _5215;\n                        float param_12 = _5267;\n                        float _5282 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5282;\n                        ivec2 param_13 = _5211 + ivec2(1, -1);\n                        ivec2 param_14 = _5200;\n                        float param_15 = _5116;\n                        float param_16 = _5122;\n                        float param_17 = _5215;\n                        float param_18 = _5282;\n                        float _5297 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5297;\n                        ivec2 param_19 = _5211 + ivec2(-1, 0);\n                        ivec2 param_20 = _5200;\n                        float param_21 = _5116;\n                        float param_22 = _5122;\n                        float param_23 = _5215;\n                        float param_24 = _5297;\n                        float _5312 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5312;\n                        ivec2 param_25 = _5211 + ivec2(1, 0);\n                        ivec2 param_26 = _5200;\n                        float param_27 = _5116;\n                        float param_28 = _5122;\n                        float param_29 = _5215;\n                        float param_30 = _5312;\n                        float _5327 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5327;\n                        ivec2 param_31 = _5211 + ivec2(-1, 1);\n                        ivec2 param_32 = _5200;\n                        float param_33 = _5116;\n                        float param_34 = _5122;\n                        float param_35 = _5215;\n                        float param_36 = _5327;\n                        float _5342 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5342;\n                        ivec2 param_37 = _5211 + ivec2(0, 1);\n                        ivec2 param_38 = _5200;\n                        float param_39 = _5116;\n                        float param_40 = _5122;\n                        float param_41 = _5215;\n                        float param_42 = _5342;\n                        float _5357 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5357;\n                        ivec2 param_43 = _5211 + ivec2(1);\n                        ivec2 param_44 = _5200;\n                        float param_45 = _5116;\n                        float param_46 = _5122;\n                        float param_47 = _5215;\n                        float param_48 = _5357;\n                        float _5372 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5372;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5391 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5200.x, 0), 0);\n                        float _5395;\n                        if (_5214)\n                        {\n                            _5395 = _5391.y;\n                        }\n                        else\n                        {\n                            float _5403;\n                            if (_5103 < 2.5)\n                            {\n                                _5403 = _5391.z;\n                            }\n                            else\n                            {\n                                _5403 = _5391.w;\n                            }\n                            _5395 = _5403;\n                        }\n                        if (_5395 < 16777214.0)\n                        {\n                            float param_49 = _5395;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5422 = !traced;\n    bool _5429;\n    if (!_5422)\n    {\n        _5429 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5429 = _5422;\n    }\n    if (_5429)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5442 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5442;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2388;\n    if (i == 0)\n    {\n        _2388 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2406;\n        if (i == 1)\n        {\n            _2406 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2414;\n            if (i == 2)\n            {\n                _2414 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2414 = fa_shadows[24].w;\n            }\n            _2406 = _2414;\n        }\n        _2388 = _2406;\n    }\n    return _2388;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2704 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2709 = clamp(dot(n, l), 0.0, 1.0);\n    float _2715 = sqrt(1.0 - (_2709 * _2709));\n    float _2723 = min(_2715 / max(_2709, 0.20000000298023223876953125), 4.0);\n    float _2728;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2728 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2728 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2753 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2728 * _2715)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2753.xy;\n    z = vec4(0.0);\n    float _2761 = _2753.x;\n    bool _2764 = _2761 < rect.x;\n    bool _2773;\n    if (!_2764)\n    {\n        _2773 = _2761 > rect.z;\n    }\n    else\n    {\n        _2773 = _2764;\n    }\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2753.y < rect.y;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    bool _2791;\n    if (!_2782)\n    {\n        _2791 = _2753.y > rect.w;\n    }\n    else\n    {\n        _2791 = _2782;\n    }\n    bool _2798;\n    if (!_2791)\n    {\n        _2798 = _2753.z > 1.0;\n    }\n    else\n    {\n        _2798 = _2791;\n    }\n    if (_2798)\n    {\n        return false;\n    }\n    float _2807;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2807 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2807 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2753.z - ((_2807 * (1.0 + (0.5 * _2723))) / _2704), fa_shadows[ci * 1 + 20].x, _2704, ((fa_shadows[ci * 1 + 20].x * min(_2723, 3.0)) * 0.5) / _2704);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2857 = fa_vsm_texel(param);\n    int _2860 = entry & 3;\n    float _2863;\n    if (_2860 == 0)\n    {\n        _2863 = _2857.x;\n    }\n    else\n    {\n        float _2871;\n        if (_2860 == 1)\n        {\n            _2871 = _2857.y;\n        }\n        else\n        {\n            float _2879;\n            if (_2860 == 2)\n            {\n                _2879 = _2857.z;\n            }\n            else\n            {\n                _2879 = _2857.w;\n            }\n            _2871 = _2879;\n        }\n        _2863 = _2871;\n    }\n    return _2863;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2906 = 0.125 * exp2(float(level));\n    float _2912 = exp2(float(got - level));\n    float _2935 = _2906 * _2912;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2906)) + vec2(0.5))) / vec2(_2912)) * _2935), _2935, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2954 = 0.125 * exp2(float(level));\n    vec2 _2963 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2954));\n    float _2965 = _2963.x;\n    bool _2966 = _2965 < 0.0;\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2963.y < 0.0;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    bool _2980;\n    if (!_2973)\n    {\n        _2980 = _2965 >= 64.0;\n    }\n    else\n    {\n        _2980 = _2973;\n    }\n    bool _2987;\n    if (!_2980)\n    {\n        _2987 = _2963.y >= 64.0;\n    }\n    else\n    {\n        _2987 = _2980;\n    }\n    if (_2987)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3003 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2963)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3003.y * 64) + _3003.x;\n    float _3015 = fa_vsm_entry(param, param_1);\n    if (_3015 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3027 = (int(_3015 + 0.5) >> 14) & 15;\n    if (_3027 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3027;\n        vec2 param_4 = _2963;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3015);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2963 * _2954), _2954, _3015);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3064 = int(found.w + 0.5);\n    int _3072 = (_3064 & 16383) - 1;\n    int _3078 = int(fa_shadows[44].w + 0.5);\n    float _3082 = found.z * 0.0078125;\n    float _3087;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3087 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3087 = found.z * 0.01171875;\n    }\n    float _3100 = _3087 * b.z;\n    int _3126 = _3072 / _3078;\n    vec2 _3137 = vec2(float(_3072 - (_3126 * _3078)), float(_3126)) * 136.0;\n    uv = ((_3137 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3100)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3137 + vec2(0.5)) / fa_shadows[46].xy, (_3137 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3171 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3176;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3176 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3176 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3100)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3176 * (1.0 + (0.5 * b.w))) / _3171), _3082, _3171, ((_3082 * min(b.w, 3.0)) * 0.5) / _3171);\n    fa_vsm_fresh = float(_3064 >> 18);\n    return (_3064 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4160 = int(fa_shadows[25].x + 0.5);\n    if (_4160 < 1)\n    {\n        return 1.0;\n    }\n    bool _4169 = fa_shadows[29].y > 0.5;\n    float _4179 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4182;\n    if (_4169)\n    {\n        _4182 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4160 - 1;\n        _4182 = fa_shadow_split_at(param);\n    }\n    if (_4179 > _4182)\n    {\n        return 1.0;\n    }\n    int _4204 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4169)\n    {\n        int _4221 = int(fa_shadows[45].w + 0.5);\n        float _4236 = log2(max(((fa_shadows[45].x * _4179) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4241 = clamp(int(floor(_4236)), 0, _4221);\n        own = _4241;\n        if (((fa_shadows[25].y > 0.0) && (_4236 > 0.0)) && (_4241 < _4221))\n        {\n            t = clamp((fract(_4236) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4266 = (_4204 == 2) && (own < _4221);\n        wide = _4266;\n        int _4268;\n        if (_4266)\n        {\n            _4268 = min((own + 2), _4221);\n        }\n        else\n        {\n            _4268 = own;\n        }\n        m = _4268;\n        end = _4221 + 1;\n        tries = _4221 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4284 = _4160 > 1;\n        bool _4291;\n        if (_4284)\n        {\n            _4291 = _4179 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4291 = _4284;\n        }\n        if (_4291)\n        {\n            m = 1;\n        }\n        bool _4295 = _4160 > 2;\n        bool _4302;\n        if (_4295)\n        {\n            _4302 = _4179 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4302 = _4295;\n        }\n        if (_4302)\n        {\n            m = 2;\n        }\n        bool _4306 = _4160 > 3;\n        bool _4313;\n        if (_4306)\n        {\n            _4313 = _4179 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4313 = _4306;\n        }\n        if (_4313)\n        {\n            m = 3;\n        }\n        int _4317 = min(_4160, 4);\n        end = _4317;\n        tries = _4317;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4169)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4353 = clamp(dot(n, l), 0.0, 1.0);\n        float _4359 = sqrt(1.0 - (_4353 * _4353));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4359, min(_4359 / max(_4353, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4452;\n    int _4523;\n    float _4551;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4169)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4406 = fa_vsm_page_at(param_1, param_2);\n            float _4408 = _4406.w;\n            bool _4409 = _4408 >= 0.0;\n            has = _4409;\n            none = (_4408 > (-1.5)) && (!_4409);\n            if (_4409)\n            {\n                vec4 param_3 = _4406;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4429 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4429;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4445 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4445;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4452 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4452 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4204;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4452;\n            float _4494 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4494;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4523 = end;\n            }\n            else\n            {\n                _4523 = m + 1;\n            }\n            m = _4523;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4169)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4551 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4551 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4570 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4551, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4179 - (fa_shadow_split_at(param_29) - _4570)) / _4570, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4169)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4169)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4619 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4179 - (fa_shadows[24].x - _4619)) / _4619, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4640;\n        if ((found + 1) < _4160)\n        {\n            _4640 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4640 = 1.0;\n        }\n        s = mix(s, _4640, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4829 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4835;\n    if (_4829)\n    {\n        _4835 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4835 = _4829;\n    }\n    if (_4835)\n    {\n        float _4849 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4857 = vec4(fa_world_pos, 1.0);\n        float _4863 = dot(fa_mesh_fs_params[28], _4857);\n        if (_4863 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4882 = vec2(dot(fa_mesh_fs_params[26], _4857), dot(fa_mesh_fs_params[27], _4857)) / vec2(_4863);\n            float _4887 = (_4882.x * 0.5) + 0.5;\n            float _4891;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4891 = (_4882.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4891 = 0.5 - (_4882.y * 0.5);\n            }\n            bool _4907 = _4887 >= 0.0;\n            bool _4913;\n            if (_4907)\n            {\n                _4913 = _4887 < 1.0;\n            }\n            else\n            {\n                _4913 = _4907;\n            }\n            bool _4919;\n            if (_4913)\n            {\n                _4919 = _4891 >= 0.0;\n            }\n            else\n            {\n                _4919 = _4913;\n            }\n            bool _4925;\n            if (_4919)\n            {\n                _4925 = _4891 < 1.0;\n            }\n            else\n            {\n                _4925 = _4919;\n            }\n            if (_4925)\n            {\n                ivec2 _4941 = clamp(ivec2(vec2(_4887, _4891) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4949 = texelFetch(fa_screen_tex_fa_shadow_smp, _4941, 0);\n                bool _4952 = _4949.w > 0.5;\n                bool _4968;\n                if (_4952)\n                {\n                    _4968 = abs(_4849 - _4949.x) <= (((0.00200000009499490261077880859375 * _4849) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4968 = _4952;\n                }\n                if (_4968)\n                {\n                    rt_hit = true;\n                    rt_vis = _4949.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _4988 = texelFetch(fa_screen_tex_fa_shadow_smp, _4941 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _4989 = _4988.x;\n                        if (_4989 < 16777214.0)\n                        {\n                            float param = _4989;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5002 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5002)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5015 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5015;\n    }\n    if (rt_hit)\n    {\n        float _5020;\n        if (_5002)\n        {\n            _5020 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5020 = rt_vis;\n        }\n        return _5020;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _5814 = fa_mesh_fs_params[24].x < 0.5;\n    bool _5821;\n    if (!_5814)\n    {\n        _5821 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _5821 = _5814;\n    }\n    if (_5821)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _5834 = fa_light_texel(param);\n    float _5835 = _5834.y;\n    float len = _5835;\n    if (_5835 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5845 = fa_mesh_fs_params[71].x > 0.0;\n    bool _5853;\n    if (_5845)\n    {\n        _5853 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _5853 = _5845;\n    }\n    vec4 _5854;\n    if (_5853)\n    {\n        _5854 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _5854 = fa_mesh_fs_params[0];\n    }\n    float _5865 = length(world - _5854.xyz);\n    float _5874 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _5865);\n    if (_5874 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5880 = len;\n    float _5883 = min(_5880, 0.89999997615814208984375 * dist);\n    len = _5883;\n    float _5889 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5865);\n    float _5894 = _5889 + (0.5 * _5883);\n    vec3 _5900 = world + (gn * _5889);\n    float _5902 = fa_shadow_noise();\n    float occ = 0.0;\n    float _5963;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5917 = (float(k) + _5902) * 0.083333335816860198974609375;\n        vec3 _5925 = _5900 + (l * (_5917 * len));\n        vec4 _5931 = vec4(_5925, 1.0);\n        float _5936 = dot(fa_mesh_fs_params[28], _5931);\n        if (_5936 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _5954 = vec2(dot(fa_mesh_fs_params[26], _5931), dot(fa_mesh_fs_params[27], _5931)) / vec2(_5936);\n        float _5958 = _5954.x * 0.5;\n        float _5959 = _5958 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5963 = (_5954.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5963 = 0.5 - (_5954.y * 0.5);\n        }\n        bool _5979 = _5959 < 0.0;\n        bool _5986;\n        if (!_5979)\n        {\n            _5986 = _5959 >= 1.0;\n        }\n        else\n        {\n            _5986 = _5979;\n        }\n        bool _5993;\n        if (!_5986)\n        {\n            _5993 = _5963 < 0.0;\n        }\n        else\n        {\n            _5993 = _5986;\n        }\n        bool _6000;\n        if (!_5993)\n        {\n            _6000 = _5963 >= 1.0;\n        }\n        else\n        {\n            _6000 = _5993;\n        }\n        if (_6000)\n        {\n            break;\n        }\n        vec4 _6024 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5959, _5963) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6024.w < 0.5)\n        {\n            continue;\n        }\n        float _6042 = (dot(fa_mesh_fs_params[29].xyz, _5925) + fa_mesh_fs_params[29].w) - _6024.x;\n        if ((_6042 > _5889) && (_6042 < _5894))\n        {\n            occ = max(occ, (1.0 - (_5917 * _5917)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_5959, 0.5 - _5958), min(_5963, 1.0 - _5963))));\n        }\n    }\n    return 1.0 - (occ * _5874);\n}\n\nfloat fa_light_shadow(int n, SurfaceInput i)\n{\n    bool _6265 = n < 0;\n    bool _6272;\n    if (!_6265)\n    {\n        _6272 = n >= fa_light_count();\n    }\n    else\n    {\n        _6272 = _6265;\n    }\n    if (_6272)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _6279 = fa_cl_light(param);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    vec3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        vec3 _6294 = normalize(fa_light_texel(param_1).xyz);\n        l = _6294;\n        vec3 param_2 = i.world_normal;\n        vec3 param_3 = _6294;\n        float _6300 = fa_shadow_factor(param_2, param_3);\n        sh = _6300 * dot(fa_rt_tint, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n    }\n    else\n    {\n        if (_6279 < fa_cl_ndir)\n        {\n            int param_4 = _6279;\n            int param_5 = fa_light_base(param_4);\n            l = normalize(fa_light_texel(param_5).xyz);\n        }\n        else\n        {\n            int param_6 = _6279;\n            int param_7 = fa_light_base(param_6);\n            vec3 _6329 = fa_light_texel(param_7).xyz;\n            vec3 _6334 = _6329 - i.world_pos;\n            float _6336 = length(_6334);\n            dist = _6336;\n            vec3 _6341 = _6334 / vec3(max(_6336, 9.9999997473787516355514526367188e-05));\n            l = _6341;\n            int param_8 = _6279;\n            vec3 param_9 = _6329;\n            vec3 param_10 = i.world_pos;\n            vec3 param_11 = i.world_normal;\n            vec3 param_12 = _6341;\n            float _6354 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12);\n            sh = _6354 * dot(fa_rt_tint, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n        }\n    }\n    if (fa_mesh_fs_params[24].x > 0.5)\n    {\n        int param_13 = _6279;\n        vec3 param_14 = i.world_pos;\n        vec3 param_15 = i.world_normal;\n        vec3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17);\n    }\n    return sh;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5548 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5548;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5664 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5669 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5664 > 0.0005000000237487256526947021484375)\n    {\n        if (_5669)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5664;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5664;\n        }\n    }\n    bool _5720 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5720)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5751 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5751)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5669 || _5720) || _5751)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    vec3 _6451 = normalize(s.normal);\n    vec3 param = fa_material[8].xyz;\n    vec3 _6465 = toonShade;\n    vec3 _6472 = (fa_param_color(param) * _6465) * mix(vec3(1.0), s.albedo, vec3(fa_material[9].x));\n    float _6477 = clamp(fa_material[11].x, 0.0, 0.999000012874603271484375);\n    vec3 lit = vec3(0.0);\n    vec3 direct = vec3(0.0);\n    int _6481 = fa_light_count();\n    vec3 _6533;\n    for (int k = 0; k < _6481; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6496 = fa_light_unshadowed(param_1, param_2);\n        float _6512 = clamp((((dot(_6451, _6496.direction) + fa_material[10].x) + 1.0) - _6477) / (2.0 - (2.0 * _6477)), 0.0, 1.0);\n        float band = _6512;\n        if (_6512 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6521 = fa_light_shadow(param_3, param_4);\n            band *= _6521;\n        }\n        direct += (_6496.color * band);\n        if (_6496.type == 0)\n        {\n            _6533 = mix(_6472, s.albedo, vec3(band));\n        }\n        else\n        {\n            _6533 = s.albedo * band;\n        }\n        lit += (_6533 * _6496.color);\n    }\n    vec3 param_5 = _6451;\n    vec3 param_6 = vec3(0.0, 1.0, 0.0);\n    vec3 param_7 = vec3(0.0, -1.0, 0.0);\n    vec3 _6573 = mix(fa_ambient_light(param_5), (fa_ambient_light(param_6) + fa_ambient_light(param_7)) * 0.5, vec3(fa_material[0].x)) * s.occlusion;\n    vec3 param_8 = fa_material[1].xyz;\n    vec3 param_9 = fa_material[4].xyz;\n    return (lit + (_6573 * s.albedo)) + (((fa_param_color(param_8) * toonMatcap) + (fa_param_color(param_9) * pow(clamp((1.0 - dot(_6451, i.view_dir)) + fa_material[5].x, 0.0, 1.0), max(fa_material[7].x, 0.001000000047497451305389404296875)))) * (toonRim * mix(vec3(1.0), direct + _6573, vec3(fa_material[6].x))));\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4684 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4687;\n            if (_4684 == 0)\n            {\n                _4687 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4695;\n                if (_4684 == 1)\n                {\n                    _4695 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4703;\n                    if (_4684 == 2)\n                    {\n                        _4703 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4711;\n                        if (_4684 == 3)\n                        {\n                            _4711 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4720 = bvec3(_4684 == 4);\n                            _4711 = vec3(_4720.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4720.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4720.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4703 = _4711;\n                    }\n                    _4695 = _4703;\n                }\n                _4687 = _4695;\n            }\n            paint = mix(_4687, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4742 = int(fa_shadows[25].x + 0.5);\n    float _4752 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4755 = _4742 > 0;\n    bool _4764;\n    if (_4755)\n    {\n        int param = _4742 - 1;\n        _4764 = _4752 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4764 = _4755;\n    }\n    if (_4764)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4768 = _4742 > 1;\n        bool _4775;\n        if (_4768)\n        {\n            _4775 = _4752 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4775 = _4768;\n        }\n        if (_4775)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4779 = _4742 > 2;\n        bool _4786;\n        if (_4779)\n        {\n            _4786 = _4752 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4786 = _4779;\n        }\n        if (_4786)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4790 = _4742 > 3;\n        bool _4797;\n        if (_4790)\n        {\n            _4797 = _4752 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4797 = _4790;\n        }\n        if (_4797)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9911 = int(fa_pv_info.x + 0.5);\n    vec3 _9915;\n    if (_9911 == 0)\n    {\n        _9915 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _9922;\n        if (_9911 == 1)\n        {\n            _9922 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _9932 = bvec3(_9911 == 2);\n            _9922 = vec3(_9932.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _9932.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _9932.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _9915 = _9922;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9915 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7079 = ivec2(frag) & ivec2(3);\n    int _7082 = _7079.x;\n    int _7085 = _7079.y;\n    int _7086 = _7085 & 1;\n    int _7099 = _7085 >> 1;\n    return (float((4 * ((2 * ((_7082 & 1) ^ _7086)) + _7086)) + ((2 * ((_7082 >> 1) ^ _7099)) + _7099)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7121 = fa_mesh_fs_params[55].z > 0.5;\n    if (_7121)\n    {\n        vec3 param = c;\n        vec3 _7126 = fa_linear_to_srgb(param);\n        c = _7126;\n    }\n    float _7131 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _7136;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _7146;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _7146 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _7146 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7146, 0.0);\n        _7136 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7136 = 0.5;\n    }\n    c = floor((c * _7131) + vec3(_7136)) / vec3(_7131);\n    if (_7121)\n    {\n        vec3 param_2 = c;\n        vec3 _7176 = fa_srgb_to_linear(param_2);\n        c = _7176;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11183 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11183 = -_11183;\n    }\n    vec2 param = fa_uv;\n    vec2 _10642 = fa_retro_uv(param);\n    vec4 _11186 = fa_vertex_color;\n    bool _10650 = fa_vertex_color.w < (-0.5);\n    if (_10650)\n    {\n        _11186 = vec4(1.0);\n    }\n    bool _10657 = fa_mesh_fs_params[71].x > 0.0;\n    bool _10665;\n    if (_10657)\n    {\n        _10665 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _10665 = _10657;\n    }\n    vec4 _10666;\n    if (_10665)\n    {\n        _10666 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _10666 = fa_mesh_fs_params[0];\n    }\n    vec3 _10678 = normalize(_10666.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11183, fa_world_tangent, _10642, _11186, _10678, gl_FrontFacing);\n    Surface _10686 = fa_standard_surface(param_2);\n    vec3 _11214 = _10686.albedo;\n    float _11215 = _10686.alpha;\n    vec3 _11216 = _10686.normal;\n    float _11217 = _10686.metallic;\n    float _11218 = _10686.roughness;\n    float _11219 = _10686.occlusion;\n    vec3 _11220 = _10686.emission;\n    float _11221 = _10686.clearcoat;\n    float _11222 = _10686.clearcoat_roughness;\n    vec3 _11223 = _10686.sheen_color;\n    float _11224 = _10686.sheen_roughness;\n    float _11225 = _10686.anisotropy;\n    float _11226 = _10686.anisotropy_rotation;\n    float _11227 = _10686.specular;\n    float _11228 = _10686.ior;\n    vec3 _11229 = _10686.specular_color;\n    float _11230 = _10686.transmission;\n    float _11231 = _10686.thickness;\n    vec3 _11232 = _10686.attenuation_color;\n    float _11233 = _10686.attenuation_distance;\n    float _11234 = _10686.hair;\n    float _11235 = _10686.hair_shift;\n    float _11236 = _10686.hair_secondary_shift;\n    vec3 _11237 = _10686.hair_secondary_color;\n    float _11238 = _10686.hair_wrap;\n    vec2 _11239 = _10686.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11183, fa_world_tangent, _10642, _11186, _10678, gl_FrontFacing);\n    Surface param_4 = _10686;\n    surface(param_3, param_4);\n    _11214 = param_4.albedo;\n    _11215 = param_4.alpha;\n    _11216 = param_4.normal;\n    _11217 = param_4.metallic;\n    _11218 = param_4.roughness;\n    _11219 = param_4.occlusion;\n    _11220 = param_4.emission;\n    _11221 = param_4.clearcoat;\n    _11222 = param_4.clearcoat_roughness;\n    _11223 = param_4.sheen_color;\n    _11224 = param_4.sheen_roughness;\n    _11225 = param_4.anisotropy;\n    _11226 = param_4.anisotropy_rotation;\n    _11227 = param_4.specular;\n    _11228 = param_4.ior;\n    _11229 = param_4.specular_color;\n    _11230 = param_4.transmission;\n    _11231 = param_4.thickness;\n    _11232 = param_4.attenuation_color;\n    _11233 = param_4.attenuation_distance;\n    _11234 = param_4.hair;\n    _11235 = param_4.hair_shift;\n    _11236 = param_4.hair_secondary_shift;\n    _11237 = param_4.hair_secondary_color;\n    _11238 = param_4.hair_wrap;\n    _11239 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_11214, _11215, _11216, _11217, _11218, _11219, _11220, _11221, _11222, _11223, _11224, _11225, _11226, _11227, _11228, _11229, _11230, _11231, _11232, _11233, _11234, _11235, _11236, _11237, _11238, _11239);\n        fa_ground_blend(param_5, param_6);\n        _11214 = param_6.albedo;\n        _11215 = param_6.alpha;\n        _11216 = param_6.normal;\n        _11217 = param_6.metallic;\n        _11218 = param_6.roughness;\n        _11219 = param_6.occlusion;\n        _11220 = param_6.emission;\n        _11221 = param_6.clearcoat;\n        _11222 = param_6.clearcoat_roughness;\n        _11223 = param_6.sheen_color;\n        _11224 = param_6.sheen_roughness;\n        _11225 = param_6.anisotropy;\n        _11226 = param_6.anisotropy_rotation;\n        _11227 = param_6.specular;\n        _11228 = param_6.ior;\n        _11229 = param_6.specular_color;\n        _11230 = param_6.transmission;\n        _11231 = param_6.thickness;\n        _11232 = param_6.attenuation_color;\n        _11233 = param_6.attenuation_distance;\n        _11234 = param_6.hair;\n        _11235 = param_6.hair_shift;\n        _11236 = param_6.hair_secondary_shift;\n        _11237 = param_6.hair_secondary_color;\n        _11238 = param_6.hair_wrap;\n        _11239 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _11183;\n    vec3 param_9 = _11214;\n    vec3 param_10 = _11216;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11214 = param_9;\n    _11216 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_11214, _11215, _11216, _11217, _11218, _11219, _11220, _11221, _11222, _11223, _11224, _11225, _11226, _11227, _11228, _11229, _11230, _11231, _11232, _11233, _11234, _11235, _11236, _11237, _11238, _11239);\n        vec3 param_12 = _11183;\n        fa_apply_weather(param_11, param_12);\n        _11214 = param_11.albedo;\n        _11215 = param_11.alpha;\n        _11216 = param_11.normal;\n        _11217 = param_11.metallic;\n        _11218 = param_11.roughness;\n        _11219 = param_11.occlusion;\n        _11220 = param_11.emission;\n        _11221 = param_11.clearcoat;\n        _11222 = param_11.clearcoat_roughness;\n        _11223 = param_11.sheen_color;\n        _11224 = param_11.sheen_roughness;\n        _11225 = param_11.anisotropy;\n        _11226 = param_11.anisotropy_rotation;\n        _11227 = param_11.specular;\n        _11228 = param_11.ior;\n        _11229 = param_11.specular_color;\n        _11230 = param_11.transmission;\n        _11231 = param_11.thickness;\n        _11232 = param_11.attenuation_color;\n        _11233 = param_11.attenuation_distance;\n        _11234 = param_11.hair;\n        _11235 = param_11.hair_shift;\n        _11236 = param_11.hair_secondary_shift;\n        _11237 = param_11.hair_secondary_color;\n        _11238 = param_11.hair_wrap;\n        _11239 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (_10650)\n    {\n        vec3 _10742;\n        if (fa_mesh_fs_params[55].z > 0.5)\n        {\n            vec3 param_13 = fa_vertex_color.xyz;\n            vec3 _10748 = fa_srgb_to_linear(param_13);\n            _10742 = _10748;\n        }\n        else\n        {\n            _10742 = fa_vertex_color.xyz;\n        }\n        result = _10742;\n    }\n    else\n    {\n        if (fa_mesh_fs_params[3].w > 0.5)\n        {\n            result = _11214;\n        }\n        else\n        {\n            vec3 _10767 = _11216;\n            vec3 _10768 = normalize(_10767);\n            bool _10774 = fa_mesh_fs_params[54].y > 0.5;\n            bool _10780;\n            if (_10774)\n            {\n                _10780 = fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _10780 = _10774;\n            }\n            if (_10780)\n            {\n                vec3 param_14 = _10768;\n                vec3 param_15 = _10678;\n                fa_pv_apply(param_14, param_15);\n            }\n            _11216 = _10768;\n            SurfaceInput param_16 = SurfaceInput(fa_world_pos, _11183, fa_world_tangent, _10642, _11186, _10678, gl_FrontFacing);\n            Surface param_17 = Surface(_11214, _11215, _10768, _11217, _11218, _11219, _11220, _11221, _11222, _11223, _11224, _11225, _11226, _11227, _11228, _11229, _11230, _11231, _11232, _11233, _11234, _11235, _11236, _11237, _11238, _11239);\n            vec3 _10795 = lighting(param_16, param_17);\n            result = _10795;\n        }\n    }\n    if (!_10650)\n    {\n        result += _11220;\n    }\n    vec3 param_18 = result;\n    vec3 param_19 = fa_world_pos;\n    vec3 _10810 = fa_shadow_debug(param_18, param_19);\n    result = _10810;\n    vec3 param_20 = _10810;\n    result = fa_pv_debug(param_20);\n    bool _10816 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10823;\n    if (!_10816)\n    {\n        _10823 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10823 = _10816;\n    }\n    if (_10823)\n    {\n        bool _10839;\n        if (_10657)\n        {\n            _10839 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10839 = _10657;\n        }\n        vec4 _10840;\n        if (_10839)\n        {\n            _10840 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _10840 = fa_mesh_fs_params[0];\n        }\n        vec3 _10850 = fa_world_pos - _10840.xyz;\n        float _10856 = dot(_10850, fa_mesh_fs_params[9].xyz);\n        bool _10860 = fa_mesh_fs_params[9].w > 0.5;\n        float _10861;\n        if (_10860)\n        {\n            _10861 = _10856;\n        }\n        else\n        {\n            _10861 = length(_10850);\n        }\n        float _10873 = _10861 - fa_mesh_fs_params[8].x;\n        if (_10873 > 0.0)\n        {\n            float _10882 = fa_mesh_fs_params[7].w * _10873;\n            float tau = _10882 * _10882;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10898;\n                if (_10860)\n                {\n                    _10898 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10856);\n                }\n                else\n                {\n                    bool _10918;\n                    if (_10657)\n                    {\n                        _10918 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _10918 = _10657;\n                    }\n                    vec4 _10919;\n                    if (_10918)\n                    {\n                        _10919 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _10919 = fa_mesh_fs_params[0];\n                    }\n                    _10898 = _10919.y;\n                }\n                float _10938 = mix(_10898, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10861, 0.0, 1.0));\n                float _10942 = fa_world_pos.y - _10938;\n                float _10947 = _10938 - fa_mesh_fs_params[8].z;\n                float _10952 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10955 = _10947 <= 0.0;\n                bool _10956 = !_10955;\n                bool _10962;\n                if (_10956)\n                {\n                    _10962 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10962 = _10955;\n                }\n                float _10963;\n                if (_10962)\n                {\n                    _10963 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10963 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10947, 80.0));\n                }\n                bool _10990;\n                if (_10956)\n                {\n                    _10990 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10990 = _10955;\n                }\n                float _10991;\n                if (_10990)\n                {\n                    _10991 = fa_mesh_fs_params[8].y * _10947;\n                }\n                else\n                {\n                    _10991 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10947, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11016 = _10952 <= 0.0;\n                bool _11023;\n                if (!_11016)\n                {\n                    _11023 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11023 = _11016;\n                }\n                float _11024;\n                if (_11023)\n                {\n                    _11024 = fa_mesh_fs_params[8].y * _10952;\n                }\n                else\n                {\n                    _11024 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10952, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11051;\n                if (abs(_10942) < 0.001000000047497451305389404296875)\n                {\n                    _11051 = _10963;\n                }\n                else\n                {\n                    _11051 = (_11024 - _10991) / _10942;\n                }\n                tau += (_10873 * max(_11051, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_10861 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_21 = result;\n        vec3 _11121 = fa_retro_depth(param_21);\n        result = _11121;\n    }\n    fa_frag_color = vec4(result, _11215);\n}\n\n",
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
            "inst_name": "_605",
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
            "inst_name": "_2400",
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
            "inst_name": "_6458",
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
            "inst_name": "_605",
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
            "inst_name": "_2400",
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
            "inst_name": "_6458",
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
            "inst_name": "_605",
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
            "inst_name": "_2400",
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
            "inst_name": "_6458",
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
            "inst_name": "_605",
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
            "inst_name": "_2400",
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
            "inst_name": "_6458",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D shadeTex_shadeTex_smp;\nlayout(binding = 7) uniform sampler2D matcapTex_matcapTex_smp;\nlayout(binding = 8) uniform sampler2D rimTex_rimTex_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nvec3 toonShade;\nvec3 toonMatcap;\nvec3 toonRim;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _732;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _732 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _732 = uv;\n    }\n    return _732;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _284;\n    if (info.x < 0.0)\n    {\n        _284 = (-1.0) - info.x;\n    }\n    else\n    {\n        _284 = info.x;\n    }\n    int _295 = int(_284);\n    int param = _295 + (level >> 1);\n    vec4 _302 = fa_vt_texel(param);\n    vec2 _307;\n    if ((level & 1) == 0)\n    {\n        _307 = _302.xy;\n    }\n    else\n    {\n        _307 = _302.zw;\n    }\n    vec2 _326 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _329 = fract(uv);\n    vec2 _344 = min(floor((_329 * _326) * vec2(0.0078125)), ceil(_326 * vec2(0.0078125)) - vec2(1.0));\n    int _360 = (int(_307.x) + (int(_344.y) * int(_307.y))) + int(_344.x);\n    int param_1 = (_295 + 8) + (_360 >> 2);\n    vec4 _369 = fa_vt_texel(param_1);\n    int _372 = _360 & 3;\n    float _376;\n    if (_372 == 0)\n    {\n        _376 = _369.x;\n    }\n    else\n    {\n        float _384;\n        if (_372 == 1)\n        {\n            _384 = _369.y;\n        }\n        else\n        {\n            float _392;\n            if (_372 == 2)\n            {\n                _392 = _369.z;\n            }\n            else\n            {\n                _392 = _369.w;\n            }\n            _384 = _392;\n        }\n        _376 = _384;\n    }\n    float _406 = max(_376 - 1.0, 0.0);\n    float _411 = floor(_406 * 0.000244140625);\n    float _416 = _406 - (_411 * 4096.0);\n    float _421 = floor(_416 * 0.015625);\n    vec2 _437 = max(floor(info.yz * exp2(-_411)), vec2(1.0));\n    return vec4((((vec2(_416 - (_421 * 64.0), _421) * 136.0) + vec2(4.0)) + clamp((_329 * _437) - (min(floor(_344 * exp2(float(level) - _411)), ceil(_437 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _437 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _494 = dx * info.yz;\n    vec2 _499 = dy * info.yz;\n    float _503 = dot(_494, _494);\n    float _507 = dot(_499, _499);\n    float _529 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _539 = clamp((0.5 * log2(max(max(min(_503, _507), max(_503, _507) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _529);\n    float _542 = floor(_539);\n    weight = _539 - _542;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_542);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_542 + 1.0, _529));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _569 = dx * tap.zw;\n    vec2 _574 = dy * tap.zw;\n    float _582 = max(length(_569), length(_574)) * side;\n    float _586;\n    if (_582 > 4.0)\n    {\n        _586 = 4.0 / _582;\n    }\n    else\n    {\n        _586 = 1.0;\n    }\n    return vec4(_569 * _586, _574 * _586);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _628 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _634 = min(_628, vec2(128.0) - _628);\n    vec3 _649 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _659 = bvec3(min(_634.x, _634.y) < 2.0);\n    return vec4(vec3(_659.x ? vec3(0.0).x : _649.x, _659.y ? vec3(0.0).y : _649.y, _659.z ? vec3(0.0).z : _649.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _716 = fa_linear_to_srgb(param);\n        c = _716;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _724 = fa_srgb_to_linear(param_1);\n            c = _724;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _113;\n    if (i.front_facing)\n    {\n        _113 = i.world_normal;\n    }\n    else\n    {\n        _113 = -i.world_normal;\n    }\n    vec3 _137 = normalize(i.world_tangent.xyz - (_113 * dot(_113, i.world_tangent.xyz)));\n    vec3 _165 = normalize(((_137 * m.x) + ((cross(_113, _137) * i.world_tangent.w) * m.y)) + (_113 * m.z));\n    vec3 _168;\n    if (i.front_facing)\n    {\n        _168 = _165;\n    }\n    else\n    {\n        _168 = -_165;\n    }\n    return _168;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _759 = dFdx(i.uv);\n    vec2 _763 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _759;\n        vec2 param_3 = _763;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _759;\n        vec2 param_9 = _763;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _804 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _759;\n        vec2 param_13 = _763;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _815 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _804.xy, _804.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _815.xy, _815.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _874 = fa_tex_fix(param_21, param_22);\n    vec4 _2034 = base_t;\n    _2034.x = _874.x;\n    _2034.y = _874.y;\n    _2034.z = _874.z;\n    base_t = _2034;\n    vec4 _889 = (_2034 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1964 = i.world_normal;\n    vec2 _1987 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _911 = dFdx(i.uv);\n        vec2 _915 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _911;\n            vec2 param_26 = _915;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _911;\n            vec2 param_32 = _915;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _954 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _911;\n            vec2 param_36 = _915;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _965 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _954.xy, _954.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _965.xy, _965.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _1024 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_1024 * 2.0) - vec3(1.0);\n        bool _1031 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1038;\n        if (_1031)\n        {\n            _1038 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1038 = _1031;\n        }\n        if (_1038)\n        {\n            _1987 = m.xy;\n        }\n        else\n        {\n            vec3 _1047 = m;\n            vec2 _1049 = _1047.xy * fa_mesh_fs_params[6].x;\n            vec3 _2043 = _1047;\n            _2043.x = _1049.x;\n            _2043.y = _1049.y;\n            m = _2043;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _2043;\n            _1964 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1063 = dFdx(i.uv);\n    vec2 _1067 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1063;\n        vec2 param_51 = _1067;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1063;\n        vec2 param_57 = _1067;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1106 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1063;\n        vec2 param_61 = _1067;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1117 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1106.xy, _1106.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1117.xy, _1117.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1175 = fa_tex_fix(param_69, param_70);\n    vec4 _2047 = mrt;\n    _2047.x = _1175.x;\n    _2047.y = _1175.y;\n    _2047.z = _1175.z;\n    mrt = _2047;\n    vec2 _1200 = dFdx(i.uv);\n    vec2 _1204 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1200;\n        vec2 param_74 = _1204;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1200;\n        vec2 param_80 = _1204;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1243 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1200;\n        vec2 param_84 = _1204;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1254 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1243.xy, _1243.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1254.xy, _1254.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1314 = fa_tex_fix(param_92, param_93);\n    vec2 _1326 = dFdx(i.uv);\n    vec2 _1330 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1326;\n        vec2 param_97 = _1330;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1326;\n        vec2 param_103 = _1330;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1369 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1326;\n        vec2 param_107 = _1330;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1380 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1369.xy, _1369.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1380.xy, _1380.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1450 = fa_tex_fix(param_115, param_116);\n    float _1969 = fa_mesh_fs_params[20].x;\n    float _1970 = fa_mesh_fs_params[20].y;\n    float _1973 = fa_mesh_fs_params[20].z;\n    float _1972 = fa_mesh_fs_params[21].w;\n    float _1975 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1969 *= _1314.y;\n            _1970 *= _1314.z;\n            _1972 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1973 *= mrt.x;\n            _1975 *= mrt.w;\n        }\n    }\n    return Surface(_889.xyz, _889.w, _1964, clamp(fa_mesh_fs_params[5].x * _1175.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1175.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1314.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1450), _1969, _1970, fa_mesh_fs_params[21].xyz, _1972, _1973, fa_mesh_fs_params[20].w, _1975, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1987);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n    vec3 _181 = normalize(s.normal);\n    vec3 _196 = normalize(vec3(i.view_dir.z, 0.0, -i.view_dir.x) + vec3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = texture(shadeTex_shadeTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    toonMatcap = texture(matcapTex_matcapTex_smp, (vec2(dot(_196, _181), -dot(cross(i.view_dir, _196), _181)) * 0.49500000476837158203125) + vec2(0.5), fa_mesh_fs_params[12].w).xyz;\n    toonRim = texture(rimTex_rimTex_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    toonShade = vec3(1.0);\n    toonMatcap = vec3(1.0);\n    toonRim = vec3(1.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1835 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1835 = -_1835;\n    }\n    vec2 param = fa_uv;\n    vec2 _1618 = fa_retro_uv(param);\n    bool _1626 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1634;\n    if (_1626)\n    {\n        _1634 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1634 = _1626;\n    }\n    vec4 _1635;\n    if (_1634)\n    {\n        _1635 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1635 = fa_mesh_fs_params[0];\n    }\n    vec3 _1648 = normalize(_1635.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1835, fa_world_tangent, _1618, fa_vertex_color, _1648, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1835, fa_world_tangent, _1618, fa_vertex_color, _1648, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1663 = normalize(param_3.normal);\n    vec3 _1678 = normalize(vec3(dot(fa_pre_r0, _1663), dot(fa_pre_r1, _1663), dot(fa_pre_r2, _1663)));\n    float _1690 = _1678.z;\n    vec2 e = _1678.xy / vec2((abs(_1678.x) + abs(_1678.y)) + abs(_1690));\n    if (_1690 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1732 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1739;\n    if (_1732)\n    {\n        _1739 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1739 = _1732;\n    }\n    if (_1739)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
