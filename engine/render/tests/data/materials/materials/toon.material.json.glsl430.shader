{
  "format": "factoria.shader/1",
  "engine": "0.55.0",
  "template": "1b17f85e66d62f33f6fb898f0b6ade923de7878e63787bba1e71c134113eaf73",
  "slang": "glsl430",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _150 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _150) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_150 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _57 = fa_mesh_vs_params[11].x > 0.0;\n    bool _65;\n    if (_57)\n    {\n        _65 = p.w > 0.0;\n    }\n    else\n    {\n        _65 = _57;\n    }\n    if (_65)\n    {\n        vec2 _79 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _80 = p;\n        float _83 = p.w;\n        float _94 = p.w;\n        vec2 _95 = (floor(((_80.xy / vec2(_83)) * _79) + vec2(0.5)) / _79) * _94;\n        p.x = _95.x;\n        p.y = _95.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _107;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _107 = uv * p.w;\n    }\n    else\n    {\n        _107 = uv;\n    }\n    return _107;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _230 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _348 = _230.world_pos;\n    fa_world_pos = _348;\n    fa_world_normal = _230.world_normal;\n    fa_world_tangent = _230.world_tangent;\n    fa_vertex_color = _230.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_348, 1.0);\n    vec4 _259 = fa_retro_snap(param_6);\n    vec2 param_7 = _230.uv;\n    vec4 param_8 = _259;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _259;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _4598;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _4598 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4598 = uv;\n    }\n    return _4598;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1371 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1378;\n    if (!_1371)\n    {\n        _1378 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1378 = _1371;\n    }\n    bool _1386;\n    if (!_1378)\n    {\n        _1386 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1393;\n    if (!_1386)\n    {\n        _1393 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1393 = _1386;\n    }\n    bool _1400;\n    if (!_1393)\n    {\n        _1400 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1400 = _1393;\n    }\n    if (_1400)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1410 = vec4(world_pos, 1.0);\n    float _1416 = dot(fa_mesh_fs_params[16], _1410);\n    if (!(_1416 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1438 = vec2(dot(fa_mesh_fs_params[14], _1410), dot(fa_mesh_fs_params[15], _1410)) / vec2(_1416);\n    int _1442 = int(fa_mesh_fs_params[18].x);\n    int _1446 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1446) + clamp(int(floor(((_1438.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1446 - 1)) * _1442)) + clamp(int(floor(((_1438.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1442 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1522 = fa_cluster_texel(param);\n    return ivec2(int(_1522.x), int(_1522.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4322 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4325 = fwidth(_4322);\n    bool _4328 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4335;\n    if (!_4328)\n    {\n        _4335 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4335 = _4328;\n    }\n    if (_4335)\n    {\n        fa_rt_slope = min(1.5 * _4325, 0.100000001490116119384765625 * _4322);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4351 = fa_cluster_lookup(param);\n    fa_cl_slot = _4351.x;\n    fa_cl_local = _4351.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4582 = fa_linear_to_srgb(param);\n        c = _4582;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4590 = fa_srgb_to_linear(param_1);\n            c = _4590;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _326;\n    if (i.front_facing)\n    {\n        _326 = i.world_normal;\n    }\n    else\n    {\n        _326 = -i.world_normal;\n    }\n    vec3 _350 = normalize(i.world_tangent.xyz - (_326 * dot(_326, i.world_tangent.xyz)));\n    vec3 _377 = normalize(((_350 * m.x) + ((cross(_326, _350) * i.world_tangent.w) * m.y)) + (_326 * m.z));\n    vec3 _380;\n    if (i.front_facing)\n    {\n        _380 = _377;\n    }\n    else\n    {\n        _380 = -_377;\n    }\n    return _380;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4730 = fa_tex_fix(param_2, param_3);\n    vec4 _6718 = base_t;\n    _6718.x = _4730.x;\n    _6718.y = _4730.y;\n    _6718.z = _4730.z;\n    base_t = _6718;\n    vec4 _4744 = (_6718 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6514 = i.world_normal;\n    vec2 _6537 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4780 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_4780 * 2.0) - vec3(1.0);\n        bool _4787 = fa_mesh_fs_params[57].w > 0.5;\n        bool _4794;\n        if (_4787)\n        {\n            _4794 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _4794 = _4787;\n        }\n        if (_4794)\n        {\n            _6537 = m.xy;\n        }\n        else\n        {\n            vec3 _4803 = m;\n            vec2 _4805 = _4803.xy * fa_mesh_fs_params[6].x;\n            vec3 _6726 = _4803;\n            _6726.x = _4805.x;\n            _6726.y = _4805.y;\n            m = _6726;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _6726;\n            _6514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4835 = fa_tex_fix(param_12, param_13);\n    vec4 _6729 = mrt;\n    _6729.x = _4835.x;\n    _6729.y = _4835.y;\n    _6729.z = _4835.z;\n    mrt = _6729;\n    vec4 _4865 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4865.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4876 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4908 = fa_tex_fix(param_20, param_21);\n    float _6519 = fa_mesh_fs_params[20].x;\n    float _6520 = fa_mesh_fs_params[20].y;\n    float _6523 = fa_mesh_fs_params[20].z;\n    float _6522 = fa_mesh_fs_params[21].w;\n    float _6525 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6519 *= _4876.y;\n            _6520 *= _4876.z;\n            _6522 *= _4865.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6523 *= mrt.x;\n            _6525 *= mrt.w;\n        }\n    }\n    return Surface(_4744.xyz, _4744.w, _6514, clamp(fa_mesh_fs_params[5].x * _4835.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4835.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4876.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4908), _6519, _6520, fa_mesh_fs_params[21].xyz, _6522, _6523, fa_mesh_fs_params[20].w, _6525, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _6537);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1602 = rect.zw - rect.xy;\n    vec2 _1606 = _1602 * atlas;\n    vec2 _1610 = ddx * _1606;\n    vec2 _1614 = ddy * _1606;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1602), clamp(0.5 * log2(max(max(dot(_1610, _1610), dot(_1614, _1614)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1647 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return;\n    }\n    vec3 _1660 = dFdx(world_pos);\n    vec3 _1663 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1667 = fa_cluster_texel(param);\n    int _1671 = int(_1667.w);\n    if (_1671 < 1)\n    {\n        return;\n    }\n    int _1681 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1681;\n    vec4 _1685 = fa_light_texel(param_1);\n    vec2 _1688 = _1685.yz;\n    int _1692 = int(_1685.w);\n    int param_2 = _1681 + 1;\n    vec4 _1697 = fa_light_texel(param_2);\n    float _1698 = _1697.x;\n    int _1704 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1708 = int(_1667.z);\n    vec3 _1973;\n    for (int k = 0; k < _1671; k++)\n    {\n        int _1721 = _1708 + k;\n        int param_3 = _1692 + (_1721 >> 2);\n        int _1738 = (_1681 + 2) + (int(fa_light_texel(param_3)[_1721 & 3]) * 7);\n        int param_4 = _1738 + 6;\n        vec4 _1743 = fa_light_texel(param_4);\n        if (((int(_1743.w + 0.5) >> _1704) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1738;\n        vec4 _1758 = fa_light_texel(param_5);\n        int param_6 = _1738 + 1;\n        vec4 _1763 = fa_light_texel(param_6);\n        int param_7 = _1738 + 2;\n        vec4 _1768 = fa_light_texel(param_7);\n        vec3 _1771 = _1758.xyz;\n        float _1776 = dot(_1771, world_pos) + _1758.w;\n        vec3 _1778 = _1763.xyz;\n        float _1783 = dot(_1778, world_pos) + _1763.w;\n        vec3 _1785 = _1768.xyz;\n        float _1790 = dot(_1785, world_pos) + _1768.w;\n        bool _1795 = abs(_1776) > 0.5;\n        bool _1803;\n        if (!_1795)\n        {\n            _1803 = abs(_1783) > 0.5;\n        }\n        else\n        {\n            _1803 = _1795;\n        }\n        bool _1811;\n        if (!_1803)\n        {\n            _1811 = abs(_1790) > 0.5;\n        }\n        else\n        {\n            _1811 = _1803;\n        }\n        if (_1811)\n        {\n            continue;\n        }\n        float _1826 = clamp(dot(geo_normal, normalize(_1785)) * _1743.z, 0.0, 1.0);\n        if (_1826 <= 0.0)\n        {\n            continue;\n        }\n        float _1846 = (clamp((0.5 - abs(_1790)) * 10.0, 0.0, 1.0) * _1826) * _1743.x;\n        vec2 _1854 = vec2(_1776 + 0.5, 0.5 - _1783);\n        vec2 _1864 = vec2(dot(_1771, _1660), dot(_1778, _1660));\n        vec2 _1874 = vec2(dot(_1771, _1663), dot(_1778, _1663));\n        int param_8 = _1738 + 5;\n        vec4 _1879 = fa_light_texel(param_8);\n        int param_9 = _1738 + 3;\n        vec4 _1884 = fa_light_texel(param_9);\n        int param_10 = _1738 + 4;\n        vec4 _1889 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1879.xyz;\n        bool _1899 = _1884.z > _1884.x;\n        if (_1899)\n        {\n            vec4 param_11 = _1884;\n            vec2 param_12 = _1854;\n            vec2 param_13 = _1688;\n            vec2 param_14 = _1864;\n            vec2 param_15 = _1874;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1698 > 0.5) && (_1698 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1925 = fa_dc_to_linear(param_16);\n                vec4 _6614 = tx;\n                _6614.x = _1925.x;\n                _6614.y = _1925.y;\n                _6614.z = _1925.z;\n                tx = _6614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1846 * tex_a) * _1879.w, 0.0, 1.0)));\n        if (_1889.z > _1889.x)\n        {\n            vec4 param_17 = _1889;\n            vec2 param_18 = _1854;\n            vec2 param_19 = _1688;\n            vec2 param_20 = _1864;\n            vec2 param_21 = _1874;\n            vec4 _1969 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1698 > 1.5)\n            {\n                vec3 param_22 = _1969.xyz;\n                vec3 _1979 = fa_dc_to_srgb(param_22);\n                _1973 = _1979;\n            }\n            else\n            {\n                _1973 = _1969.xyz;\n            }\n            vec3 _1988 = (_1973 * 2.0) - vec3(1.0);\n            vec2 _1993 = _1988.xy * _1743.y;\n            vec3 _2015 = (normalize(_1771) * _1993.x) + (normalize(_1778) * _1993.y);\n            vec3 _2018 = normalize(normal);\n            normal = normalize(mix(_2018, normalize((_2018 * max(_1988.z, 0.0500000007450580596923828125)) + (_2015 - (_2018 * dot(_2018, _2015)))), vec3(clamp(_1846 * (_1899 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3785 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3785;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3894 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3900 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3894 > 0.0005000000237487256526947021484375)\n    {\n        if (_3900)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3894;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3894;\n        }\n    }\n    bool _3952 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3952)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3983 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3983)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3900 || _3952) || _3983)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3805 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3808 = _3805.x;\n    float _3810 = _3805.z;\n    vec2 e = vec2(_3808, _3810);\n    if (_3805.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3810)) * ((_3808 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3808)) * ((_3810 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _5038 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _5043 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _5048 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _5053 = fa_light_texel(param_3);\n    bool _5056 = _5053.z < 0.5;\n    bool _5064;\n    if (!_5056)\n    {\n        _5064 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _5064 = _5056;\n    }\n    if (_5064)\n    {\n        return vec3(0.0);\n    }\n    float _5071 = max(_5038.w, 9.9999997473787516355514526367188e-05);\n    vec3 _5074 = _5043.xyz;\n    vec3 _5078 = _5038.xyz;\n    vec3 _5082 = (fa_world_pos - _5078) / vec3(_5071);\n    vec3 _5091 = min(_5082 + vec3(0.5), (_5074 - vec3(0.5)) - _5082);\n    float _5100 = min(_5091.x, min(_5091.y, _5091.z));\n    if (!(_5100 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _5115 = _5074 - vec3(1.0);\n    vec3 _5116 = clamp(_5082, vec3(0.0), _5115);\n    vec3 _5124 = min(floor(_5116), max(_5074 - vec3(2.0), vec3(0.0)));\n    vec3 _5128 = _5116 - _5124;\n    vec3 _5140 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _5071));\n    int _5145 = int(_5048.y + 0.5);\n    float _5150 = 0.3257350027561187744140625 * n.y;\n    float _5154 = 0.3257350027561187744140625 * n.z;\n    float _5158 = 0.3257350027561187744140625 * n.x;\n    float _5165 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5172 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5181 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5188 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5201 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5208 = 8 + int(_5053.w);\n    float _5235;\n    float _5248;\n    float _5262;\n    for (int k = 0; k < _5208; k++)\n    {\n        float _5221 = float(k & 1);\n        float _5225 = float((k >> 1) & 1);\n        float _5229 = float((k >> 2) & 1);\n        if (_5221 > 0.5)\n        {\n            _5235 = _5128.x;\n        }\n        else\n        {\n            _5235 = 1.0 - _5128.x;\n        }\n        if (_5225 > 0.5)\n        {\n            _5248 = _5128.y;\n        }\n        else\n        {\n            _5248 = 1.0 - _5128.y;\n        }\n        if (_5229 > 0.5)\n        {\n            _5262 = _5128.z;\n        }\n        else\n        {\n            _5262 = 1.0 - _5128.z;\n        }\n        float _5272 = (_5235 * _5248) * _5262;\n        if (!(_5272 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5285 = min(_5124 + vec3(_5221, _5225, _5229), _5115);\n        int _5305 = int(((_5048.x + _5285.x) + (_5043.x * (_5285.y + (_5043.y * _5285.z)))) + 0.5);\n        vec2 _5320 = vec2(float(_5305 % _5145) * 10.0, 1024.0 + (float(_5305 / _5145) * 11.0));\n        vec2 param_4 = _5320 + vec2(9.5, 10.5);\n        vec4 _5328 = fa_gi_fetch(param_4);\n        bool _5331 = _5328.y < 0.5;\n        bool _5340;\n        if (!_5331)\n        {\n            _5340 = _5328.x > _5053.y;\n        }\n        else\n        {\n            _5340 = _5331;\n        }\n        if (_5340)\n        {\n            continue;\n        }\n        vec3 _5352 = _5140 - (_5078 + (_5285 * _5071));\n        float _5355 = length(_5352);\n        vec3 _5361 = _5352 / vec3(max(_5355, 9.9999997473787516355514526367188e-05));\n        float _5371 = max(9.9999997473787516355514526367188e-05, (dot(-_5361, n) + 1.0) * 0.5);\n        float w = _5272 * (_5371 * _5371);\n        vec3 param_5 = _5361;\n        vec2 param_6 = (_5320 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5391 = fa_gi_fetch(param_6);\n        float _5398 = _5355 / max(_5048.z, 9.9999997473787516355514526367188e-05);\n        float _5401 = _5391.x;\n        if (_5398 > _5401)\n        {\n            float _5414 = max(_5391.y - (_5401 * _5401), 0.0);\n            float _5419 = _5398 - _5401;\n            float _5428 = _5414 / max(_5414 + (_5419 * _5419), 9.9999999600419720025001879548654e-13);\n            w *= ((_5428 * _5428) * _5428);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5320 + vec2(0.5, 10.5);\n        vec2 param_8 = _5320 + vec2(1.5, 10.5);\n        vec2 param_9 = _5320 + vec2(2.5, 10.5);\n        vec2 param_10 = _5320 + vec2(3.5, 10.5);\n        vec2 param_11 = _5320 + vec2(4.5, 10.5);\n        vec2 param_12 = _5320 + vec2(5.5, 10.5);\n        vec2 param_13 = _5320 + vec2(6.5, 10.5);\n        vec2 param_14 = _5320 + vec2(7.5, 10.5);\n        vec2 param_15 = _5320 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _5150)) + (fa_gi_fetch(param_9).xyz * _5154)) + (fa_gi_fetch(param_10).xyz * _5158)) + (fa_gi_fetch(param_11).xyz * _5165)) + (fa_gi_fetch(param_12).xyz * _5172)) + (fa_gi_fetch(param_13).xyz * _5181)) + (fa_gi_fetch(param_14).xyz * _5188)) + (fa_gi_fetch(param_15).xyz * _5201)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_5100 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5556;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5556 = _5053.x;\n    }\n    else\n    {\n        _5556 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_5048.w * _5556);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5580 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5585 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5590 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5590) && (k < 8); k++)\n    {\n        int param = _5585 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5580;\n        vec3 _5615 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5620 = param_3 * left;\n        acc += (_5615 * _5620);\n        left -= _5620;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5649 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5649;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5691 = vec4(fa_world_pos, 1.0);\n        vec2 _5710 = vec2(dot(fa_mesh_fs_params[26], _5691), dot(fa_mesh_fs_params[27], _5691)) / vec2(max(dot(fa_mesh_fs_params[28], _5691), 9.9999997473787516355514526367188e-05));\n        float _5719;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5719 = (_5710.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5719 = 0.5 - (_5710.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5710.x * 0.5) + 0.5, _5719) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4292;\n    if (fa_lm.z > 0.5)\n    {\n        _4292 = 0.0;\n    }\n    else\n    {\n        _4292 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4303 = _4292 < 1.0;\n    bool _4309;\n    if (_4303)\n    {\n        int param = li;\n        _4309 = fa_light_baked(param);\n    }\n    else\n    {\n        _4309 = _4303;\n    }\n    return _4309 ? _4292 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _621 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _634 = (c - (ru * hx)) - p;\n        vec3 _640 = ru * (2.0 * hx);\n        float _646 = max(dot(_640, _640), 9.9999999392252902907785028219223e-09);\n        float _650 = dot(_634, _640);\n        float t = clamp((-_650) / _646, 0.0, 1.0);\n        if (_621)\n        {\n            float _665 = dot(r, _640);\n            float _671 = _646 - (_665 * _665);\n            if (abs(_671) > (9.9999997473787516355514526367188e-06 * _646))\n            {\n                t = clamp(((dot(r, _634) * _665) - _650) / _671, 0.0, 1.0);\n            }\n        }\n        return (p + _634) + (_640 * t);\n    }\n    vec3 q = p;\n    float _703 = dot(r, axis);\n    bool _711;\n    if (_621)\n    {\n        _711 = abs(_703) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _711 = _621;\n    }\n    if (_711)\n    {\n        float _721 = dot(c - p, axis) / _703;\n        if (_721 > 0.0)\n        {\n            q = p + (r * _721);\n        }\n    }\n    vec3 _734 = q - c;\n    vec2 xy = vec2(dot(_734, ru), dot(_734, uu));\n    if (shape > 0.5)\n    {\n        float _749 = length(xy);\n        if (_749 > hx)\n        {\n            xy *= (hx / _749);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _541 = dot(d, right);\n    float _545 = dot(d, up);\n    float _556;\n    if (((_541 * _541) + (_545 * _545)) > 1.0000000133514319600180897396058e-10)\n    {\n        _556 = atan(_545, _541) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _556 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_556 - floor(_556)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _392 = abs(d);\n    float _394 = _392.x;\n    float _396 = _392.y;\n    bool _397 = _394 >= _396;\n    bool _405;\n    if (_397)\n    {\n        _405 = _394 >= _392.z;\n    }\n    else\n    {\n        _405 = _397;\n    }\n    int _406;\n    if (_405)\n    {\n        _406 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _420;\n        if (_396 >= _392.z)\n        {\n            _420 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _420 = (d.z > 0.0) ? 4 : 5;\n        }\n        _406 = _420;\n    }\n    return _406;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _787 = fa_light_base(param);\n    bool _791 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _787;\n    vec4 _795 = fa_light_texel(param_1);\n    int param_2 = _787 + 1;\n    vec4 _800 = fa_light_texel(param_2);\n    float _803 = _800.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _815 = _791 && (_803 > 2.5);\n    fa_light_is_area = _815;\n    bool _817 = _803 < 0.5;\n    vec3 l;\n    if (_817)\n    {\n        l = normalize(_795.xyz);\n        if (_791)\n        {\n            int param_3 = _787 + 6;\n            vec4 _831 = fa_light_texel(param_3);\n            if (_831.z > 0.5)\n            {\n                int param_4 = _787 + 4;\n                vec4 _841 = fa_light_texel(param_4);\n                int param_5 = _787 + 5;\n                vec4 _846 = fa_light_texel(param_5);\n                vec2 param_6 = _831.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _841.xyz) * _841.w, (-dot(world_pos, _846.xyz)) * _846.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _876 = _795.xyz;\n        vec3 _878 = _876 - world_pos;\n        vec3 to_light = _878;\n        float _881 = length(_878);\n        float reach = _881;\n        bool front = true;\n        if (_815)\n        {\n            int param_8 = _787 + 7;\n            reach = max(_881 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _787 + 4;\n            vec4 _905 = fa_light_texel(param_9);\n            int param_10 = _787 + 5;\n            vec4 _910 = fa_light_texel(param_10);\n            int param_11 = _787 + 6;\n            vec4 _915 = fa_light_texel(param_11);\n            float _916 = _915.w;\n            int param_12 = _787 + 2;\n            vec3 _923 = normalize(fa_light_texel(param_12).xyz);\n            bool _925 = _916 > 1.5;\n            bool _933;\n            if (!_925)\n            {\n                _933 = dot(_923, to_light) < 0.0;\n            }\n            else\n            {\n                _933 = _925;\n            }\n            front = _933;\n            vec3 r = vec3(0.0);\n            vec3 _942 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _946 = dot(n, n) > 0.5;\n            bool _954;\n            if (_946)\n            {\n                _954 = dot(_942, _942) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _954 = _946;\n            }\n            if (_954)\n            {\n                r = reflect(-normalize(_942), normalize(n));\n            }\n            vec3 param_13 = _876;\n            vec3 param_14 = _923;\n            vec3 param_15 = _905.xyz;\n            vec3 param_16 = _910.xyz;\n            float param_17 = _905.w;\n            float param_18 = _910.w;\n            float param_19 = _916;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _990 = length(to_light);\n        dist = _990;\n        l = to_light / vec3(max(_990, 9.9999997473787516355514526367188e-05));\n        float _1004 = reach / max(_795.w, 0.001000000047497451305389404296875);\n        float _1010 = clamp(1.0 - (_1004 * _1004), 0.0, 1.0);\n        float _1012;\n        if (front)\n        {\n            _1012 = _1010 * _1010;\n        }\n        else\n        {\n            _1012 = 0.0;\n        }\n        atten = _1012;\n        bool _1023 = _803 < 2.5;\n        if ((_803 > 1.5) && _1023)\n        {\n            int param_22 = _787 + 2;\n            vec4 _1031 = fa_light_texel(param_22);\n            float _1041 = _1031.w;\n            int param_23 = _787 + 3;\n            vec4 _1046 = fa_light_texel(param_23);\n            float _1047 = _1046.x;\n            float cos_inner = _1047;\n            if (_1047 > 1.5)\n            {\n                cos_inner = mix(_1041, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1041, cos_inner, dot(-l, normalize(_1031.xyz)));\n        }\n        if (_791 && (_803 < 1.5))\n        {\n            int param_24 = _787 + 6;\n            vec4 _1071 = fa_light_texel(param_24);\n            if (_1071.z > 0.5)\n            {\n                vec3 _1079 = -to_light;\n                int param_25 = _787 + 4;\n                int param_26 = _787 + 5;\n                vec3 _1093 = fa_light_texel(param_25).xyz;\n                vec3 _1097 = fa_light_texel(param_26).xyz;\n                vec3 _1106 = vec3(dot(_1079, _1093), dot(_1079, _1097), dot(_1079, cross(_1093, _1097)));\n                vec3 param_27 = _1106;\n                int _1110 = fa_cube_face(param_27);\n                int param_28 = _1110;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1137 = vec2(dot(_1106, cross(param_29, param_30)), dot(_1106, param_30)) / vec2(max(dot(_1106, param_29), 9.9999997473787516355514526367188e-05));\n                int _1141 = _1110 / 3;\n                vec2 param_31 = _1071.xy + (vec2(float(_1110 - (_1141 * 3)), float(_1141)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1137.x), 0.5 - (0.5 * _1137.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _787 + 7;\n            vec4 _1171 = fa_light_texel(param_33);\n            if (_1171.z > 0.5)\n            {\n                int param_34 = _787 + 2;\n                int param_35 = _787 + 4;\n                int param_36 = _787 + 5;\n                vec2 param_37 = _1171.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_791 && _1023)\n            {\n                int param_42 = _787 + 6;\n                vec4 _1218 = fa_light_texel(param_42);\n                int param_43 = _787 + 7;\n                vec4 _1223 = fa_light_texel(param_43);\n                bool _1226 = _1218.z > 0.5;\n                bool _1233;\n                if (!_1226)\n                {\n                    _1233 = _1223.z > 0.5;\n                }\n                else\n                {\n                    _1233 = _1226;\n                }\n                if (_1233)\n                {\n                    int param_44 = _787 + 2;\n                    vec4 _1240 = fa_light_texel(param_44);\n                    vec3 _1244 = normalize(_1240.xyz);\n                    int param_45 = _787 + 4;\n                    vec4 _1249 = fa_light_texel(param_45);\n                    int param_46 = _787 + 5;\n                    vec4 _1254 = fa_light_texel(param_46);\n                    if (_1226)\n                    {\n                        vec3 _1262 = -to_light;\n                        float _1269 = _1240.w;\n                        float _1285 = 0.5 / max(dot(_1262, _1244) * (sqrt(max(1.0 - (_1269 * _1269), 0.0)) / max(_1269, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1218.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1262, _1249.xyz) * _1285), 0.5 - (dot(_1262, _1254.xyz) * _1285));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1223.z > 0.5)\n                    {\n                        vec2 param_49 = _1223.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1244;\n                        vec3 param_52 = _1249.xyz;\n                        vec3 param_53 = _1254.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6468 = _800.xyz * atten;\n    if (_791)\n    {\n        _6468 *= fa_light_tint;\n    }\n    int _1353;\n    if (_817)\n    {\n        _1353 = 0;\n    }\n    else\n    {\n        _1353 = ((_803 > 1.5) && (_803 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6468, atten, 1.0, dist, _1353);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3327 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3330 = _3327.w > 0.5;\n    bool _3340;\n    if (_3330)\n    {\n        _3340 = abs(d - _3327.x) <= tol;\n    }\n    else\n    {\n        _3340 = _3330;\n    }\n    if (_3340)\n    {\n        best = min(best, mod(floor(_3327.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2142 = fa_shadow_depth(param, param_1);\n    float _2146;\n    if (conv.x < 0.5)\n    {\n        _2146 = _2142;\n    }\n    else\n    {\n        _2146 = (conv.y * conv.z) / (conv.z - (_2142 * (conv.z - conv.y)));\n    }\n    return _2146;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2192 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2198 = vec2(cos(_2192), sin(_2192));\n    vec2 dir = _2198;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2207;\n        if (k < 0.0)\n        {\n            _2207 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2207 = k;\n        }\n        float _2226 = clamp((_2207 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2245 = sqrt((float(i) + 0.5) * 0.0625) * _2226;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2245));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2259 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2259 < (zr - (_2245 * plane)))\n            {\n                sum += _2259;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2287 = sum / cnt;\n        float _2297;\n        if (k < 0.0)\n        {\n            _2297 = (-k) / max(_2287, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2297 = k;\n        }\n        radius = clamp(((max(zr - _2287, 0.0) * unit) * _2297) / texel_m, 1.5, 16.0);\n        dir = _2198;\n    }\n    float lit = 0.0;\n    int _2323 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2323; i_1++)\n    {\n        float _2342 = sqrt((float(i_1) + 0.5) / float(_2323)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2342));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2342 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2323);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2547 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2554;\n    if (!_2547)\n    {\n        _2554 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2554 = _2547;\n    }\n    if (_2554)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2567 = fa_light_texel(param);\n    float _2568 = _2567.x;\n    if (_2568 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2577 = int(_2568 + 0.5);\n    int param_1 = _2577;\n    vec4 _2581 = fa_light_texel(param_1);\n    int param_2 = _2577 + 1;\n    vec4 _2586 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2589 = _2581.y;\n    if (_2589 > 0.0)\n    {\n        float _2606 = 1.0 - smoothstep(0.75 * _2589, _2589, length(world - fa_shadows[27].xyz));\n        fade = _2606;\n        if (_2606 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2581.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2630 = (_2577 + 2) + (face * 6);\n    int param_4 = _2630;\n    int param_5 = _2630 + 1;\n    int param_6 = _2630 + 3;\n    vec4 _2644 = fa_light_texel(param_6);\n    int param_7 = _2630 + 4;\n    vec4 _2649 = fa_light_texel(param_7);\n    int param_8 = _2630 + 5;\n    vec4 _2654 = fa_light_texel(param_8);\n    float _2666 = _2654.x * max(dot(_2644, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2671 = clamp(dot(n, l), 0.0, 1.0);\n    float _2694 = clamp(dot(n, _2644.xyz), -1.0, 1.0);\n    float _2713 = min(sqrt(1.0 - (_2694 * _2694)) / max(abs(dot(n, world - lpos)) / max(dot(_2644, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2716 = _2586.y;\n    float _2718;\n    if (_2716 > 0.0)\n    {\n        _2718 = _2716;\n    }\n    else\n    {\n        _2718 = 1.5 * _2666;\n    }\n    vec4 _2738 = vec4(world + (n * (_2718 * sqrt(1.0 - (_2671 * _2671)))), 1.0);\n    float _2742 = dot(_2644, _2738);\n    float _2745 = _2654.y;\n    if (_2742 < _2745)\n    {\n        return 1.0;\n    }\n    vec2 _2760 = vec2(dot(fa_light_texel(param_4), _2738), dot(fa_light_texel(param_5), _2738)) / vec2(_2742);\n    float _2762 = _2760.x;\n    bool _2765 = _2762 < _2649.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > _2649.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2760.y < _2649.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2760.y > _2649.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    if (_2792)\n    {\n        return 1.0;\n    }\n    float _2798 = _2586.x;\n    float _2800;\n    if (_2798 > 0.0)\n    {\n        _2800 = _2798;\n    }\n    else\n    {\n        _2800 = 1.5 * _2666;\n    }\n    vec2 param_9 = _2760;\n    vec4 param_10 = _2649;\n    float param_11 = _2742 - (_2800 * (1.0 + (0.5 * _2713)));\n    float param_12 = _2666;\n    float param_13 = 1.0;\n    float param_14 = _2654.z * 0.25;\n    float param_15 = (_2666 * min(_2713, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2745, _2654.z);\n    int param_17 = int(_2581.z + 0.5);\n    float param_18 = _2581.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3360 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3366;\n    if (_3360)\n    {\n        _3366 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3366 = _3360;\n    }\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    if (_3372)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3384 = fa_light_texel(param);\n        float _3385 = _3384.z;\n        if (_3385 > 0.5)\n        {\n            traced = true;\n            float _3398 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3404 = ((0.00200000009499490261077880859375 * _3398) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3410 = vec4(world, 1.0);\n            float _3415 = dot(fa_mesh_fs_params[28], _3410);\n            if (_3415 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3432 = vec2(dot(fa_mesh_fs_params[26], _3410), dot(fa_mesh_fs_params[27], _3410)) / vec2(_3415);\n                float _3437 = (_3432.x * 0.5) + 0.5;\n                float _3441;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3441 = (_3432.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3441 = 0.5 - (_3432.y * 0.5);\n                }\n                bool _3457 = _3437 >= 0.0;\n                bool _3463;\n                if (_3457)\n                {\n                    _3463 = _3437 < 1.0;\n                }\n                else\n                {\n                    _3463 = _3457;\n                }\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3441 >= 0.0;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3441 < 1.0;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                if (_3475)\n                {\n                    ivec2 _3482 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3493 = clamp(ivec2(vec2(_3437, _3441) * fa_mesh_fs_params[24].zw), ivec2(0), _3482 - ivec2(1));\n                    float _3497;\n                    if (_3385 < 1.5)\n                    {\n                        _3497 = 1.0;\n                    }\n                    else\n                    {\n                        _3497 = (_3385 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3512 = texelFetch(fa_screen_tex_fa_shadow_smp, _3493, 0);\n                    bool _3515 = _3512.w > 0.5;\n                    bool _3525;\n                    if (_3515)\n                    {\n                        _3525 = abs(_3398 - _3512.x) <= _3404;\n                    }\n                    else\n                    {\n                        _3525 = _3515;\n                    }\n                    if (_3525)\n                    {\n                        best = mod(floor(_3512.z / _3497), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3493 + ivec2(-1);\n                        ivec2 param_2 = _3482;\n                        float param_3 = _3398;\n                        float param_4 = _3404;\n                        float param_5 = _3497;\n                        float param_6 = best;\n                        float _3551 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3551;\n                        ivec2 param_7 = _3493 + ivec2(0, -1);\n                        ivec2 param_8 = _3482;\n                        float param_9 = _3398;\n                        float param_10 = _3404;\n                        float param_11 = _3497;\n                        float param_12 = _3551;\n                        float _3566 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3566;\n                        ivec2 param_13 = _3493 + ivec2(1, -1);\n                        ivec2 param_14 = _3482;\n                        float param_15 = _3398;\n                        float param_16 = _3404;\n                        float param_17 = _3497;\n                        float param_18 = _3566;\n                        float _3581 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3581;\n                        ivec2 param_19 = _3493 + ivec2(-1, 0);\n                        ivec2 param_20 = _3482;\n                        float param_21 = _3398;\n                        float param_22 = _3404;\n                        float param_23 = _3497;\n                        float param_24 = _3581;\n                        float _3596 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3596;\n                        ivec2 param_25 = _3493 + ivec2(1, 0);\n                        ivec2 param_26 = _3482;\n                        float param_27 = _3398;\n                        float param_28 = _3404;\n                        float param_29 = _3497;\n                        float param_30 = _3596;\n                        float _3611 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3611;\n                        ivec2 param_31 = _3493 + ivec2(-1, 1);\n                        ivec2 param_32 = _3482;\n                        float param_33 = _3398;\n                        float param_34 = _3404;\n                        float param_35 = _3497;\n                        float param_36 = _3611;\n                        float _3626 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3626;\n                        ivec2 param_37 = _3493 + ivec2(0, 1);\n                        ivec2 param_38 = _3482;\n                        float param_39 = _3398;\n                        float param_40 = _3404;\n                        float param_41 = _3497;\n                        float param_42 = _3626;\n                        float _3641 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3641;\n                        ivec2 param_43 = _3493 + ivec2(1);\n                        ivec2 param_44 = _3482;\n                        float param_45 = _3398;\n                        float param_46 = _3404;\n                        float param_47 = _3497;\n                        float param_48 = _3641;\n                        float _3656 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3656;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3659 = !traced;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    if (_3666)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2085;\n    if (i == 0)\n    {\n        _2085 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2101;\n        if (i == 1)\n        {\n            _2101 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2109;\n            if (i == 2)\n            {\n                _2109 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2109 = fa_shadows[24].w;\n            }\n            _2101 = _2109;\n        }\n        _2085 = _2101;\n    }\n    return _2085;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2388 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2393 = clamp(dot(n, l), 0.0, 1.0);\n    float _2399 = sqrt(1.0 - (_2393 * _2393));\n    float _2407 = min(_2399 / max(_2393, 0.20000000298023223876953125), 4.0);\n    float _2412;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2412 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2412 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2437 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2412 * _2399)), 1.0);\n    float _2444 = _2437.x;\n    bool _2447 = _2444 < fa_shadows[ci * 1 + 16].x;\n    bool _2456;\n    if (!_2447)\n    {\n        _2456 = _2444 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2456 = _2447;\n    }\n    bool _2465;\n    if (!_2456)\n    {\n        _2465 = _2437.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2465 = _2456;\n    }\n    bool _2474;\n    if (!_2465)\n    {\n        _2474 = _2437.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2474 = _2465;\n    }\n    bool _2481;\n    if (!_2474)\n    {\n        _2481 = _2437.z > 1.0;\n    }\n    else\n    {\n        _2481 = _2474;\n    }\n    if (_2481)\n    {\n        return -1.0;\n    }\n    float _2489;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2489 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2489 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2437.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2437.z - ((_2489 * (1.0 + (0.5 * _2407))) / _2388);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2388;\n    float param_5 = _2388 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2407, 3.0)) * 0.5) / _2388;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2867 = int(fa_shadows[25].x + 0.5);\n    if (_2867 < 1)\n    {\n        return 1.0;\n    }\n    float _2882 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2867 - 1;\n    if (_2882 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2894 = _2867 > 1;\n    bool _2901;\n    if (_2894)\n    {\n        _2901 = _2882 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    if (_2901)\n    {\n        ci = 1;\n    }\n    bool _2905 = _2867 > 2;\n    bool _2912;\n    if (_2905)\n    {\n        _2912 = _2882 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        ci = 2;\n    }\n    bool _2916 = _2867 > 3;\n    bool _2923;\n    if (_2916)\n    {\n        _2923 = _2882 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2923 = _2916;\n    }\n    if (_2923)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2934 = min(_2867, 4);\n    float _2975;\n    for (int c = ci; c < _2934; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2954 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2954;\n            break;\n        }\n        if (_2954 < 0.0)\n        {\n            continue;\n        }\n        s = _2954;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2975 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2975 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _2994 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2975, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2882 - (fa_shadow_split_at(param_7) - _2994)) / _2994, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3026;\n        if ((ci + 1) < _2867)\n        {\n            _3026 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3026 = 1.0;\n        }\n        s = mix(s, _3026, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3134 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3140;\n    if (_3134)\n    {\n        _3140 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3140 = _3134;\n    }\n    if (_3140)\n    {\n        float _3154 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3162 = vec4(fa_world_pos, 1.0);\n        float _3168 = dot(fa_mesh_fs_params[28], _3162);\n        if (_3168 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3187 = vec2(dot(fa_mesh_fs_params[26], _3162), dot(fa_mesh_fs_params[27], _3162)) / vec2(_3168);\n            float _3192 = (_3187.x * 0.5) + 0.5;\n            float _3196;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3196 = (_3187.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3196 = 0.5 - (_3187.y * 0.5);\n            }\n            bool _3212 = _3192 >= 0.0;\n            bool _3218;\n            if (_3212)\n            {\n                _3218 = _3192 < 1.0;\n            }\n            else\n            {\n                _3218 = _3212;\n            }\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3196 >= 0.0;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3196 < 1.0;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            if (_3230)\n            {\n                vec4 _3255 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3192, _3196) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3258 = _3255.w > 0.5;\n                bool _3274;\n                if (_3258)\n                {\n                    _3274 = abs(_3154 - _3255.x) <= (((0.00200000009499490261077880859375 * _3154) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3274 = _3258;\n                }\n                if (_3274)\n                {\n                    rt_hit = true;\n                    rt_vis = _3255.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3281 = !rt_hit;\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    if (_3288)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3304;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3304 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3304 = rt_vis;\n        }\n        return _3304;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4034 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4041;\n    if (!_4034)\n    {\n        _4041 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4041 = _4034;\n    }\n    if (_4041)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4054 = fa_light_texel(param);\n    float _4055 = _4054.y;\n    float len = _4055;\n    if (_4055 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4067 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4076 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4067);\n    if (_4076 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4082 = len;\n    float _4085 = min(_4082, 0.89999997615814208984375 * dist);\n    len = _4085;\n    float _4091 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4067);\n    float _4096 = _4091 + (0.5 * _4085);\n    vec3 _4102 = world + (gn * _4091);\n    float _4104 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4166;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4120 = (float(k) + _4104) * 0.083333335816860198974609375;\n        vec3 _4128 = _4102 + (l * (_4120 * len));\n        vec4 _4134 = vec4(_4128, 1.0);\n        float _4139 = dot(fa_mesh_fs_params[28], _4134);\n        if (_4139 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4157 = vec2(dot(fa_mesh_fs_params[26], _4134), dot(fa_mesh_fs_params[27], _4134)) / vec2(_4139);\n        float _4161 = _4157.x * 0.5;\n        float _4162 = _4161 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4166 = (_4157.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4166 = 0.5 - (_4157.y * 0.5);\n        }\n        bool _4182 = _4162 < 0.0;\n        bool _4189;\n        if (!_4182)\n        {\n            _4189 = _4162 >= 1.0;\n        }\n        else\n        {\n            _4189 = _4182;\n        }\n        bool _4196;\n        if (!_4189)\n        {\n            _4196 = _4166 < 0.0;\n        }\n        else\n        {\n            _4196 = _4189;\n        }\n        bool _4203;\n        if (!_4196)\n        {\n            _4203 = _4166 >= 1.0;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        if (_4203)\n        {\n            break;\n        }\n        vec4 _4227 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4162, _4166) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4227.w < 0.5)\n        {\n            continue;\n        }\n        float _4245 = (dot(fa_mesh_fs_params[29].xyz, _4128) + fa_mesh_fs_params[29].w) - _4227.x;\n        if ((_4245 > _4091) && (_4245 < _4096))\n        {\n            occ = max(occ, (1.0 - (_4120 * _4120)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4162, 0.5 - _4161), min(_4166, 1.0 - _4166))));\n        }\n    }\n    return 1.0 - (occ * _4076);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4377 = fa_baked_keep(param);\n    if (_4377 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4403 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6494 = _4403.color;\n    float _6495 = _4403.attenuation;\n    float _6496 = _4403.shadow;\n    bool _4406 = _4403.type == 0;\n    if (_4406 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4403.direction;\n        float _4417 = fa_shadow_factor(param_5, param_6);\n        _6496 = _4417;\n        _6494 *= _4417;\n    }\n    else\n    {\n        bool _4428 = _4403.type != 0;\n        bool _4434;\n        if (_4428)\n        {\n            _4434 = _6495 > 0.0;\n        }\n        else\n        {\n            _4434 = _4428;\n        }\n        if (_4434)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4403.direction;\n            float _4453 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6496 = _4453;\n            _6494 *= _4453;\n        }\n    }\n    bool _4463 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4469;\n    if (_4463)\n    {\n        _4469 = _6495 > 0.0;\n    }\n    else\n    {\n        _4469 = _4463;\n    }\n    if (_4469)\n    {\n        float _4476;\n        if (_4406)\n        {\n            _4476 = 1000000000.0;\n        }\n        else\n        {\n            _4476 = _4403._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4403.direction;\n        float param_18 = _4476;\n        float _4494 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6496 *= _4494;\n        _6494 *= _4494;\n    }\n    float _4507 = _6495;\n    float _4508 = _4507 * _4377;\n    _6495 = _4508;\n    vec3 _4512 = _6494;\n    vec3 _4513 = _4512 * _4377;\n    _6494 = _4513;\n    return LightSample(_4403.direction, _4513, _4508, _6496, _4403._distance, _4403.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4527;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _4527 = 1.0;\n    }\n    else\n    {\n        _4527 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _4527;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3054 = int(fa_shadows[25].x + 0.5);\n    float _3064 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3069 = _3054 > 0;\n    bool _3078;\n    if (_3069)\n    {\n        int param = _3054 - 1;\n        _3078 = _3064 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3078 = _3069;\n    }\n    if (_3078)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3084 = _3054 > 1;\n        bool _3091;\n        if (_3084)\n        {\n            _3091 = _3064 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3091 = _3084;\n        }\n        if (_3091)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3097 = _3054 > 2;\n        bool _3104;\n        if (_3097)\n        {\n            _3104 = _3064 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3104 = _3097;\n        }\n        if (_3104)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3110 = _3054 > 3;\n        bool _3117;\n        if (_3110)\n        {\n            _3117 = _3064 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3117 = _3110;\n        }\n        if (_3117)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _4614 = ivec2(frag) & ivec2(3);\n    int _4617 = _4614.x;\n    int _4620 = _4614.y;\n    int _4621 = _4620 & 1;\n    int _4634 = _4620 >> 1;\n    return (float((4 * ((2 * ((_4617 & 1) ^ _4621)) + _4621)) + ((2 * ((_4617 >> 1) ^ _4634)) + _4634)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _4657 = fa_mesh_fs_params[54].z > 0.5;\n    if (_4657)\n    {\n        vec3 param = c;\n        vec3 _4662 = fa_linear_to_srgb(param);\n        c = _4662;\n    }\n    float _4667 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _4672;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _4672 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4672 = 0.5;\n    }\n    c = floor((c * _4667) + vec3(_4672)) / vec3(_4667);\n    if (_4657)\n    {\n        vec3 param_2 = c;\n        vec3 _4698 = fa_srgb_to_linear(param_2);\n        c = _4698;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6285 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6285 = -_6285;\n    }\n    vec2 param = fa_uv;\n    vec2 _5824 = fa_retro_uv(param);\n    vec3 _5834 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n    Surface _5842 = fa_standard_surface(param_2);\n    vec3 _6316 = _5842.albedo;\n    float _6317 = _5842.alpha;\n    vec3 _6318 = _5842.normal;\n    float _6319 = _5842.metallic;\n    float _6320 = _5842.roughness;\n    float _6321 = _5842.occlusion;\n    vec3 _6322 = _5842.emission;\n    float _6323 = _5842.clearcoat;\n    float _6324 = _5842.clearcoat_roughness;\n    vec3 _6325 = _5842.sheen_color;\n    float _6326 = _5842.sheen_roughness;\n    float _6327 = _5842.anisotropy;\n    float _6328 = _5842.anisotropy_rotation;\n    float _6329 = _5842.specular;\n    float _6330 = _5842.ior;\n    vec3 _6331 = _5842.specular_color;\n    float _6332 = _5842.transmission;\n    float _6333 = _5842.thickness;\n    vec3 _6334 = _5842.attenuation_color;\n    float _6335 = _5842.attenuation_distance;\n    float _6336 = _5842.hair;\n    float _6337 = _5842.hair_shift;\n    float _6338 = _5842.hair_secondary_shift;\n    vec3 _6339 = _5842.hair_secondary_color;\n    float _6340 = _5842.hair_wrap;\n    vec2 _6341 = _5842.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n    Surface param_4 = _5842;\n    surface(param_3, param_4);\n    _6316 = param_4.albedo;\n    _6317 = param_4.alpha;\n    _6318 = param_4.normal;\n    _6319 = param_4.metallic;\n    _6320 = param_4.roughness;\n    _6321 = param_4.occlusion;\n    _6322 = param_4.emission;\n    _6323 = param_4.clearcoat;\n    _6324 = param_4.clearcoat_roughness;\n    _6325 = param_4.sheen_color;\n    _6326 = param_4.sheen_roughness;\n    _6327 = param_4.anisotropy;\n    _6328 = param_4.anisotropy_rotation;\n    _6329 = param_4.specular;\n    _6330 = param_4.ior;\n    _6331 = param_4.specular_color;\n    _6332 = param_4.transmission;\n    _6333 = param_4.thickness;\n    _6334 = param_4.attenuation_color;\n    _6335 = param_4.attenuation_distance;\n    _6336 = param_4.hair;\n    _6337 = param_4.hair_shift;\n    _6338 = param_4.hair_secondary_shift;\n    _6339 = param_4.hair_secondary_color;\n    _6340 = param_4.hair_wrap;\n    _6341 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6285;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6316 = param_7;\n    _6318 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6316;\n    }\n    else\n    {\n        vec3 _5881 = _6318;\n        vec3 _5882 = normalize(_5881);\n        _6318 = _5882;\n        vec3 param_9 = _5882;\n        vec3 lit = (fa_indirect_diffuse(param_9) * _6316) * _6321;\n        int _5901 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5901; ln++)\n        {\n            int param_10 = ln;\n            int _5914 = fa_cl_light(param_10);\n            int param_11 = _5914;\n            if (fa_baked_keep(param_11) <= 0.0)\n            {\n                continue;\n            }\n            int param_12 = _5914;\n            vec3 param_13 = fa_world_pos;\n            vec3 param_14 = _6285;\n            LightSample _5930 = fa_light_shadowed(param_12, param_13, param_14);\n            SurfaceInput param_15 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n            Surface param_16 = Surface(_6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334, _6335, _6336, _6337, _6338, _6339, _6340, _6341);\n            LightSample param_17 = _5930;\n            lit += light(param_15, param_16, param_17);\n        }\n        result = lit;\n    }\n    vec3 _5945 = result;\n    vec3 _5946 = _5945 + _6322;\n    result = _5946;\n    vec3 param_18 = _5946;\n    vec3 param_19 = fa_world_pos;\n    result = fa_shadow_debug(param_18, param_19);\n    bool _5955 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5962;\n    if (!_5955)\n    {\n        _5962 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5962 = _5955;\n    }\n    if (_5962)\n    {\n        vec3 _5971 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5977 = dot(_5971, fa_mesh_fs_params[9].xyz);\n        bool _5981 = fa_mesh_fs_params[9].w > 0.5;\n        float _5982;\n        if (_5981)\n        {\n            _5982 = _5977;\n        }\n        else\n        {\n            _5982 = length(_5971);\n        }\n        float _5994 = _5982 - fa_mesh_fs_params[8].x;\n        if (_5994 > 0.0)\n        {\n            float _6003 = fa_mesh_fs_params[7].w * _5994;\n            float tau = _6003 * _6003;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6019;\n                if (_5981)\n                {\n                    _6019 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5977);\n                }\n                else\n                {\n                    _6019 = fa_mesh_fs_params[0].y;\n                }\n                float _6040 = mix(_6019, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5982, 0.0, 1.0));\n                float _6044 = fa_world_pos.y - _6040;\n                float _6049 = _6040 - fa_mesh_fs_params[8].z;\n                float _6054 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6057 = _6049 <= 0.0;\n                bool _6058 = !_6057;\n                bool _6064;\n                if (_6058)\n                {\n                    _6064 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6064 = _6057;\n                }\n                float _6065;\n                if (_6064)\n                {\n                    _6065 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6065 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6049, 80.0));\n                }\n                bool _6092;\n                if (_6058)\n                {\n                    _6092 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6092 = _6057;\n                }\n                float _6093;\n                if (_6092)\n                {\n                    _6093 = fa_mesh_fs_params[8].y * _6049;\n                }\n                else\n                {\n                    _6093 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6049, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6118 = _6054 <= 0.0;\n                bool _6125;\n                if (!_6118)\n                {\n                    _6125 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6125 = _6118;\n                }\n                float _6126;\n                if (_6125)\n                {\n                    _6126 = fa_mesh_fs_params[8].y * _6054;\n                }\n                else\n                {\n                    _6126 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6054, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6153;\n                if (abs(_6044) < 0.001000000047497451305389404296875)\n                {\n                    _6153 = _6065;\n                }\n                else\n                {\n                    _6153 = (_6126 - _6093) / _6044;\n                }\n                tau += (_5994 * max(_6153, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_5982 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_20 = result;\n        vec3 _6223 = fa_retro_depth(param_20);\n        result = _6223;\n    }\n    fa_frag_color = vec4(result, _6317);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_48",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_443",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2095",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "inst_name": "_4533",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _284 = int(fa_skin[0].y);\n    if (_284 < 0)\n    {\n        return;\n    }\n    int param = _284;\n    vec4 _293 = fa_pal_texel(param);\n    int _299 = min(int(_293.x), 64);\n    int _303 = int(_293.y);\n    int _308 = max(int(_293.z), 1);\n    int _312 = int(_293.w);\n    int _315 = _312 & 1;\n    int _316 = 1 + _315;\n    int _320 = _316 + ((_312 >> 1) & 1);\n    if (gl_VertexID >= _303)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _360;\n    for (int i = 0; i < _299; i++)\n    {\n        int param_1 = (_284 + 1) + (i >> 1);\n        vec4 _355 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _360 = _355.xy;\n        }\n        else\n        {\n            _360 = _355.zw;\n        }\n        int _378 = ((int(_360.x) * _303) + gl_VertexID) * _320;\n        int param_2 = _378;\n        int param_3 = _308;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _360.y);\n        if (shading)\n        {\n            if (_315 != 0)\n            {\n                int param_4 = _378 + 1;\n                int param_5 = _308;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _360.y);\n            }\n            if ((_312 & 2) != 0)\n            {\n                int param_6 = _378 + _316;\n                int param_7 = _308;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _360.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _437 = tangent;\n    vec3 _439 = _437.xyz + dt;\n    tangent.x = _439.x;\n    tangent.y = _439.y;\n    tangent.z = _439.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _174 = cross(model[1].xyz, model[2].xyz);\n    float _178 = (dot(model[0].xyz, _174) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_174 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _178, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _178), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _81 = fa_mesh_vs_params[11].x > 0.0;\n    bool _89;\n    if (_81)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _81;\n    }\n    if (_89)\n    {\n        vec2 _103 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        vec2 _119 = (floor(((_104.xy / vec2(_107)) * _103) + vec2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _131;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _604 = _471.world_pos;\n    fa_world_pos = _604;\n    fa_world_normal = _471.world_normal;\n    fa_world_tangent = _471.world_tangent;\n    fa_vertex_color = _471.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_604, 1.0);\n    vec4 _500 = fa_retro_snap(param_6);\n    vec2 param_7 = _471.uv;\n    vec4 param_8 = _500;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _500;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _4598;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _4598 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4598 = uv;\n    }\n    return _4598;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1371 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1378;\n    if (!_1371)\n    {\n        _1378 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1378 = _1371;\n    }\n    bool _1386;\n    if (!_1378)\n    {\n        _1386 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1393;\n    if (!_1386)\n    {\n        _1393 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1393 = _1386;\n    }\n    bool _1400;\n    if (!_1393)\n    {\n        _1400 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1400 = _1393;\n    }\n    if (_1400)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1410 = vec4(world_pos, 1.0);\n    float _1416 = dot(fa_mesh_fs_params[16], _1410);\n    if (!(_1416 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1438 = vec2(dot(fa_mesh_fs_params[14], _1410), dot(fa_mesh_fs_params[15], _1410)) / vec2(_1416);\n    int _1442 = int(fa_mesh_fs_params[18].x);\n    int _1446 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1446) + clamp(int(floor(((_1438.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1446 - 1)) * _1442)) + clamp(int(floor(((_1438.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1442 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1522 = fa_cluster_texel(param);\n    return ivec2(int(_1522.x), int(_1522.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4322 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4325 = fwidth(_4322);\n    bool _4328 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4335;\n    if (!_4328)\n    {\n        _4335 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4335 = _4328;\n    }\n    if (_4335)\n    {\n        fa_rt_slope = min(1.5 * _4325, 0.100000001490116119384765625 * _4322);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4351 = fa_cluster_lookup(param);\n    fa_cl_slot = _4351.x;\n    fa_cl_local = _4351.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4582 = fa_linear_to_srgb(param);\n        c = _4582;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4590 = fa_srgb_to_linear(param_1);\n            c = _4590;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _326;\n    if (i.front_facing)\n    {\n        _326 = i.world_normal;\n    }\n    else\n    {\n        _326 = -i.world_normal;\n    }\n    vec3 _350 = normalize(i.world_tangent.xyz - (_326 * dot(_326, i.world_tangent.xyz)));\n    vec3 _377 = normalize(((_350 * m.x) + ((cross(_326, _350) * i.world_tangent.w) * m.y)) + (_326 * m.z));\n    vec3 _380;\n    if (i.front_facing)\n    {\n        _380 = _377;\n    }\n    else\n    {\n        _380 = -_377;\n    }\n    return _380;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4730 = fa_tex_fix(param_2, param_3);\n    vec4 _6718 = base_t;\n    _6718.x = _4730.x;\n    _6718.y = _4730.y;\n    _6718.z = _4730.z;\n    base_t = _6718;\n    vec4 _4744 = (_6718 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6514 = i.world_normal;\n    vec2 _6537 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4780 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_4780 * 2.0) - vec3(1.0);\n        bool _4787 = fa_mesh_fs_params[57].w > 0.5;\n        bool _4794;\n        if (_4787)\n        {\n            _4794 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _4794 = _4787;\n        }\n        if (_4794)\n        {\n            _6537 = m.xy;\n        }\n        else\n        {\n            vec3 _4803 = m;\n            vec2 _4805 = _4803.xy * fa_mesh_fs_params[6].x;\n            vec3 _6726 = _4803;\n            _6726.x = _4805.x;\n            _6726.y = _4805.y;\n            m = _6726;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _6726;\n            _6514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4835 = fa_tex_fix(param_12, param_13);\n    vec4 _6729 = mrt;\n    _6729.x = _4835.x;\n    _6729.y = _4835.y;\n    _6729.z = _4835.z;\n    mrt = _6729;\n    vec4 _4865 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4865.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4876 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4908 = fa_tex_fix(param_20, param_21);\n    float _6519 = fa_mesh_fs_params[20].x;\n    float _6520 = fa_mesh_fs_params[20].y;\n    float _6523 = fa_mesh_fs_params[20].z;\n    float _6522 = fa_mesh_fs_params[21].w;\n    float _6525 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6519 *= _4876.y;\n            _6520 *= _4876.z;\n            _6522 *= _4865.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6523 *= mrt.x;\n            _6525 *= mrt.w;\n        }\n    }\n    return Surface(_4744.xyz, _4744.w, _6514, clamp(fa_mesh_fs_params[5].x * _4835.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4835.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4876.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4908), _6519, _6520, fa_mesh_fs_params[21].xyz, _6522, _6523, fa_mesh_fs_params[20].w, _6525, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _6537);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1602 = rect.zw - rect.xy;\n    vec2 _1606 = _1602 * atlas;\n    vec2 _1610 = ddx * _1606;\n    vec2 _1614 = ddy * _1606;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1602), clamp(0.5 * log2(max(max(dot(_1610, _1610), dot(_1614, _1614)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1647 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return;\n    }\n    vec3 _1660 = dFdx(world_pos);\n    vec3 _1663 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1667 = fa_cluster_texel(param);\n    int _1671 = int(_1667.w);\n    if (_1671 < 1)\n    {\n        return;\n    }\n    int _1681 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1681;\n    vec4 _1685 = fa_light_texel(param_1);\n    vec2 _1688 = _1685.yz;\n    int _1692 = int(_1685.w);\n    int param_2 = _1681 + 1;\n    vec4 _1697 = fa_light_texel(param_2);\n    float _1698 = _1697.x;\n    int _1704 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1708 = int(_1667.z);\n    vec3 _1973;\n    for (int k = 0; k < _1671; k++)\n    {\n        int _1721 = _1708 + k;\n        int param_3 = _1692 + (_1721 >> 2);\n        int _1738 = (_1681 + 2) + (int(fa_light_texel(param_3)[_1721 & 3]) * 7);\n        int param_4 = _1738 + 6;\n        vec4 _1743 = fa_light_texel(param_4);\n        if (((int(_1743.w + 0.5) >> _1704) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1738;\n        vec4 _1758 = fa_light_texel(param_5);\n        int param_6 = _1738 + 1;\n        vec4 _1763 = fa_light_texel(param_6);\n        int param_7 = _1738 + 2;\n        vec4 _1768 = fa_light_texel(param_7);\n        vec3 _1771 = _1758.xyz;\n        float _1776 = dot(_1771, world_pos) + _1758.w;\n        vec3 _1778 = _1763.xyz;\n        float _1783 = dot(_1778, world_pos) + _1763.w;\n        vec3 _1785 = _1768.xyz;\n        float _1790 = dot(_1785, world_pos) + _1768.w;\n        bool _1795 = abs(_1776) > 0.5;\n        bool _1803;\n        if (!_1795)\n        {\n            _1803 = abs(_1783) > 0.5;\n        }\n        else\n        {\n            _1803 = _1795;\n        }\n        bool _1811;\n        if (!_1803)\n        {\n            _1811 = abs(_1790) > 0.5;\n        }\n        else\n        {\n            _1811 = _1803;\n        }\n        if (_1811)\n        {\n            continue;\n        }\n        float _1826 = clamp(dot(geo_normal, normalize(_1785)) * _1743.z, 0.0, 1.0);\n        if (_1826 <= 0.0)\n        {\n            continue;\n        }\n        float _1846 = (clamp((0.5 - abs(_1790)) * 10.0, 0.0, 1.0) * _1826) * _1743.x;\n        vec2 _1854 = vec2(_1776 + 0.5, 0.5 - _1783);\n        vec2 _1864 = vec2(dot(_1771, _1660), dot(_1778, _1660));\n        vec2 _1874 = vec2(dot(_1771, _1663), dot(_1778, _1663));\n        int param_8 = _1738 + 5;\n        vec4 _1879 = fa_light_texel(param_8);\n        int param_9 = _1738 + 3;\n        vec4 _1884 = fa_light_texel(param_9);\n        int param_10 = _1738 + 4;\n        vec4 _1889 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1879.xyz;\n        bool _1899 = _1884.z > _1884.x;\n        if (_1899)\n        {\n            vec4 param_11 = _1884;\n            vec2 param_12 = _1854;\n            vec2 param_13 = _1688;\n            vec2 param_14 = _1864;\n            vec2 param_15 = _1874;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1698 > 0.5) && (_1698 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1925 = fa_dc_to_linear(param_16);\n                vec4 _6614 = tx;\n                _6614.x = _1925.x;\n                _6614.y = _1925.y;\n                _6614.z = _1925.z;\n                tx = _6614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1846 * tex_a) * _1879.w, 0.0, 1.0)));\n        if (_1889.z > _1889.x)\n        {\n            vec4 param_17 = _1889;\n            vec2 param_18 = _1854;\n            vec2 param_19 = _1688;\n            vec2 param_20 = _1864;\n            vec2 param_21 = _1874;\n            vec4 _1969 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1698 > 1.5)\n            {\n                vec3 param_22 = _1969.xyz;\n                vec3 _1979 = fa_dc_to_srgb(param_22);\n                _1973 = _1979;\n            }\n            else\n            {\n                _1973 = _1969.xyz;\n            }\n            vec3 _1988 = (_1973 * 2.0) - vec3(1.0);\n            vec2 _1993 = _1988.xy * _1743.y;\n            vec3 _2015 = (normalize(_1771) * _1993.x) + (normalize(_1778) * _1993.y);\n            vec3 _2018 = normalize(normal);\n            normal = normalize(mix(_2018, normalize((_2018 * max(_1988.z, 0.0500000007450580596923828125)) + (_2015 - (_2018 * dot(_2018, _2015)))), vec3(clamp(_1846 * (_1899 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3785 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3785;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3894 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3900 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3894 > 0.0005000000237487256526947021484375)\n    {\n        if (_3900)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3894;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3894;\n        }\n    }\n    bool _3952 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3952)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3983 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3983)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3900 || _3952) || _3983)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3805 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3808 = _3805.x;\n    float _3810 = _3805.z;\n    vec2 e = vec2(_3808, _3810);\n    if (_3805.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3810)) * ((_3808 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3808)) * ((_3810 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _5038 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _5043 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _5048 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _5053 = fa_light_texel(param_3);\n    bool _5056 = _5053.z < 0.5;\n    bool _5064;\n    if (!_5056)\n    {\n        _5064 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _5064 = _5056;\n    }\n    if (_5064)\n    {\n        return vec3(0.0);\n    }\n    float _5071 = max(_5038.w, 9.9999997473787516355514526367188e-05);\n    vec3 _5074 = _5043.xyz;\n    vec3 _5078 = _5038.xyz;\n    vec3 _5082 = (fa_world_pos - _5078) / vec3(_5071);\n    vec3 _5091 = min(_5082 + vec3(0.5), (_5074 - vec3(0.5)) - _5082);\n    float _5100 = min(_5091.x, min(_5091.y, _5091.z));\n    if (!(_5100 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _5115 = _5074 - vec3(1.0);\n    vec3 _5116 = clamp(_5082, vec3(0.0), _5115);\n    vec3 _5124 = min(floor(_5116), max(_5074 - vec3(2.0), vec3(0.0)));\n    vec3 _5128 = _5116 - _5124;\n    vec3 _5140 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _5071));\n    int _5145 = int(_5048.y + 0.5);\n    float _5150 = 0.3257350027561187744140625 * n.y;\n    float _5154 = 0.3257350027561187744140625 * n.z;\n    float _5158 = 0.3257350027561187744140625 * n.x;\n    float _5165 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5172 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5181 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5188 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5201 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5208 = 8 + int(_5053.w);\n    float _5235;\n    float _5248;\n    float _5262;\n    for (int k = 0; k < _5208; k++)\n    {\n        float _5221 = float(k & 1);\n        float _5225 = float((k >> 1) & 1);\n        float _5229 = float((k >> 2) & 1);\n        if (_5221 > 0.5)\n        {\n            _5235 = _5128.x;\n        }\n        else\n        {\n            _5235 = 1.0 - _5128.x;\n        }\n        if (_5225 > 0.5)\n        {\n            _5248 = _5128.y;\n        }\n        else\n        {\n            _5248 = 1.0 - _5128.y;\n        }\n        if (_5229 > 0.5)\n        {\n            _5262 = _5128.z;\n        }\n        else\n        {\n            _5262 = 1.0 - _5128.z;\n        }\n        float _5272 = (_5235 * _5248) * _5262;\n        if (!(_5272 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5285 = min(_5124 + vec3(_5221, _5225, _5229), _5115);\n        int _5305 = int(((_5048.x + _5285.x) + (_5043.x * (_5285.y + (_5043.y * _5285.z)))) + 0.5);\n        vec2 _5320 = vec2(float(_5305 % _5145) * 10.0, 1024.0 + (float(_5305 / _5145) * 11.0));\n        vec2 param_4 = _5320 + vec2(9.5, 10.5);\n        vec4 _5328 = fa_gi_fetch(param_4);\n        bool _5331 = _5328.y < 0.5;\n        bool _5340;\n        if (!_5331)\n        {\n            _5340 = _5328.x > _5053.y;\n        }\n        else\n        {\n            _5340 = _5331;\n        }\n        if (_5340)\n        {\n            continue;\n        }\n        vec3 _5352 = _5140 - (_5078 + (_5285 * _5071));\n        float _5355 = length(_5352);\n        vec3 _5361 = _5352 / vec3(max(_5355, 9.9999997473787516355514526367188e-05));\n        float _5371 = max(9.9999997473787516355514526367188e-05, (dot(-_5361, n) + 1.0) * 0.5);\n        float w = _5272 * (_5371 * _5371);\n        vec3 param_5 = _5361;\n        vec2 param_6 = (_5320 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5391 = fa_gi_fetch(param_6);\n        float _5398 = _5355 / max(_5048.z, 9.9999997473787516355514526367188e-05);\n        float _5401 = _5391.x;\n        if (_5398 > _5401)\n        {\n            float _5414 = max(_5391.y - (_5401 * _5401), 0.0);\n            float _5419 = _5398 - _5401;\n            float _5428 = _5414 / max(_5414 + (_5419 * _5419), 9.9999999600419720025001879548654e-13);\n            w *= ((_5428 * _5428) * _5428);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5320 + vec2(0.5, 10.5);\n        vec2 param_8 = _5320 + vec2(1.5, 10.5);\n        vec2 param_9 = _5320 + vec2(2.5, 10.5);\n        vec2 param_10 = _5320 + vec2(3.5, 10.5);\n        vec2 param_11 = _5320 + vec2(4.5, 10.5);\n        vec2 param_12 = _5320 + vec2(5.5, 10.5);\n        vec2 param_13 = _5320 + vec2(6.5, 10.5);\n        vec2 param_14 = _5320 + vec2(7.5, 10.5);\n        vec2 param_15 = _5320 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _5150)) + (fa_gi_fetch(param_9).xyz * _5154)) + (fa_gi_fetch(param_10).xyz * _5158)) + (fa_gi_fetch(param_11).xyz * _5165)) + (fa_gi_fetch(param_12).xyz * _5172)) + (fa_gi_fetch(param_13).xyz * _5181)) + (fa_gi_fetch(param_14).xyz * _5188)) + (fa_gi_fetch(param_15).xyz * _5201)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_5100 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5556;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5556 = _5053.x;\n    }\n    else\n    {\n        _5556 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_5048.w * _5556);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5580 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5585 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5590 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5590) && (k < 8); k++)\n    {\n        int param = _5585 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5580;\n        vec3 _5615 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5620 = param_3 * left;\n        acc += (_5615 * _5620);\n        left -= _5620;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5649 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5649;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5691 = vec4(fa_world_pos, 1.0);\n        vec2 _5710 = vec2(dot(fa_mesh_fs_params[26], _5691), dot(fa_mesh_fs_params[27], _5691)) / vec2(max(dot(fa_mesh_fs_params[28], _5691), 9.9999997473787516355514526367188e-05));\n        float _5719;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5719 = (_5710.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5719 = 0.5 - (_5710.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5710.x * 0.5) + 0.5, _5719) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4292;\n    if (fa_lm.z > 0.5)\n    {\n        _4292 = 0.0;\n    }\n    else\n    {\n        _4292 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4303 = _4292 < 1.0;\n    bool _4309;\n    if (_4303)\n    {\n        int param = li;\n        _4309 = fa_light_baked(param);\n    }\n    else\n    {\n        _4309 = _4303;\n    }\n    return _4309 ? _4292 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _621 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _634 = (c - (ru * hx)) - p;\n        vec3 _640 = ru * (2.0 * hx);\n        float _646 = max(dot(_640, _640), 9.9999999392252902907785028219223e-09);\n        float _650 = dot(_634, _640);\n        float t = clamp((-_650) / _646, 0.0, 1.0);\n        if (_621)\n        {\n            float _665 = dot(r, _640);\n            float _671 = _646 - (_665 * _665);\n            if (abs(_671) > (9.9999997473787516355514526367188e-06 * _646))\n            {\n                t = clamp(((dot(r, _634) * _665) - _650) / _671, 0.0, 1.0);\n            }\n        }\n        return (p + _634) + (_640 * t);\n    }\n    vec3 q = p;\n    float _703 = dot(r, axis);\n    bool _711;\n    if (_621)\n    {\n        _711 = abs(_703) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _711 = _621;\n    }\n    if (_711)\n    {\n        float _721 = dot(c - p, axis) / _703;\n        if (_721 > 0.0)\n        {\n            q = p + (r * _721);\n        }\n    }\n    vec3 _734 = q - c;\n    vec2 xy = vec2(dot(_734, ru), dot(_734, uu));\n    if (shape > 0.5)\n    {\n        float _749 = length(xy);\n        if (_749 > hx)\n        {\n            xy *= (hx / _749);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _541 = dot(d, right);\n    float _545 = dot(d, up);\n    float _556;\n    if (((_541 * _541) + (_545 * _545)) > 1.0000000133514319600180897396058e-10)\n    {\n        _556 = atan(_545, _541) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _556 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_556 - floor(_556)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _392 = abs(d);\n    float _394 = _392.x;\n    float _396 = _392.y;\n    bool _397 = _394 >= _396;\n    bool _405;\n    if (_397)\n    {\n        _405 = _394 >= _392.z;\n    }\n    else\n    {\n        _405 = _397;\n    }\n    int _406;\n    if (_405)\n    {\n        _406 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _420;\n        if (_396 >= _392.z)\n        {\n            _420 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _420 = (d.z > 0.0) ? 4 : 5;\n        }\n        _406 = _420;\n    }\n    return _406;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _787 = fa_light_base(param);\n    bool _791 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _787;\n    vec4 _795 = fa_light_texel(param_1);\n    int param_2 = _787 + 1;\n    vec4 _800 = fa_light_texel(param_2);\n    float _803 = _800.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _815 = _791 && (_803 > 2.5);\n    fa_light_is_area = _815;\n    bool _817 = _803 < 0.5;\n    vec3 l;\n    if (_817)\n    {\n        l = normalize(_795.xyz);\n        if (_791)\n        {\n            int param_3 = _787 + 6;\n            vec4 _831 = fa_light_texel(param_3);\n            if (_831.z > 0.5)\n            {\n                int param_4 = _787 + 4;\n                vec4 _841 = fa_light_texel(param_4);\n                int param_5 = _787 + 5;\n                vec4 _846 = fa_light_texel(param_5);\n                vec2 param_6 = _831.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _841.xyz) * _841.w, (-dot(world_pos, _846.xyz)) * _846.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _876 = _795.xyz;\n        vec3 _878 = _876 - world_pos;\n        vec3 to_light = _878;\n        float _881 = length(_878);\n        float reach = _881;\n        bool front = true;\n        if (_815)\n        {\n            int param_8 = _787 + 7;\n            reach = max(_881 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _787 + 4;\n            vec4 _905 = fa_light_texel(param_9);\n            int param_10 = _787 + 5;\n            vec4 _910 = fa_light_texel(param_10);\n            int param_11 = _787 + 6;\n            vec4 _915 = fa_light_texel(param_11);\n            float _916 = _915.w;\n            int param_12 = _787 + 2;\n            vec3 _923 = normalize(fa_light_texel(param_12).xyz);\n            bool _925 = _916 > 1.5;\n            bool _933;\n            if (!_925)\n            {\n                _933 = dot(_923, to_light) < 0.0;\n            }\n            else\n            {\n                _933 = _925;\n            }\n            front = _933;\n            vec3 r = vec3(0.0);\n            vec3 _942 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _946 = dot(n, n) > 0.5;\n            bool _954;\n            if (_946)\n            {\n                _954 = dot(_942, _942) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _954 = _946;\n            }\n            if (_954)\n            {\n                r = reflect(-normalize(_942), normalize(n));\n            }\n            vec3 param_13 = _876;\n            vec3 param_14 = _923;\n            vec3 param_15 = _905.xyz;\n            vec3 param_16 = _910.xyz;\n            float param_17 = _905.w;\n            float param_18 = _910.w;\n            float param_19 = _916;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _990 = length(to_light);\n        dist = _990;\n        l = to_light / vec3(max(_990, 9.9999997473787516355514526367188e-05));\n        float _1004 = reach / max(_795.w, 0.001000000047497451305389404296875);\n        float _1010 = clamp(1.0 - (_1004 * _1004), 0.0, 1.0);\n        float _1012;\n        if (front)\n        {\n            _1012 = _1010 * _1010;\n        }\n        else\n        {\n            _1012 = 0.0;\n        }\n        atten = _1012;\n        bool _1023 = _803 < 2.5;\n        if ((_803 > 1.5) && _1023)\n        {\n            int param_22 = _787 + 2;\n            vec4 _1031 = fa_light_texel(param_22);\n            float _1041 = _1031.w;\n            int param_23 = _787 + 3;\n            vec4 _1046 = fa_light_texel(param_23);\n            float _1047 = _1046.x;\n            float cos_inner = _1047;\n            if (_1047 > 1.5)\n            {\n                cos_inner = mix(_1041, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1041, cos_inner, dot(-l, normalize(_1031.xyz)));\n        }\n        if (_791 && (_803 < 1.5))\n        {\n            int param_24 = _787 + 6;\n            vec4 _1071 = fa_light_texel(param_24);\n            if (_1071.z > 0.5)\n            {\n                vec3 _1079 = -to_light;\n                int param_25 = _787 + 4;\n                int param_26 = _787 + 5;\n                vec3 _1093 = fa_light_texel(param_25).xyz;\n                vec3 _1097 = fa_light_texel(param_26).xyz;\n                vec3 _1106 = vec3(dot(_1079, _1093), dot(_1079, _1097), dot(_1079, cross(_1093, _1097)));\n                vec3 param_27 = _1106;\n                int _1110 = fa_cube_face(param_27);\n                int param_28 = _1110;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1137 = vec2(dot(_1106, cross(param_29, param_30)), dot(_1106, param_30)) / vec2(max(dot(_1106, param_29), 9.9999997473787516355514526367188e-05));\n                int _1141 = _1110 / 3;\n                vec2 param_31 = _1071.xy + (vec2(float(_1110 - (_1141 * 3)), float(_1141)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1137.x), 0.5 - (0.5 * _1137.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _787 + 7;\n            vec4 _1171 = fa_light_texel(param_33);\n            if (_1171.z > 0.5)\n            {\n                int param_34 = _787 + 2;\n                int param_35 = _787 + 4;\n                int param_36 = _787 + 5;\n                vec2 param_37 = _1171.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_791 && _1023)\n            {\n                int param_42 = _787 + 6;\n                vec4 _1218 = fa_light_texel(param_42);\n                int param_43 = _787 + 7;\n                vec4 _1223 = fa_light_texel(param_43);\n                bool _1226 = _1218.z > 0.5;\n                bool _1233;\n                if (!_1226)\n                {\n                    _1233 = _1223.z > 0.5;\n                }\n                else\n                {\n                    _1233 = _1226;\n                }\n                if (_1233)\n                {\n                    int param_44 = _787 + 2;\n                    vec4 _1240 = fa_light_texel(param_44);\n                    vec3 _1244 = normalize(_1240.xyz);\n                    int param_45 = _787 + 4;\n                    vec4 _1249 = fa_light_texel(param_45);\n                    int param_46 = _787 + 5;\n                    vec4 _1254 = fa_light_texel(param_46);\n                    if (_1226)\n                    {\n                        vec3 _1262 = -to_light;\n                        float _1269 = _1240.w;\n                        float _1285 = 0.5 / max(dot(_1262, _1244) * (sqrt(max(1.0 - (_1269 * _1269), 0.0)) / max(_1269, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1218.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1262, _1249.xyz) * _1285), 0.5 - (dot(_1262, _1254.xyz) * _1285));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1223.z > 0.5)\n                    {\n                        vec2 param_49 = _1223.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1244;\n                        vec3 param_52 = _1249.xyz;\n                        vec3 param_53 = _1254.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6468 = _800.xyz * atten;\n    if (_791)\n    {\n        _6468 *= fa_light_tint;\n    }\n    int _1353;\n    if (_817)\n    {\n        _1353 = 0;\n    }\n    else\n    {\n        _1353 = ((_803 > 1.5) && (_803 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6468, atten, 1.0, dist, _1353);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3327 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3330 = _3327.w > 0.5;\n    bool _3340;\n    if (_3330)\n    {\n        _3340 = abs(d - _3327.x) <= tol;\n    }\n    else\n    {\n        _3340 = _3330;\n    }\n    if (_3340)\n    {\n        best = min(best, mod(floor(_3327.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2142 = fa_shadow_depth(param, param_1);\n    float _2146;\n    if (conv.x < 0.5)\n    {\n        _2146 = _2142;\n    }\n    else\n    {\n        _2146 = (conv.y * conv.z) / (conv.z - (_2142 * (conv.z - conv.y)));\n    }\n    return _2146;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2192 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2198 = vec2(cos(_2192), sin(_2192));\n    vec2 dir = _2198;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2207;\n        if (k < 0.0)\n        {\n            _2207 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2207 = k;\n        }\n        float _2226 = clamp((_2207 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2245 = sqrt((float(i) + 0.5) * 0.0625) * _2226;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2245));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2259 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2259 < (zr - (_2245 * plane)))\n            {\n                sum += _2259;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2287 = sum / cnt;\n        float _2297;\n        if (k < 0.0)\n        {\n            _2297 = (-k) / max(_2287, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2297 = k;\n        }\n        radius = clamp(((max(zr - _2287, 0.0) * unit) * _2297) / texel_m, 1.5, 16.0);\n        dir = _2198;\n    }\n    float lit = 0.0;\n    int _2323 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2323; i_1++)\n    {\n        float _2342 = sqrt((float(i_1) + 0.5) / float(_2323)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2342));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2342 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2323);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2547 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2554;\n    if (!_2547)\n    {\n        _2554 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2554 = _2547;\n    }\n    if (_2554)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2567 = fa_light_texel(param);\n    float _2568 = _2567.x;\n    if (_2568 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2577 = int(_2568 + 0.5);\n    int param_1 = _2577;\n    vec4 _2581 = fa_light_texel(param_1);\n    int param_2 = _2577 + 1;\n    vec4 _2586 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2589 = _2581.y;\n    if (_2589 > 0.0)\n    {\n        float _2606 = 1.0 - smoothstep(0.75 * _2589, _2589, length(world - fa_shadows[27].xyz));\n        fade = _2606;\n        if (_2606 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2581.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2630 = (_2577 + 2) + (face * 6);\n    int param_4 = _2630;\n    int param_5 = _2630 + 1;\n    int param_6 = _2630 + 3;\n    vec4 _2644 = fa_light_texel(param_6);\n    int param_7 = _2630 + 4;\n    vec4 _2649 = fa_light_texel(param_7);\n    int param_8 = _2630 + 5;\n    vec4 _2654 = fa_light_texel(param_8);\n    float _2666 = _2654.x * max(dot(_2644, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2671 = clamp(dot(n, l), 0.0, 1.0);\n    float _2694 = clamp(dot(n, _2644.xyz), -1.0, 1.0);\n    float _2713 = min(sqrt(1.0 - (_2694 * _2694)) / max(abs(dot(n, world - lpos)) / max(dot(_2644, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2716 = _2586.y;\n    float _2718;\n    if (_2716 > 0.0)\n    {\n        _2718 = _2716;\n    }\n    else\n    {\n        _2718 = 1.5 * _2666;\n    }\n    vec4 _2738 = vec4(world + (n * (_2718 * sqrt(1.0 - (_2671 * _2671)))), 1.0);\n    float _2742 = dot(_2644, _2738);\n    float _2745 = _2654.y;\n    if (_2742 < _2745)\n    {\n        return 1.0;\n    }\n    vec2 _2760 = vec2(dot(fa_light_texel(param_4), _2738), dot(fa_light_texel(param_5), _2738)) / vec2(_2742);\n    float _2762 = _2760.x;\n    bool _2765 = _2762 < _2649.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > _2649.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2760.y < _2649.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2760.y > _2649.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    if (_2792)\n    {\n        return 1.0;\n    }\n    float _2798 = _2586.x;\n    float _2800;\n    if (_2798 > 0.0)\n    {\n        _2800 = _2798;\n    }\n    else\n    {\n        _2800 = 1.5 * _2666;\n    }\n    vec2 param_9 = _2760;\n    vec4 param_10 = _2649;\n    float param_11 = _2742 - (_2800 * (1.0 + (0.5 * _2713)));\n    float param_12 = _2666;\n    float param_13 = 1.0;\n    float param_14 = _2654.z * 0.25;\n    float param_15 = (_2666 * min(_2713, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2745, _2654.z);\n    int param_17 = int(_2581.z + 0.5);\n    float param_18 = _2581.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3360 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3366;\n    if (_3360)\n    {\n        _3366 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3366 = _3360;\n    }\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    if (_3372)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3384 = fa_light_texel(param);\n        float _3385 = _3384.z;\n        if (_3385 > 0.5)\n        {\n            traced = true;\n            float _3398 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3404 = ((0.00200000009499490261077880859375 * _3398) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3410 = vec4(world, 1.0);\n            float _3415 = dot(fa_mesh_fs_params[28], _3410);\n            if (_3415 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3432 = vec2(dot(fa_mesh_fs_params[26], _3410), dot(fa_mesh_fs_params[27], _3410)) / vec2(_3415);\n                float _3437 = (_3432.x * 0.5) + 0.5;\n                float _3441;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3441 = (_3432.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3441 = 0.5 - (_3432.y * 0.5);\n                }\n                bool _3457 = _3437 >= 0.0;\n                bool _3463;\n                if (_3457)\n                {\n                    _3463 = _3437 < 1.0;\n                }\n                else\n                {\n                    _3463 = _3457;\n                }\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3441 >= 0.0;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3441 < 1.0;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                if (_3475)\n                {\n                    ivec2 _3482 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3493 = clamp(ivec2(vec2(_3437, _3441) * fa_mesh_fs_params[24].zw), ivec2(0), _3482 - ivec2(1));\n                    float _3497;\n                    if (_3385 < 1.5)\n                    {\n                        _3497 = 1.0;\n                    }\n                    else\n                    {\n                        _3497 = (_3385 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3512 = texelFetch(fa_screen_tex_fa_shadow_smp, _3493, 0);\n                    bool _3515 = _3512.w > 0.5;\n                    bool _3525;\n                    if (_3515)\n                    {\n                        _3525 = abs(_3398 - _3512.x) <= _3404;\n                    }\n                    else\n                    {\n                        _3525 = _3515;\n                    }\n                    if (_3525)\n                    {\n                        best = mod(floor(_3512.z / _3497), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3493 + ivec2(-1);\n                        ivec2 param_2 = _3482;\n                        float param_3 = _3398;\n                        float param_4 = _3404;\n                        float param_5 = _3497;\n                        float param_6 = best;\n                        float _3551 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3551;\n                        ivec2 param_7 = _3493 + ivec2(0, -1);\n                        ivec2 param_8 = _3482;\n                        float param_9 = _3398;\n                        float param_10 = _3404;\n                        float param_11 = _3497;\n                        float param_12 = _3551;\n                        float _3566 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3566;\n                        ivec2 param_13 = _3493 + ivec2(1, -1);\n                        ivec2 param_14 = _3482;\n                        float param_15 = _3398;\n                        float param_16 = _3404;\n                        float param_17 = _3497;\n                        float param_18 = _3566;\n                        float _3581 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3581;\n                        ivec2 param_19 = _3493 + ivec2(-1, 0);\n                        ivec2 param_20 = _3482;\n                        float param_21 = _3398;\n                        float param_22 = _3404;\n                        float param_23 = _3497;\n                        float param_24 = _3581;\n                        float _3596 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3596;\n                        ivec2 param_25 = _3493 + ivec2(1, 0);\n                        ivec2 param_26 = _3482;\n                        float param_27 = _3398;\n                        float param_28 = _3404;\n                        float param_29 = _3497;\n                        float param_30 = _3596;\n                        float _3611 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3611;\n                        ivec2 param_31 = _3493 + ivec2(-1, 1);\n                        ivec2 param_32 = _3482;\n                        float param_33 = _3398;\n                        float param_34 = _3404;\n                        float param_35 = _3497;\n                        float param_36 = _3611;\n                        float _3626 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3626;\n                        ivec2 param_37 = _3493 + ivec2(0, 1);\n                        ivec2 param_38 = _3482;\n                        float param_39 = _3398;\n                        float param_40 = _3404;\n                        float param_41 = _3497;\n                        float param_42 = _3626;\n                        float _3641 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3641;\n                        ivec2 param_43 = _3493 + ivec2(1);\n                        ivec2 param_44 = _3482;\n                        float param_45 = _3398;\n                        float param_46 = _3404;\n                        float param_47 = _3497;\n                        float param_48 = _3641;\n                        float _3656 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3656;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3659 = !traced;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    if (_3666)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2085;\n    if (i == 0)\n    {\n        _2085 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2101;\n        if (i == 1)\n        {\n            _2101 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2109;\n            if (i == 2)\n            {\n                _2109 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2109 = fa_shadows[24].w;\n            }\n            _2101 = _2109;\n        }\n        _2085 = _2101;\n    }\n    return _2085;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2388 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2393 = clamp(dot(n, l), 0.0, 1.0);\n    float _2399 = sqrt(1.0 - (_2393 * _2393));\n    float _2407 = min(_2399 / max(_2393, 0.20000000298023223876953125), 4.0);\n    float _2412;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2412 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2412 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2437 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2412 * _2399)), 1.0);\n    float _2444 = _2437.x;\n    bool _2447 = _2444 < fa_shadows[ci * 1 + 16].x;\n    bool _2456;\n    if (!_2447)\n    {\n        _2456 = _2444 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2456 = _2447;\n    }\n    bool _2465;\n    if (!_2456)\n    {\n        _2465 = _2437.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2465 = _2456;\n    }\n    bool _2474;\n    if (!_2465)\n    {\n        _2474 = _2437.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2474 = _2465;\n    }\n    bool _2481;\n    if (!_2474)\n    {\n        _2481 = _2437.z > 1.0;\n    }\n    else\n    {\n        _2481 = _2474;\n    }\n    if (_2481)\n    {\n        return -1.0;\n    }\n    float _2489;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2489 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2489 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2437.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2437.z - ((_2489 * (1.0 + (0.5 * _2407))) / _2388);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2388;\n    float param_5 = _2388 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2407, 3.0)) * 0.5) / _2388;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2867 = int(fa_shadows[25].x + 0.5);\n    if (_2867 < 1)\n    {\n        return 1.0;\n    }\n    float _2882 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2867 - 1;\n    if (_2882 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2894 = _2867 > 1;\n    bool _2901;\n    if (_2894)\n    {\n        _2901 = _2882 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    if (_2901)\n    {\n        ci = 1;\n    }\n    bool _2905 = _2867 > 2;\n    bool _2912;\n    if (_2905)\n    {\n        _2912 = _2882 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        ci = 2;\n    }\n    bool _2916 = _2867 > 3;\n    bool _2923;\n    if (_2916)\n    {\n        _2923 = _2882 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2923 = _2916;\n    }\n    if (_2923)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2934 = min(_2867, 4);\n    float _2975;\n    for (int c = ci; c < _2934; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2954 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2954;\n            break;\n        }\n        if (_2954 < 0.0)\n        {\n            continue;\n        }\n        s = _2954;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2975 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2975 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _2994 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2975, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2882 - (fa_shadow_split_at(param_7) - _2994)) / _2994, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3026;\n        if ((ci + 1) < _2867)\n        {\n            _3026 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3026 = 1.0;\n        }\n        s = mix(s, _3026, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3134 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3140;\n    if (_3134)\n    {\n        _3140 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3140 = _3134;\n    }\n    if (_3140)\n    {\n        float _3154 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3162 = vec4(fa_world_pos, 1.0);\n        float _3168 = dot(fa_mesh_fs_params[28], _3162);\n        if (_3168 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3187 = vec2(dot(fa_mesh_fs_params[26], _3162), dot(fa_mesh_fs_params[27], _3162)) / vec2(_3168);\n            float _3192 = (_3187.x * 0.5) + 0.5;\n            float _3196;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3196 = (_3187.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3196 = 0.5 - (_3187.y * 0.5);\n            }\n            bool _3212 = _3192 >= 0.0;\n            bool _3218;\n            if (_3212)\n            {\n                _3218 = _3192 < 1.0;\n            }\n            else\n            {\n                _3218 = _3212;\n            }\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3196 >= 0.0;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3196 < 1.0;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            if (_3230)\n            {\n                vec4 _3255 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3192, _3196) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3258 = _3255.w > 0.5;\n                bool _3274;\n                if (_3258)\n                {\n                    _3274 = abs(_3154 - _3255.x) <= (((0.00200000009499490261077880859375 * _3154) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3274 = _3258;\n                }\n                if (_3274)\n                {\n                    rt_hit = true;\n                    rt_vis = _3255.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3281 = !rt_hit;\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    if (_3288)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3304;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3304 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3304 = rt_vis;\n        }\n        return _3304;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4034 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4041;\n    if (!_4034)\n    {\n        _4041 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4041 = _4034;\n    }\n    if (_4041)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4054 = fa_light_texel(param);\n    float _4055 = _4054.y;\n    float len = _4055;\n    if (_4055 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4067 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4076 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4067);\n    if (_4076 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4082 = len;\n    float _4085 = min(_4082, 0.89999997615814208984375 * dist);\n    len = _4085;\n    float _4091 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4067);\n    float _4096 = _4091 + (0.5 * _4085);\n    vec3 _4102 = world + (gn * _4091);\n    float _4104 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4166;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4120 = (float(k) + _4104) * 0.083333335816860198974609375;\n        vec3 _4128 = _4102 + (l * (_4120 * len));\n        vec4 _4134 = vec4(_4128, 1.0);\n        float _4139 = dot(fa_mesh_fs_params[28], _4134);\n        if (_4139 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4157 = vec2(dot(fa_mesh_fs_params[26], _4134), dot(fa_mesh_fs_params[27], _4134)) / vec2(_4139);\n        float _4161 = _4157.x * 0.5;\n        float _4162 = _4161 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4166 = (_4157.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4166 = 0.5 - (_4157.y * 0.5);\n        }\n        bool _4182 = _4162 < 0.0;\n        bool _4189;\n        if (!_4182)\n        {\n            _4189 = _4162 >= 1.0;\n        }\n        else\n        {\n            _4189 = _4182;\n        }\n        bool _4196;\n        if (!_4189)\n        {\n            _4196 = _4166 < 0.0;\n        }\n        else\n        {\n            _4196 = _4189;\n        }\n        bool _4203;\n        if (!_4196)\n        {\n            _4203 = _4166 >= 1.0;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        if (_4203)\n        {\n            break;\n        }\n        vec4 _4227 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4162, _4166) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4227.w < 0.5)\n        {\n            continue;\n        }\n        float _4245 = (dot(fa_mesh_fs_params[29].xyz, _4128) + fa_mesh_fs_params[29].w) - _4227.x;\n        if ((_4245 > _4091) && (_4245 < _4096))\n        {\n            occ = max(occ, (1.0 - (_4120 * _4120)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4162, 0.5 - _4161), min(_4166, 1.0 - _4166))));\n        }\n    }\n    return 1.0 - (occ * _4076);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4377 = fa_baked_keep(param);\n    if (_4377 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4403 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6494 = _4403.color;\n    float _6495 = _4403.attenuation;\n    float _6496 = _4403.shadow;\n    bool _4406 = _4403.type == 0;\n    if (_4406 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4403.direction;\n        float _4417 = fa_shadow_factor(param_5, param_6);\n        _6496 = _4417;\n        _6494 *= _4417;\n    }\n    else\n    {\n        bool _4428 = _4403.type != 0;\n        bool _4434;\n        if (_4428)\n        {\n            _4434 = _6495 > 0.0;\n        }\n        else\n        {\n            _4434 = _4428;\n        }\n        if (_4434)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4403.direction;\n            float _4453 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6496 = _4453;\n            _6494 *= _4453;\n        }\n    }\n    bool _4463 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4469;\n    if (_4463)\n    {\n        _4469 = _6495 > 0.0;\n    }\n    else\n    {\n        _4469 = _4463;\n    }\n    if (_4469)\n    {\n        float _4476;\n        if (_4406)\n        {\n            _4476 = 1000000000.0;\n        }\n        else\n        {\n            _4476 = _4403._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4403.direction;\n        float param_18 = _4476;\n        float _4494 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6496 *= _4494;\n        _6494 *= _4494;\n    }\n    float _4507 = _6495;\n    float _4508 = _4507 * _4377;\n    _6495 = _4508;\n    vec3 _4512 = _6494;\n    vec3 _4513 = _4512 * _4377;\n    _6494 = _4513;\n    return LightSample(_4403.direction, _4513, _4508, _6496, _4403._distance, _4403.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4527;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _4527 = 1.0;\n    }\n    else\n    {\n        _4527 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _4527;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3054 = int(fa_shadows[25].x + 0.5);\n    float _3064 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3069 = _3054 > 0;\n    bool _3078;\n    if (_3069)\n    {\n        int param = _3054 - 1;\n        _3078 = _3064 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3078 = _3069;\n    }\n    if (_3078)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3084 = _3054 > 1;\n        bool _3091;\n        if (_3084)\n        {\n            _3091 = _3064 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3091 = _3084;\n        }\n        if (_3091)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3097 = _3054 > 2;\n        bool _3104;\n        if (_3097)\n        {\n            _3104 = _3064 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3104 = _3097;\n        }\n        if (_3104)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3110 = _3054 > 3;\n        bool _3117;\n        if (_3110)\n        {\n            _3117 = _3064 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3117 = _3110;\n        }\n        if (_3117)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _4614 = ivec2(frag) & ivec2(3);\n    int _4617 = _4614.x;\n    int _4620 = _4614.y;\n    int _4621 = _4620 & 1;\n    int _4634 = _4620 >> 1;\n    return (float((4 * ((2 * ((_4617 & 1) ^ _4621)) + _4621)) + ((2 * ((_4617 >> 1) ^ _4634)) + _4634)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _4657 = fa_mesh_fs_params[54].z > 0.5;\n    if (_4657)\n    {\n        vec3 param = c;\n        vec3 _4662 = fa_linear_to_srgb(param);\n        c = _4662;\n    }\n    float _4667 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _4672;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _4672 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4672 = 0.5;\n    }\n    c = floor((c * _4667) + vec3(_4672)) / vec3(_4667);\n    if (_4657)\n    {\n        vec3 param_2 = c;\n        vec3 _4698 = fa_srgb_to_linear(param_2);\n        c = _4698;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6285 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6285 = -_6285;\n    }\n    vec2 param = fa_uv;\n    vec2 _5824 = fa_retro_uv(param);\n    vec3 _5834 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n    Surface _5842 = fa_standard_surface(param_2);\n    vec3 _6316 = _5842.albedo;\n    float _6317 = _5842.alpha;\n    vec3 _6318 = _5842.normal;\n    float _6319 = _5842.metallic;\n    float _6320 = _5842.roughness;\n    float _6321 = _5842.occlusion;\n    vec3 _6322 = _5842.emission;\n    float _6323 = _5842.clearcoat;\n    float _6324 = _5842.clearcoat_roughness;\n    vec3 _6325 = _5842.sheen_color;\n    float _6326 = _5842.sheen_roughness;\n    float _6327 = _5842.anisotropy;\n    float _6328 = _5842.anisotropy_rotation;\n    float _6329 = _5842.specular;\n    float _6330 = _5842.ior;\n    vec3 _6331 = _5842.specular_color;\n    float _6332 = _5842.transmission;\n    float _6333 = _5842.thickness;\n    vec3 _6334 = _5842.attenuation_color;\n    float _6335 = _5842.attenuation_distance;\n    float _6336 = _5842.hair;\n    float _6337 = _5842.hair_shift;\n    float _6338 = _5842.hair_secondary_shift;\n    vec3 _6339 = _5842.hair_secondary_color;\n    float _6340 = _5842.hair_wrap;\n    vec2 _6341 = _5842.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n    Surface param_4 = _5842;\n    surface(param_3, param_4);\n    _6316 = param_4.albedo;\n    _6317 = param_4.alpha;\n    _6318 = param_4.normal;\n    _6319 = param_4.metallic;\n    _6320 = param_4.roughness;\n    _6321 = param_4.occlusion;\n    _6322 = param_4.emission;\n    _6323 = param_4.clearcoat;\n    _6324 = param_4.clearcoat_roughness;\n    _6325 = param_4.sheen_color;\n    _6326 = param_4.sheen_roughness;\n    _6327 = param_4.anisotropy;\n    _6328 = param_4.anisotropy_rotation;\n    _6329 = param_4.specular;\n    _6330 = param_4.ior;\n    _6331 = param_4.specular_color;\n    _6332 = param_4.transmission;\n    _6333 = param_4.thickness;\n    _6334 = param_4.attenuation_color;\n    _6335 = param_4.attenuation_distance;\n    _6336 = param_4.hair;\n    _6337 = param_4.hair_shift;\n    _6338 = param_4.hair_secondary_shift;\n    _6339 = param_4.hair_secondary_color;\n    _6340 = param_4.hair_wrap;\n    _6341 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6285;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6316 = param_7;\n    _6318 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6316;\n    }\n    else\n    {\n        vec3 _5881 = _6318;\n        vec3 _5882 = normalize(_5881);\n        _6318 = _5882;\n        vec3 param_9 = _5882;\n        vec3 lit = (fa_indirect_diffuse(param_9) * _6316) * _6321;\n        int _5901 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5901; ln++)\n        {\n            int param_10 = ln;\n            int _5914 = fa_cl_light(param_10);\n            int param_11 = _5914;\n            if (fa_baked_keep(param_11) <= 0.0)\n            {\n                continue;\n            }\n            int param_12 = _5914;\n            vec3 param_13 = fa_world_pos;\n            vec3 param_14 = _6285;\n            LightSample _5930 = fa_light_shadowed(param_12, param_13, param_14);\n            SurfaceInput param_15 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n            Surface param_16 = Surface(_6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334, _6335, _6336, _6337, _6338, _6339, _6340, _6341);\n            LightSample param_17 = _5930;\n            lit += light(param_15, param_16, param_17);\n        }\n        result = lit;\n    }\n    vec3 _5945 = result;\n    vec3 _5946 = _5945 + _6322;\n    result = _5946;\n    vec3 param_18 = _5946;\n    vec3 param_19 = fa_world_pos;\n    result = fa_shadow_debug(param_18, param_19);\n    bool _5955 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5962;\n    if (!_5955)\n    {\n        _5962 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5962 = _5955;\n    }\n    if (_5962)\n    {\n        vec3 _5971 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5977 = dot(_5971, fa_mesh_fs_params[9].xyz);\n        bool _5981 = fa_mesh_fs_params[9].w > 0.5;\n        float _5982;\n        if (_5981)\n        {\n            _5982 = _5977;\n        }\n        else\n        {\n            _5982 = length(_5971);\n        }\n        float _5994 = _5982 - fa_mesh_fs_params[8].x;\n        if (_5994 > 0.0)\n        {\n            float _6003 = fa_mesh_fs_params[7].w * _5994;\n            float tau = _6003 * _6003;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6019;\n                if (_5981)\n                {\n                    _6019 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5977);\n                }\n                else\n                {\n                    _6019 = fa_mesh_fs_params[0].y;\n                }\n                float _6040 = mix(_6019, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5982, 0.0, 1.0));\n                float _6044 = fa_world_pos.y - _6040;\n                float _6049 = _6040 - fa_mesh_fs_params[8].z;\n                float _6054 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6057 = _6049 <= 0.0;\n                bool _6058 = !_6057;\n                bool _6064;\n                if (_6058)\n                {\n                    _6064 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6064 = _6057;\n                }\n                float _6065;\n                if (_6064)\n                {\n                    _6065 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6065 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6049, 80.0));\n                }\n                bool _6092;\n                if (_6058)\n                {\n                    _6092 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6092 = _6057;\n                }\n                float _6093;\n                if (_6092)\n                {\n                    _6093 = fa_mesh_fs_params[8].y * _6049;\n                }\n                else\n                {\n                    _6093 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6049, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6118 = _6054 <= 0.0;\n                bool _6125;\n                if (!_6118)\n                {\n                    _6125 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6125 = _6118;\n                }\n                float _6126;\n                if (_6125)\n                {\n                    _6126 = fa_mesh_fs_params[8].y * _6054;\n                }\n                else\n                {\n                    _6126 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6054, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6153;\n                if (abs(_6044) < 0.001000000047497451305389404296875)\n                {\n                    _6153 = _6065;\n                }\n                else\n                {\n                    _6153 = (_6126 - _6093) / _6044;\n                }\n                tau += (_5994 * max(_6153, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_5982 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_20 = result;\n        vec3 _6223 = fa_retro_depth(param_20);\n        result = _6223;\n    }\n    fa_frag_color = vec4(result, _6317);\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_73",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_281",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_443",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2095",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "inst_name": "_4533",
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
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _255 = int(fa_skin[0].x);\n    if (_255 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _290 = _255 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _290;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _290 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _290 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _164 = (dot(model[0].xyz, _160) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _164, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _164), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _67 = fa_mesh_vs_params[11].x > 0.0;\n    bool _75;\n    if (_67)\n    {\n        _75 = p.w > 0.0;\n    }\n    else\n    {\n        _75 = _67;\n    }\n    if (_75)\n    {\n        vec2 _89 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _90 = p;\n        float _93 = p.w;\n        float _104 = p.w;\n        vec2 _105 = (floor(((_90.xy / vec2(_93)) * _89) + vec2(0.5)) / _89) * _104;\n        p.x = _105.x;\n        p.y = _105.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _117;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _117 = uv * p.w;\n    }\n    else\n    {\n        _117 = uv;\n    }\n    return _117;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _384 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _510 = _384.world_pos;\n    fa_world_pos = _510;\n    fa_world_normal = _384.world_normal;\n    fa_world_tangent = _384.world_tangent;\n    fa_vertex_color = _384.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_510, 1.0);\n    vec4 _413 = fa_retro_snap(param_6);\n    vec2 param_7 = _384.uv;\n    vec4 param_8 = _413;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _413;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _4598;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _4598 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4598 = uv;\n    }\n    return _4598;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1371 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1378;\n    if (!_1371)\n    {\n        _1378 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1378 = _1371;\n    }\n    bool _1386;\n    if (!_1378)\n    {\n        _1386 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1393;\n    if (!_1386)\n    {\n        _1393 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1393 = _1386;\n    }\n    bool _1400;\n    if (!_1393)\n    {\n        _1400 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1400 = _1393;\n    }\n    if (_1400)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1410 = vec4(world_pos, 1.0);\n    float _1416 = dot(fa_mesh_fs_params[16], _1410);\n    if (!(_1416 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1438 = vec2(dot(fa_mesh_fs_params[14], _1410), dot(fa_mesh_fs_params[15], _1410)) / vec2(_1416);\n    int _1442 = int(fa_mesh_fs_params[18].x);\n    int _1446 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1446) + clamp(int(floor(((_1438.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1446 - 1)) * _1442)) + clamp(int(floor(((_1438.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1442 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1522 = fa_cluster_texel(param);\n    return ivec2(int(_1522.x), int(_1522.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4322 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4325 = fwidth(_4322);\n    bool _4328 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4335;\n    if (!_4328)\n    {\n        _4335 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4335 = _4328;\n    }\n    if (_4335)\n    {\n        fa_rt_slope = min(1.5 * _4325, 0.100000001490116119384765625 * _4322);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4351 = fa_cluster_lookup(param);\n    fa_cl_slot = _4351.x;\n    fa_cl_local = _4351.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4582 = fa_linear_to_srgb(param);\n        c = _4582;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4590 = fa_srgb_to_linear(param_1);\n            c = _4590;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _326;\n    if (i.front_facing)\n    {\n        _326 = i.world_normal;\n    }\n    else\n    {\n        _326 = -i.world_normal;\n    }\n    vec3 _350 = normalize(i.world_tangent.xyz - (_326 * dot(_326, i.world_tangent.xyz)));\n    vec3 _377 = normalize(((_350 * m.x) + ((cross(_326, _350) * i.world_tangent.w) * m.y)) + (_326 * m.z));\n    vec3 _380;\n    if (i.front_facing)\n    {\n        _380 = _377;\n    }\n    else\n    {\n        _380 = -_377;\n    }\n    return _380;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4730 = fa_tex_fix(param_2, param_3);\n    vec4 _6718 = base_t;\n    _6718.x = _4730.x;\n    _6718.y = _4730.y;\n    _6718.z = _4730.z;\n    base_t = _6718;\n    vec4 _4744 = (_6718 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6514 = i.world_normal;\n    vec2 _6537 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4780 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_4780 * 2.0) - vec3(1.0);\n        bool _4787 = fa_mesh_fs_params[57].w > 0.5;\n        bool _4794;\n        if (_4787)\n        {\n            _4794 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _4794 = _4787;\n        }\n        if (_4794)\n        {\n            _6537 = m.xy;\n        }\n        else\n        {\n            vec3 _4803 = m;\n            vec2 _4805 = _4803.xy * fa_mesh_fs_params[6].x;\n            vec3 _6726 = _4803;\n            _6726.x = _4805.x;\n            _6726.y = _4805.y;\n            m = _6726;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _6726;\n            _6514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4835 = fa_tex_fix(param_12, param_13);\n    vec4 _6729 = mrt;\n    _6729.x = _4835.x;\n    _6729.y = _4835.y;\n    _6729.z = _4835.z;\n    mrt = _6729;\n    vec4 _4865 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4865.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4876 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4908 = fa_tex_fix(param_20, param_21);\n    float _6519 = fa_mesh_fs_params[20].x;\n    float _6520 = fa_mesh_fs_params[20].y;\n    float _6523 = fa_mesh_fs_params[20].z;\n    float _6522 = fa_mesh_fs_params[21].w;\n    float _6525 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6519 *= _4876.y;\n            _6520 *= _4876.z;\n            _6522 *= _4865.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6523 *= mrt.x;\n            _6525 *= mrt.w;\n        }\n    }\n    return Surface(_4744.xyz, _4744.w, _6514, clamp(fa_mesh_fs_params[5].x * _4835.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4835.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4876.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4908), _6519, _6520, fa_mesh_fs_params[21].xyz, _6522, _6523, fa_mesh_fs_params[20].w, _6525, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _6537);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1602 = rect.zw - rect.xy;\n    vec2 _1606 = _1602 * atlas;\n    vec2 _1610 = ddx * _1606;\n    vec2 _1614 = ddy * _1606;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1602), clamp(0.5 * log2(max(max(dot(_1610, _1610), dot(_1614, _1614)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1647 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return;\n    }\n    vec3 _1660 = dFdx(world_pos);\n    vec3 _1663 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1667 = fa_cluster_texel(param);\n    int _1671 = int(_1667.w);\n    if (_1671 < 1)\n    {\n        return;\n    }\n    int _1681 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1681;\n    vec4 _1685 = fa_light_texel(param_1);\n    vec2 _1688 = _1685.yz;\n    int _1692 = int(_1685.w);\n    int param_2 = _1681 + 1;\n    vec4 _1697 = fa_light_texel(param_2);\n    float _1698 = _1697.x;\n    int _1704 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1708 = int(_1667.z);\n    vec3 _1973;\n    for (int k = 0; k < _1671; k++)\n    {\n        int _1721 = _1708 + k;\n        int param_3 = _1692 + (_1721 >> 2);\n        int _1738 = (_1681 + 2) + (int(fa_light_texel(param_3)[_1721 & 3]) * 7);\n        int param_4 = _1738 + 6;\n        vec4 _1743 = fa_light_texel(param_4);\n        if (((int(_1743.w + 0.5) >> _1704) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1738;\n        vec4 _1758 = fa_light_texel(param_5);\n        int param_6 = _1738 + 1;\n        vec4 _1763 = fa_light_texel(param_6);\n        int param_7 = _1738 + 2;\n        vec4 _1768 = fa_light_texel(param_7);\n        vec3 _1771 = _1758.xyz;\n        float _1776 = dot(_1771, world_pos) + _1758.w;\n        vec3 _1778 = _1763.xyz;\n        float _1783 = dot(_1778, world_pos) + _1763.w;\n        vec3 _1785 = _1768.xyz;\n        float _1790 = dot(_1785, world_pos) + _1768.w;\n        bool _1795 = abs(_1776) > 0.5;\n        bool _1803;\n        if (!_1795)\n        {\n            _1803 = abs(_1783) > 0.5;\n        }\n        else\n        {\n            _1803 = _1795;\n        }\n        bool _1811;\n        if (!_1803)\n        {\n            _1811 = abs(_1790) > 0.5;\n        }\n        else\n        {\n            _1811 = _1803;\n        }\n        if (_1811)\n        {\n            continue;\n        }\n        float _1826 = clamp(dot(geo_normal, normalize(_1785)) * _1743.z, 0.0, 1.0);\n        if (_1826 <= 0.0)\n        {\n            continue;\n        }\n        float _1846 = (clamp((0.5 - abs(_1790)) * 10.0, 0.0, 1.0) * _1826) * _1743.x;\n        vec2 _1854 = vec2(_1776 + 0.5, 0.5 - _1783);\n        vec2 _1864 = vec2(dot(_1771, _1660), dot(_1778, _1660));\n        vec2 _1874 = vec2(dot(_1771, _1663), dot(_1778, _1663));\n        int param_8 = _1738 + 5;\n        vec4 _1879 = fa_light_texel(param_8);\n        int param_9 = _1738 + 3;\n        vec4 _1884 = fa_light_texel(param_9);\n        int param_10 = _1738 + 4;\n        vec4 _1889 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1879.xyz;\n        bool _1899 = _1884.z > _1884.x;\n        if (_1899)\n        {\n            vec4 param_11 = _1884;\n            vec2 param_12 = _1854;\n            vec2 param_13 = _1688;\n            vec2 param_14 = _1864;\n            vec2 param_15 = _1874;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1698 > 0.5) && (_1698 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1925 = fa_dc_to_linear(param_16);\n                vec4 _6614 = tx;\n                _6614.x = _1925.x;\n                _6614.y = _1925.y;\n                _6614.z = _1925.z;\n                tx = _6614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1846 * tex_a) * _1879.w, 0.0, 1.0)));\n        if (_1889.z > _1889.x)\n        {\n            vec4 param_17 = _1889;\n            vec2 param_18 = _1854;\n            vec2 param_19 = _1688;\n            vec2 param_20 = _1864;\n            vec2 param_21 = _1874;\n            vec4 _1969 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1698 > 1.5)\n            {\n                vec3 param_22 = _1969.xyz;\n                vec3 _1979 = fa_dc_to_srgb(param_22);\n                _1973 = _1979;\n            }\n            else\n            {\n                _1973 = _1969.xyz;\n            }\n            vec3 _1988 = (_1973 * 2.0) - vec3(1.0);\n            vec2 _1993 = _1988.xy * _1743.y;\n            vec3 _2015 = (normalize(_1771) * _1993.x) + (normalize(_1778) * _1993.y);\n            vec3 _2018 = normalize(normal);\n            normal = normalize(mix(_2018, normalize((_2018 * max(_1988.z, 0.0500000007450580596923828125)) + (_2015 - (_2018 * dot(_2018, _2015)))), vec3(clamp(_1846 * (_1899 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3785 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3785;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3894 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3900 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3894 > 0.0005000000237487256526947021484375)\n    {\n        if (_3900)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3894;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3894;\n        }\n    }\n    bool _3952 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3952)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3983 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3983)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3900 || _3952) || _3983)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3805 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3808 = _3805.x;\n    float _3810 = _3805.z;\n    vec2 e = vec2(_3808, _3810);\n    if (_3805.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3810)) * ((_3808 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3808)) * ((_3810 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _5038 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _5043 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _5048 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _5053 = fa_light_texel(param_3);\n    bool _5056 = _5053.z < 0.5;\n    bool _5064;\n    if (!_5056)\n    {\n        _5064 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _5064 = _5056;\n    }\n    if (_5064)\n    {\n        return vec3(0.0);\n    }\n    float _5071 = max(_5038.w, 9.9999997473787516355514526367188e-05);\n    vec3 _5074 = _5043.xyz;\n    vec3 _5078 = _5038.xyz;\n    vec3 _5082 = (fa_world_pos - _5078) / vec3(_5071);\n    vec3 _5091 = min(_5082 + vec3(0.5), (_5074 - vec3(0.5)) - _5082);\n    float _5100 = min(_5091.x, min(_5091.y, _5091.z));\n    if (!(_5100 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _5115 = _5074 - vec3(1.0);\n    vec3 _5116 = clamp(_5082, vec3(0.0), _5115);\n    vec3 _5124 = min(floor(_5116), max(_5074 - vec3(2.0), vec3(0.0)));\n    vec3 _5128 = _5116 - _5124;\n    vec3 _5140 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _5071));\n    int _5145 = int(_5048.y + 0.5);\n    float _5150 = 0.3257350027561187744140625 * n.y;\n    float _5154 = 0.3257350027561187744140625 * n.z;\n    float _5158 = 0.3257350027561187744140625 * n.x;\n    float _5165 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5172 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5181 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5188 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5201 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5208 = 8 + int(_5053.w);\n    float _5235;\n    float _5248;\n    float _5262;\n    for (int k = 0; k < _5208; k++)\n    {\n        float _5221 = float(k & 1);\n        float _5225 = float((k >> 1) & 1);\n        float _5229 = float((k >> 2) & 1);\n        if (_5221 > 0.5)\n        {\n            _5235 = _5128.x;\n        }\n        else\n        {\n            _5235 = 1.0 - _5128.x;\n        }\n        if (_5225 > 0.5)\n        {\n            _5248 = _5128.y;\n        }\n        else\n        {\n            _5248 = 1.0 - _5128.y;\n        }\n        if (_5229 > 0.5)\n        {\n            _5262 = _5128.z;\n        }\n        else\n        {\n            _5262 = 1.0 - _5128.z;\n        }\n        float _5272 = (_5235 * _5248) * _5262;\n        if (!(_5272 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5285 = min(_5124 + vec3(_5221, _5225, _5229), _5115);\n        int _5305 = int(((_5048.x + _5285.x) + (_5043.x * (_5285.y + (_5043.y * _5285.z)))) + 0.5);\n        vec2 _5320 = vec2(float(_5305 % _5145) * 10.0, 1024.0 + (float(_5305 / _5145) * 11.0));\n        vec2 param_4 = _5320 + vec2(9.5, 10.5);\n        vec4 _5328 = fa_gi_fetch(param_4);\n        bool _5331 = _5328.y < 0.5;\n        bool _5340;\n        if (!_5331)\n        {\n            _5340 = _5328.x > _5053.y;\n        }\n        else\n        {\n            _5340 = _5331;\n        }\n        if (_5340)\n        {\n            continue;\n        }\n        vec3 _5352 = _5140 - (_5078 + (_5285 * _5071));\n        float _5355 = length(_5352);\n        vec3 _5361 = _5352 / vec3(max(_5355, 9.9999997473787516355514526367188e-05));\n        float _5371 = max(9.9999997473787516355514526367188e-05, (dot(-_5361, n) + 1.0) * 0.5);\n        float w = _5272 * (_5371 * _5371);\n        vec3 param_5 = _5361;\n        vec2 param_6 = (_5320 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5391 = fa_gi_fetch(param_6);\n        float _5398 = _5355 / max(_5048.z, 9.9999997473787516355514526367188e-05);\n        float _5401 = _5391.x;\n        if (_5398 > _5401)\n        {\n            float _5414 = max(_5391.y - (_5401 * _5401), 0.0);\n            float _5419 = _5398 - _5401;\n            float _5428 = _5414 / max(_5414 + (_5419 * _5419), 9.9999999600419720025001879548654e-13);\n            w *= ((_5428 * _5428) * _5428);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5320 + vec2(0.5, 10.5);\n        vec2 param_8 = _5320 + vec2(1.5, 10.5);\n        vec2 param_9 = _5320 + vec2(2.5, 10.5);\n        vec2 param_10 = _5320 + vec2(3.5, 10.5);\n        vec2 param_11 = _5320 + vec2(4.5, 10.5);\n        vec2 param_12 = _5320 + vec2(5.5, 10.5);\n        vec2 param_13 = _5320 + vec2(6.5, 10.5);\n        vec2 param_14 = _5320 + vec2(7.5, 10.5);\n        vec2 param_15 = _5320 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _5150)) + (fa_gi_fetch(param_9).xyz * _5154)) + (fa_gi_fetch(param_10).xyz * _5158)) + (fa_gi_fetch(param_11).xyz * _5165)) + (fa_gi_fetch(param_12).xyz * _5172)) + (fa_gi_fetch(param_13).xyz * _5181)) + (fa_gi_fetch(param_14).xyz * _5188)) + (fa_gi_fetch(param_15).xyz * _5201)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_5100 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5556;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5556 = _5053.x;\n    }\n    else\n    {\n        _5556 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_5048.w * _5556);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5580 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5585 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5590 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5590) && (k < 8); k++)\n    {\n        int param = _5585 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5580;\n        vec3 _5615 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5620 = param_3 * left;\n        acc += (_5615 * _5620);\n        left -= _5620;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5649 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5649;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5691 = vec4(fa_world_pos, 1.0);\n        vec2 _5710 = vec2(dot(fa_mesh_fs_params[26], _5691), dot(fa_mesh_fs_params[27], _5691)) / vec2(max(dot(fa_mesh_fs_params[28], _5691), 9.9999997473787516355514526367188e-05));\n        float _5719;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5719 = (_5710.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5719 = 0.5 - (_5710.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5710.x * 0.5) + 0.5, _5719) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4292;\n    if (fa_lm.z > 0.5)\n    {\n        _4292 = 0.0;\n    }\n    else\n    {\n        _4292 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4303 = _4292 < 1.0;\n    bool _4309;\n    if (_4303)\n    {\n        int param = li;\n        _4309 = fa_light_baked(param);\n    }\n    else\n    {\n        _4309 = _4303;\n    }\n    return _4309 ? _4292 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _621 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _634 = (c - (ru * hx)) - p;\n        vec3 _640 = ru * (2.0 * hx);\n        float _646 = max(dot(_640, _640), 9.9999999392252902907785028219223e-09);\n        float _650 = dot(_634, _640);\n        float t = clamp((-_650) / _646, 0.0, 1.0);\n        if (_621)\n        {\n            float _665 = dot(r, _640);\n            float _671 = _646 - (_665 * _665);\n            if (abs(_671) > (9.9999997473787516355514526367188e-06 * _646))\n            {\n                t = clamp(((dot(r, _634) * _665) - _650) / _671, 0.0, 1.0);\n            }\n        }\n        return (p + _634) + (_640 * t);\n    }\n    vec3 q = p;\n    float _703 = dot(r, axis);\n    bool _711;\n    if (_621)\n    {\n        _711 = abs(_703) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _711 = _621;\n    }\n    if (_711)\n    {\n        float _721 = dot(c - p, axis) / _703;\n        if (_721 > 0.0)\n        {\n            q = p + (r * _721);\n        }\n    }\n    vec3 _734 = q - c;\n    vec2 xy = vec2(dot(_734, ru), dot(_734, uu));\n    if (shape > 0.5)\n    {\n        float _749 = length(xy);\n        if (_749 > hx)\n        {\n            xy *= (hx / _749);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _541 = dot(d, right);\n    float _545 = dot(d, up);\n    float _556;\n    if (((_541 * _541) + (_545 * _545)) > 1.0000000133514319600180897396058e-10)\n    {\n        _556 = atan(_545, _541) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _556 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_556 - floor(_556)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _392 = abs(d);\n    float _394 = _392.x;\n    float _396 = _392.y;\n    bool _397 = _394 >= _396;\n    bool _405;\n    if (_397)\n    {\n        _405 = _394 >= _392.z;\n    }\n    else\n    {\n        _405 = _397;\n    }\n    int _406;\n    if (_405)\n    {\n        _406 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _420;\n        if (_396 >= _392.z)\n        {\n            _420 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _420 = (d.z > 0.0) ? 4 : 5;\n        }\n        _406 = _420;\n    }\n    return _406;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _787 = fa_light_base(param);\n    bool _791 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _787;\n    vec4 _795 = fa_light_texel(param_1);\n    int param_2 = _787 + 1;\n    vec4 _800 = fa_light_texel(param_2);\n    float _803 = _800.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _815 = _791 && (_803 > 2.5);\n    fa_light_is_area = _815;\n    bool _817 = _803 < 0.5;\n    vec3 l;\n    if (_817)\n    {\n        l = normalize(_795.xyz);\n        if (_791)\n        {\n            int param_3 = _787 + 6;\n            vec4 _831 = fa_light_texel(param_3);\n            if (_831.z > 0.5)\n            {\n                int param_4 = _787 + 4;\n                vec4 _841 = fa_light_texel(param_4);\n                int param_5 = _787 + 5;\n                vec4 _846 = fa_light_texel(param_5);\n                vec2 param_6 = _831.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _841.xyz) * _841.w, (-dot(world_pos, _846.xyz)) * _846.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _876 = _795.xyz;\n        vec3 _878 = _876 - world_pos;\n        vec3 to_light = _878;\n        float _881 = length(_878);\n        float reach = _881;\n        bool front = true;\n        if (_815)\n        {\n            int param_8 = _787 + 7;\n            reach = max(_881 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _787 + 4;\n            vec4 _905 = fa_light_texel(param_9);\n            int param_10 = _787 + 5;\n            vec4 _910 = fa_light_texel(param_10);\n            int param_11 = _787 + 6;\n            vec4 _915 = fa_light_texel(param_11);\n            float _916 = _915.w;\n            int param_12 = _787 + 2;\n            vec3 _923 = normalize(fa_light_texel(param_12).xyz);\n            bool _925 = _916 > 1.5;\n            bool _933;\n            if (!_925)\n            {\n                _933 = dot(_923, to_light) < 0.0;\n            }\n            else\n            {\n                _933 = _925;\n            }\n            front = _933;\n            vec3 r = vec3(0.0);\n            vec3 _942 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _946 = dot(n, n) > 0.5;\n            bool _954;\n            if (_946)\n            {\n                _954 = dot(_942, _942) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _954 = _946;\n            }\n            if (_954)\n            {\n                r = reflect(-normalize(_942), normalize(n));\n            }\n            vec3 param_13 = _876;\n            vec3 param_14 = _923;\n            vec3 param_15 = _905.xyz;\n            vec3 param_16 = _910.xyz;\n            float param_17 = _905.w;\n            float param_18 = _910.w;\n            float param_19 = _916;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _990 = length(to_light);\n        dist = _990;\n        l = to_light / vec3(max(_990, 9.9999997473787516355514526367188e-05));\n        float _1004 = reach / max(_795.w, 0.001000000047497451305389404296875);\n        float _1010 = clamp(1.0 - (_1004 * _1004), 0.0, 1.0);\n        float _1012;\n        if (front)\n        {\n            _1012 = _1010 * _1010;\n        }\n        else\n        {\n            _1012 = 0.0;\n        }\n        atten = _1012;\n        bool _1023 = _803 < 2.5;\n        if ((_803 > 1.5) && _1023)\n        {\n            int param_22 = _787 + 2;\n            vec4 _1031 = fa_light_texel(param_22);\n            float _1041 = _1031.w;\n            int param_23 = _787 + 3;\n            vec4 _1046 = fa_light_texel(param_23);\n            float _1047 = _1046.x;\n            float cos_inner = _1047;\n            if (_1047 > 1.5)\n            {\n                cos_inner = mix(_1041, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1041, cos_inner, dot(-l, normalize(_1031.xyz)));\n        }\n        if (_791 && (_803 < 1.5))\n        {\n            int param_24 = _787 + 6;\n            vec4 _1071 = fa_light_texel(param_24);\n            if (_1071.z > 0.5)\n            {\n                vec3 _1079 = -to_light;\n                int param_25 = _787 + 4;\n                int param_26 = _787 + 5;\n                vec3 _1093 = fa_light_texel(param_25).xyz;\n                vec3 _1097 = fa_light_texel(param_26).xyz;\n                vec3 _1106 = vec3(dot(_1079, _1093), dot(_1079, _1097), dot(_1079, cross(_1093, _1097)));\n                vec3 param_27 = _1106;\n                int _1110 = fa_cube_face(param_27);\n                int param_28 = _1110;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1137 = vec2(dot(_1106, cross(param_29, param_30)), dot(_1106, param_30)) / vec2(max(dot(_1106, param_29), 9.9999997473787516355514526367188e-05));\n                int _1141 = _1110 / 3;\n                vec2 param_31 = _1071.xy + (vec2(float(_1110 - (_1141 * 3)), float(_1141)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1137.x), 0.5 - (0.5 * _1137.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _787 + 7;\n            vec4 _1171 = fa_light_texel(param_33);\n            if (_1171.z > 0.5)\n            {\n                int param_34 = _787 + 2;\n                int param_35 = _787 + 4;\n                int param_36 = _787 + 5;\n                vec2 param_37 = _1171.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_791 && _1023)\n            {\n                int param_42 = _787 + 6;\n                vec4 _1218 = fa_light_texel(param_42);\n                int param_43 = _787 + 7;\n                vec4 _1223 = fa_light_texel(param_43);\n                bool _1226 = _1218.z > 0.5;\n                bool _1233;\n                if (!_1226)\n                {\n                    _1233 = _1223.z > 0.5;\n                }\n                else\n                {\n                    _1233 = _1226;\n                }\n                if (_1233)\n                {\n                    int param_44 = _787 + 2;\n                    vec4 _1240 = fa_light_texel(param_44);\n                    vec3 _1244 = normalize(_1240.xyz);\n                    int param_45 = _787 + 4;\n                    vec4 _1249 = fa_light_texel(param_45);\n                    int param_46 = _787 + 5;\n                    vec4 _1254 = fa_light_texel(param_46);\n                    if (_1226)\n                    {\n                        vec3 _1262 = -to_light;\n                        float _1269 = _1240.w;\n                        float _1285 = 0.5 / max(dot(_1262, _1244) * (sqrt(max(1.0 - (_1269 * _1269), 0.0)) / max(_1269, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1218.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1262, _1249.xyz) * _1285), 0.5 - (dot(_1262, _1254.xyz) * _1285));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1223.z > 0.5)\n                    {\n                        vec2 param_49 = _1223.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1244;\n                        vec3 param_52 = _1249.xyz;\n                        vec3 param_53 = _1254.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6468 = _800.xyz * atten;\n    if (_791)\n    {\n        _6468 *= fa_light_tint;\n    }\n    int _1353;\n    if (_817)\n    {\n        _1353 = 0;\n    }\n    else\n    {\n        _1353 = ((_803 > 1.5) && (_803 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6468, atten, 1.0, dist, _1353);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3327 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3330 = _3327.w > 0.5;\n    bool _3340;\n    if (_3330)\n    {\n        _3340 = abs(d - _3327.x) <= tol;\n    }\n    else\n    {\n        _3340 = _3330;\n    }\n    if (_3340)\n    {\n        best = min(best, mod(floor(_3327.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2142 = fa_shadow_depth(param, param_1);\n    float _2146;\n    if (conv.x < 0.5)\n    {\n        _2146 = _2142;\n    }\n    else\n    {\n        _2146 = (conv.y * conv.z) / (conv.z - (_2142 * (conv.z - conv.y)));\n    }\n    return _2146;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2192 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2198 = vec2(cos(_2192), sin(_2192));\n    vec2 dir = _2198;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2207;\n        if (k < 0.0)\n        {\n            _2207 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2207 = k;\n        }\n        float _2226 = clamp((_2207 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2245 = sqrt((float(i) + 0.5) * 0.0625) * _2226;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2245));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2259 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2259 < (zr - (_2245 * plane)))\n            {\n                sum += _2259;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2287 = sum / cnt;\n        float _2297;\n        if (k < 0.0)\n        {\n            _2297 = (-k) / max(_2287, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2297 = k;\n        }\n        radius = clamp(((max(zr - _2287, 0.0) * unit) * _2297) / texel_m, 1.5, 16.0);\n        dir = _2198;\n    }\n    float lit = 0.0;\n    int _2323 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2323; i_1++)\n    {\n        float _2342 = sqrt((float(i_1) + 0.5) / float(_2323)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2342));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2342 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2323);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2547 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2554;\n    if (!_2547)\n    {\n        _2554 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2554 = _2547;\n    }\n    if (_2554)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2567 = fa_light_texel(param);\n    float _2568 = _2567.x;\n    if (_2568 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2577 = int(_2568 + 0.5);\n    int param_1 = _2577;\n    vec4 _2581 = fa_light_texel(param_1);\n    int param_2 = _2577 + 1;\n    vec4 _2586 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2589 = _2581.y;\n    if (_2589 > 0.0)\n    {\n        float _2606 = 1.0 - smoothstep(0.75 * _2589, _2589, length(world - fa_shadows[27].xyz));\n        fade = _2606;\n        if (_2606 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2581.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2630 = (_2577 + 2) + (face * 6);\n    int param_4 = _2630;\n    int param_5 = _2630 + 1;\n    int param_6 = _2630 + 3;\n    vec4 _2644 = fa_light_texel(param_6);\n    int param_7 = _2630 + 4;\n    vec4 _2649 = fa_light_texel(param_7);\n    int param_8 = _2630 + 5;\n    vec4 _2654 = fa_light_texel(param_8);\n    float _2666 = _2654.x * max(dot(_2644, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2671 = clamp(dot(n, l), 0.0, 1.0);\n    float _2694 = clamp(dot(n, _2644.xyz), -1.0, 1.0);\n    float _2713 = min(sqrt(1.0 - (_2694 * _2694)) / max(abs(dot(n, world - lpos)) / max(dot(_2644, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2716 = _2586.y;\n    float _2718;\n    if (_2716 > 0.0)\n    {\n        _2718 = _2716;\n    }\n    else\n    {\n        _2718 = 1.5 * _2666;\n    }\n    vec4 _2738 = vec4(world + (n * (_2718 * sqrt(1.0 - (_2671 * _2671)))), 1.0);\n    float _2742 = dot(_2644, _2738);\n    float _2745 = _2654.y;\n    if (_2742 < _2745)\n    {\n        return 1.0;\n    }\n    vec2 _2760 = vec2(dot(fa_light_texel(param_4), _2738), dot(fa_light_texel(param_5), _2738)) / vec2(_2742);\n    float _2762 = _2760.x;\n    bool _2765 = _2762 < _2649.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > _2649.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2760.y < _2649.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2760.y > _2649.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    if (_2792)\n    {\n        return 1.0;\n    }\n    float _2798 = _2586.x;\n    float _2800;\n    if (_2798 > 0.0)\n    {\n        _2800 = _2798;\n    }\n    else\n    {\n        _2800 = 1.5 * _2666;\n    }\n    vec2 param_9 = _2760;\n    vec4 param_10 = _2649;\n    float param_11 = _2742 - (_2800 * (1.0 + (0.5 * _2713)));\n    float param_12 = _2666;\n    float param_13 = 1.0;\n    float param_14 = _2654.z * 0.25;\n    float param_15 = (_2666 * min(_2713, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2745, _2654.z);\n    int param_17 = int(_2581.z + 0.5);\n    float param_18 = _2581.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3360 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3366;\n    if (_3360)\n    {\n        _3366 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3366 = _3360;\n    }\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    if (_3372)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3384 = fa_light_texel(param);\n        float _3385 = _3384.z;\n        if (_3385 > 0.5)\n        {\n            traced = true;\n            float _3398 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3404 = ((0.00200000009499490261077880859375 * _3398) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3410 = vec4(world, 1.0);\n            float _3415 = dot(fa_mesh_fs_params[28], _3410);\n            if (_3415 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3432 = vec2(dot(fa_mesh_fs_params[26], _3410), dot(fa_mesh_fs_params[27], _3410)) / vec2(_3415);\n                float _3437 = (_3432.x * 0.5) + 0.5;\n                float _3441;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3441 = (_3432.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3441 = 0.5 - (_3432.y * 0.5);\n                }\n                bool _3457 = _3437 >= 0.0;\n                bool _3463;\n                if (_3457)\n                {\n                    _3463 = _3437 < 1.0;\n                }\n                else\n                {\n                    _3463 = _3457;\n                }\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3441 >= 0.0;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3441 < 1.0;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                if (_3475)\n                {\n                    ivec2 _3482 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3493 = clamp(ivec2(vec2(_3437, _3441) * fa_mesh_fs_params[24].zw), ivec2(0), _3482 - ivec2(1));\n                    float _3497;\n                    if (_3385 < 1.5)\n                    {\n                        _3497 = 1.0;\n                    }\n                    else\n                    {\n                        _3497 = (_3385 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3512 = texelFetch(fa_screen_tex_fa_shadow_smp, _3493, 0);\n                    bool _3515 = _3512.w > 0.5;\n                    bool _3525;\n                    if (_3515)\n                    {\n                        _3525 = abs(_3398 - _3512.x) <= _3404;\n                    }\n                    else\n                    {\n                        _3525 = _3515;\n                    }\n                    if (_3525)\n                    {\n                        best = mod(floor(_3512.z / _3497), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3493 + ivec2(-1);\n                        ivec2 param_2 = _3482;\n                        float param_3 = _3398;\n                        float param_4 = _3404;\n                        float param_5 = _3497;\n                        float param_6 = best;\n                        float _3551 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3551;\n                        ivec2 param_7 = _3493 + ivec2(0, -1);\n                        ivec2 param_8 = _3482;\n                        float param_9 = _3398;\n                        float param_10 = _3404;\n                        float param_11 = _3497;\n                        float param_12 = _3551;\n                        float _3566 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3566;\n                        ivec2 param_13 = _3493 + ivec2(1, -1);\n                        ivec2 param_14 = _3482;\n                        float param_15 = _3398;\n                        float param_16 = _3404;\n                        float param_17 = _3497;\n                        float param_18 = _3566;\n                        float _3581 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3581;\n                        ivec2 param_19 = _3493 + ivec2(-1, 0);\n                        ivec2 param_20 = _3482;\n                        float param_21 = _3398;\n                        float param_22 = _3404;\n                        float param_23 = _3497;\n                        float param_24 = _3581;\n                        float _3596 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3596;\n                        ivec2 param_25 = _3493 + ivec2(1, 0);\n                        ivec2 param_26 = _3482;\n                        float param_27 = _3398;\n                        float param_28 = _3404;\n                        float param_29 = _3497;\n                        float param_30 = _3596;\n                        float _3611 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3611;\n                        ivec2 param_31 = _3493 + ivec2(-1, 1);\n                        ivec2 param_32 = _3482;\n                        float param_33 = _3398;\n                        float param_34 = _3404;\n                        float param_35 = _3497;\n                        float param_36 = _3611;\n                        float _3626 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3626;\n                        ivec2 param_37 = _3493 + ivec2(0, 1);\n                        ivec2 param_38 = _3482;\n                        float param_39 = _3398;\n                        float param_40 = _3404;\n                        float param_41 = _3497;\n                        float param_42 = _3626;\n                        float _3641 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3641;\n                        ivec2 param_43 = _3493 + ivec2(1);\n                        ivec2 param_44 = _3482;\n                        float param_45 = _3398;\n                        float param_46 = _3404;\n                        float param_47 = _3497;\n                        float param_48 = _3641;\n                        float _3656 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3656;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3659 = !traced;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    if (_3666)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2085;\n    if (i == 0)\n    {\n        _2085 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2101;\n        if (i == 1)\n        {\n            _2101 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2109;\n            if (i == 2)\n            {\n                _2109 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2109 = fa_shadows[24].w;\n            }\n            _2101 = _2109;\n        }\n        _2085 = _2101;\n    }\n    return _2085;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2388 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2393 = clamp(dot(n, l), 0.0, 1.0);\n    float _2399 = sqrt(1.0 - (_2393 * _2393));\n    float _2407 = min(_2399 / max(_2393, 0.20000000298023223876953125), 4.0);\n    float _2412;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2412 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2412 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2437 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2412 * _2399)), 1.0);\n    float _2444 = _2437.x;\n    bool _2447 = _2444 < fa_shadows[ci * 1 + 16].x;\n    bool _2456;\n    if (!_2447)\n    {\n        _2456 = _2444 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2456 = _2447;\n    }\n    bool _2465;\n    if (!_2456)\n    {\n        _2465 = _2437.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2465 = _2456;\n    }\n    bool _2474;\n    if (!_2465)\n    {\n        _2474 = _2437.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2474 = _2465;\n    }\n    bool _2481;\n    if (!_2474)\n    {\n        _2481 = _2437.z > 1.0;\n    }\n    else\n    {\n        _2481 = _2474;\n    }\n    if (_2481)\n    {\n        return -1.0;\n    }\n    float _2489;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2489 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2489 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2437.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2437.z - ((_2489 * (1.0 + (0.5 * _2407))) / _2388);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2388;\n    float param_5 = _2388 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2407, 3.0)) * 0.5) / _2388;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2867 = int(fa_shadows[25].x + 0.5);\n    if (_2867 < 1)\n    {\n        return 1.0;\n    }\n    float _2882 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2867 - 1;\n    if (_2882 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2894 = _2867 > 1;\n    bool _2901;\n    if (_2894)\n    {\n        _2901 = _2882 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    if (_2901)\n    {\n        ci = 1;\n    }\n    bool _2905 = _2867 > 2;\n    bool _2912;\n    if (_2905)\n    {\n        _2912 = _2882 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        ci = 2;\n    }\n    bool _2916 = _2867 > 3;\n    bool _2923;\n    if (_2916)\n    {\n        _2923 = _2882 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2923 = _2916;\n    }\n    if (_2923)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2934 = min(_2867, 4);\n    float _2975;\n    for (int c = ci; c < _2934; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2954 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2954;\n            break;\n        }\n        if (_2954 < 0.0)\n        {\n            continue;\n        }\n        s = _2954;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2975 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2975 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _2994 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2975, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2882 - (fa_shadow_split_at(param_7) - _2994)) / _2994, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3026;\n        if ((ci + 1) < _2867)\n        {\n            _3026 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3026 = 1.0;\n        }\n        s = mix(s, _3026, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3134 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3140;\n    if (_3134)\n    {\n        _3140 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3140 = _3134;\n    }\n    if (_3140)\n    {\n        float _3154 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3162 = vec4(fa_world_pos, 1.0);\n        float _3168 = dot(fa_mesh_fs_params[28], _3162);\n        if (_3168 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3187 = vec2(dot(fa_mesh_fs_params[26], _3162), dot(fa_mesh_fs_params[27], _3162)) / vec2(_3168);\n            float _3192 = (_3187.x * 0.5) + 0.5;\n            float _3196;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3196 = (_3187.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3196 = 0.5 - (_3187.y * 0.5);\n            }\n            bool _3212 = _3192 >= 0.0;\n            bool _3218;\n            if (_3212)\n            {\n                _3218 = _3192 < 1.0;\n            }\n            else\n            {\n                _3218 = _3212;\n            }\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3196 >= 0.0;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3196 < 1.0;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            if (_3230)\n            {\n                vec4 _3255 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3192, _3196) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3258 = _3255.w > 0.5;\n                bool _3274;\n                if (_3258)\n                {\n                    _3274 = abs(_3154 - _3255.x) <= (((0.00200000009499490261077880859375 * _3154) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3274 = _3258;\n                }\n                if (_3274)\n                {\n                    rt_hit = true;\n                    rt_vis = _3255.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3281 = !rt_hit;\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    if (_3288)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3304;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3304 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3304 = rt_vis;\n        }\n        return _3304;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4034 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4041;\n    if (!_4034)\n    {\n        _4041 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4041 = _4034;\n    }\n    if (_4041)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4054 = fa_light_texel(param);\n    float _4055 = _4054.y;\n    float len = _4055;\n    if (_4055 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4067 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4076 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4067);\n    if (_4076 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4082 = len;\n    float _4085 = min(_4082, 0.89999997615814208984375 * dist);\n    len = _4085;\n    float _4091 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4067);\n    float _4096 = _4091 + (0.5 * _4085);\n    vec3 _4102 = world + (gn * _4091);\n    float _4104 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4166;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4120 = (float(k) + _4104) * 0.083333335816860198974609375;\n        vec3 _4128 = _4102 + (l * (_4120 * len));\n        vec4 _4134 = vec4(_4128, 1.0);\n        float _4139 = dot(fa_mesh_fs_params[28], _4134);\n        if (_4139 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4157 = vec2(dot(fa_mesh_fs_params[26], _4134), dot(fa_mesh_fs_params[27], _4134)) / vec2(_4139);\n        float _4161 = _4157.x * 0.5;\n        float _4162 = _4161 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4166 = (_4157.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4166 = 0.5 - (_4157.y * 0.5);\n        }\n        bool _4182 = _4162 < 0.0;\n        bool _4189;\n        if (!_4182)\n        {\n            _4189 = _4162 >= 1.0;\n        }\n        else\n        {\n            _4189 = _4182;\n        }\n        bool _4196;\n        if (!_4189)\n        {\n            _4196 = _4166 < 0.0;\n        }\n        else\n        {\n            _4196 = _4189;\n        }\n        bool _4203;\n        if (!_4196)\n        {\n            _4203 = _4166 >= 1.0;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        if (_4203)\n        {\n            break;\n        }\n        vec4 _4227 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4162, _4166) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4227.w < 0.5)\n        {\n            continue;\n        }\n        float _4245 = (dot(fa_mesh_fs_params[29].xyz, _4128) + fa_mesh_fs_params[29].w) - _4227.x;\n        if ((_4245 > _4091) && (_4245 < _4096))\n        {\n            occ = max(occ, (1.0 - (_4120 * _4120)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4162, 0.5 - _4161), min(_4166, 1.0 - _4166))));\n        }\n    }\n    return 1.0 - (occ * _4076);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4377 = fa_baked_keep(param);\n    if (_4377 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4403 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6494 = _4403.color;\n    float _6495 = _4403.attenuation;\n    float _6496 = _4403.shadow;\n    bool _4406 = _4403.type == 0;\n    if (_4406 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4403.direction;\n        float _4417 = fa_shadow_factor(param_5, param_6);\n        _6496 = _4417;\n        _6494 *= _4417;\n    }\n    else\n    {\n        bool _4428 = _4403.type != 0;\n        bool _4434;\n        if (_4428)\n        {\n            _4434 = _6495 > 0.0;\n        }\n        else\n        {\n            _4434 = _4428;\n        }\n        if (_4434)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4403.direction;\n            float _4453 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6496 = _4453;\n            _6494 *= _4453;\n        }\n    }\n    bool _4463 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4469;\n    if (_4463)\n    {\n        _4469 = _6495 > 0.0;\n    }\n    else\n    {\n        _4469 = _4463;\n    }\n    if (_4469)\n    {\n        float _4476;\n        if (_4406)\n        {\n            _4476 = 1000000000.0;\n        }\n        else\n        {\n            _4476 = _4403._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4403.direction;\n        float param_18 = _4476;\n        float _4494 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6496 *= _4494;\n        _6494 *= _4494;\n    }\n    float _4507 = _6495;\n    float _4508 = _4507 * _4377;\n    _6495 = _4508;\n    vec3 _4512 = _6494;\n    vec3 _4513 = _4512 * _4377;\n    _6494 = _4513;\n    return LightSample(_4403.direction, _4513, _4508, _6496, _4403._distance, _4403.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4527;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _4527 = 1.0;\n    }\n    else\n    {\n        _4527 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _4527;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3054 = int(fa_shadows[25].x + 0.5);\n    float _3064 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3069 = _3054 > 0;\n    bool _3078;\n    if (_3069)\n    {\n        int param = _3054 - 1;\n        _3078 = _3064 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3078 = _3069;\n    }\n    if (_3078)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3084 = _3054 > 1;\n        bool _3091;\n        if (_3084)\n        {\n            _3091 = _3064 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3091 = _3084;\n        }\n        if (_3091)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3097 = _3054 > 2;\n        bool _3104;\n        if (_3097)\n        {\n            _3104 = _3064 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3104 = _3097;\n        }\n        if (_3104)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3110 = _3054 > 3;\n        bool _3117;\n        if (_3110)\n        {\n            _3117 = _3064 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3117 = _3110;\n        }\n        if (_3117)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _4614 = ivec2(frag) & ivec2(3);\n    int _4617 = _4614.x;\n    int _4620 = _4614.y;\n    int _4621 = _4620 & 1;\n    int _4634 = _4620 >> 1;\n    return (float((4 * ((2 * ((_4617 & 1) ^ _4621)) + _4621)) + ((2 * ((_4617 >> 1) ^ _4634)) + _4634)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _4657 = fa_mesh_fs_params[54].z > 0.5;\n    if (_4657)\n    {\n        vec3 param = c;\n        vec3 _4662 = fa_linear_to_srgb(param);\n        c = _4662;\n    }\n    float _4667 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _4672;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _4672 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4672 = 0.5;\n    }\n    c = floor((c * _4667) + vec3(_4672)) / vec3(_4667);\n    if (_4657)\n    {\n        vec3 param_2 = c;\n        vec3 _4698 = fa_srgb_to_linear(param_2);\n        c = _4698;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6285 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6285 = -_6285;\n    }\n    vec2 param = fa_uv;\n    vec2 _5824 = fa_retro_uv(param);\n    vec3 _5834 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n    Surface _5842 = fa_standard_surface(param_2);\n    vec3 _6316 = _5842.albedo;\n    float _6317 = _5842.alpha;\n    vec3 _6318 = _5842.normal;\n    float _6319 = _5842.metallic;\n    float _6320 = _5842.roughness;\n    float _6321 = _5842.occlusion;\n    vec3 _6322 = _5842.emission;\n    float _6323 = _5842.clearcoat;\n    float _6324 = _5842.clearcoat_roughness;\n    vec3 _6325 = _5842.sheen_color;\n    float _6326 = _5842.sheen_roughness;\n    float _6327 = _5842.anisotropy;\n    float _6328 = _5842.anisotropy_rotation;\n    float _6329 = _5842.specular;\n    float _6330 = _5842.ior;\n    vec3 _6331 = _5842.specular_color;\n    float _6332 = _5842.transmission;\n    float _6333 = _5842.thickness;\n    vec3 _6334 = _5842.attenuation_color;\n    float _6335 = _5842.attenuation_distance;\n    float _6336 = _5842.hair;\n    float _6337 = _5842.hair_shift;\n    float _6338 = _5842.hair_secondary_shift;\n    vec3 _6339 = _5842.hair_secondary_color;\n    float _6340 = _5842.hair_wrap;\n    vec2 _6341 = _5842.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n    Surface param_4 = _5842;\n    surface(param_3, param_4);\n    _6316 = param_4.albedo;\n    _6317 = param_4.alpha;\n    _6318 = param_4.normal;\n    _6319 = param_4.metallic;\n    _6320 = param_4.roughness;\n    _6321 = param_4.occlusion;\n    _6322 = param_4.emission;\n    _6323 = param_4.clearcoat;\n    _6324 = param_4.clearcoat_roughness;\n    _6325 = param_4.sheen_color;\n    _6326 = param_4.sheen_roughness;\n    _6327 = param_4.anisotropy;\n    _6328 = param_4.anisotropy_rotation;\n    _6329 = param_4.specular;\n    _6330 = param_4.ior;\n    _6331 = param_4.specular_color;\n    _6332 = param_4.transmission;\n    _6333 = param_4.thickness;\n    _6334 = param_4.attenuation_color;\n    _6335 = param_4.attenuation_distance;\n    _6336 = param_4.hair;\n    _6337 = param_4.hair_shift;\n    _6338 = param_4.hair_secondary_shift;\n    _6339 = param_4.hair_secondary_color;\n    _6340 = param_4.hair_wrap;\n    _6341 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6285;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6316 = param_7;\n    _6318 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6316;\n    }\n    else\n    {\n        vec3 _5881 = _6318;\n        vec3 _5882 = normalize(_5881);\n        _6318 = _5882;\n        vec3 param_9 = _5882;\n        vec3 lit = (fa_indirect_diffuse(param_9) * _6316) * _6321;\n        int _5901 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5901; ln++)\n        {\n            int param_10 = ln;\n            int _5914 = fa_cl_light(param_10);\n            int param_11 = _5914;\n            if (fa_baked_keep(param_11) <= 0.0)\n            {\n                continue;\n            }\n            int param_12 = _5914;\n            vec3 param_13 = fa_world_pos;\n            vec3 param_14 = _6285;\n            LightSample _5930 = fa_light_shadowed(param_12, param_13, param_14);\n            SurfaceInput param_15 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n            Surface param_16 = Surface(_6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334, _6335, _6336, _6337, _6338, _6339, _6340, _6341);\n            LightSample param_17 = _5930;\n            lit += light(param_15, param_16, param_17);\n        }\n        result = lit;\n    }\n    vec3 _5945 = result;\n    vec3 _5946 = _5945 + _6322;\n    result = _5946;\n    vec3 param_18 = _5946;\n    vec3 param_19 = fa_world_pos;\n    result = fa_shadow_debug(param_18, param_19);\n    bool _5955 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5962;\n    if (!_5955)\n    {\n        _5962 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5962 = _5955;\n    }\n    if (_5962)\n    {\n        vec3 _5971 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5977 = dot(_5971, fa_mesh_fs_params[9].xyz);\n        bool _5981 = fa_mesh_fs_params[9].w > 0.5;\n        float _5982;\n        if (_5981)\n        {\n            _5982 = _5977;\n        }\n        else\n        {\n            _5982 = length(_5971);\n        }\n        float _5994 = _5982 - fa_mesh_fs_params[8].x;\n        if (_5994 > 0.0)\n        {\n            float _6003 = fa_mesh_fs_params[7].w * _5994;\n            float tau = _6003 * _6003;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6019;\n                if (_5981)\n                {\n                    _6019 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5977);\n                }\n                else\n                {\n                    _6019 = fa_mesh_fs_params[0].y;\n                }\n                float _6040 = mix(_6019, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5982, 0.0, 1.0));\n                float _6044 = fa_world_pos.y - _6040;\n                float _6049 = _6040 - fa_mesh_fs_params[8].z;\n                float _6054 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6057 = _6049 <= 0.0;\n                bool _6058 = !_6057;\n                bool _6064;\n                if (_6058)\n                {\n                    _6064 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6064 = _6057;\n                }\n                float _6065;\n                if (_6064)\n                {\n                    _6065 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6065 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6049, 80.0));\n                }\n                bool _6092;\n                if (_6058)\n                {\n                    _6092 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6092 = _6057;\n                }\n                float _6093;\n                if (_6092)\n                {\n                    _6093 = fa_mesh_fs_params[8].y * _6049;\n                }\n                else\n                {\n                    _6093 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6049, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6118 = _6054 <= 0.0;\n                bool _6125;\n                if (!_6118)\n                {\n                    _6125 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6125 = _6118;\n                }\n                float _6126;\n                if (_6125)\n                {\n                    _6126 = fa_mesh_fs_params[8].y * _6054;\n                }\n                else\n                {\n                    _6126 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6054, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6153;\n                if (abs(_6044) < 0.001000000047497451305389404296875)\n                {\n                    _6153 = _6065;\n                }\n                else\n                {\n                    _6153 = (_6126 - _6093) / _6044;\n                }\n                tau += (_5994 * max(_6153, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_5982 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_20 = result;\n        vec3 _6223 = fa_retro_depth(param_20);\n        result = _6223;\n    }\n    fa_frag_color = vec4(result, _6317);\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_59",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_252",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_443",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2095",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "inst_name": "_4533",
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
      }
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _408 = int(fa_skin[0].y);\n    if (_408 < 0)\n    {\n        return;\n    }\n    int param = _408;\n    vec4 _417 = fa_pal_texel(param);\n    int _423 = min(int(_417.x), 64);\n    int _427 = int(_417.y);\n    int _432 = max(int(_417.z), 1);\n    int _436 = int(_417.w);\n    int _439 = _436 & 1;\n    int _440 = 1 + _439;\n    int _444 = _440 + ((_436 >> 1) & 1);\n    if (gl_VertexID >= _427)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _484;\n    for (int i = 0; i < _423; i++)\n    {\n        int param_1 = (_408 + 1) + (i >> 1);\n        vec4 _479 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _484 = _479.xy;\n        }\n        else\n        {\n            _484 = _479.zw;\n        }\n        int _502 = ((int(_484.x) * _427) + gl_VertexID) * _444;\n        int param_2 = _502;\n        int param_3 = _432;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _484.y);\n        if (shading)\n        {\n            if (_439 != 0)\n            {\n                int param_4 = _502 + 1;\n                int param_5 = _432;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _484.y);\n            }\n            if ((_436 & 2) != 0)\n            {\n                int param_6 = _502 + _440;\n                int param_7 = _432;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _484.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _561 = tangent;\n    vec3 _563 = _561.xyz + dt;\n    tangent.x = _563.x;\n    tangent.y = _563.y;\n    tangent.z = _563.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _274 = int(fa_skin[0].x);\n    if (_274 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _309 = _274 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _309;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _309 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _309 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _179 = cross(model[1].xyz, model[2].xyz);\n    float _183 = (dot(model[0].xyz, _179) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_179 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _183, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _183), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _94;\n    if (_86)\n    {\n        _94 = p.w > 0.0;\n    }\n    else\n    {\n        _94 = _86;\n    }\n    if (_94)\n    {\n        vec2 _108 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _109 = p;\n        float _112 = p.w;\n        float _123 = p.w;\n        vec2 _124 = (floor(((_109.xy / vec2(_112)) * _108) + vec2(0.5)) / _108) * _123;\n        p.x = _124.x;\n        p.y = _124.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _136;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _136 = uv * p.w;\n    }\n    else\n    {\n        _136 = uv;\n    }\n    return _136;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _736 = _595.world_pos;\n    fa_world_pos = _736;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_736, 1.0);\n    vec4 _624 = fa_retro_snap(param_6);\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _624;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    fa_shade_vertex(param_5, param_6, param_7, param_8, param_9, param_10);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _4598;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _4598 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4598 = uv;\n    }\n    return _4598;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1371 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1378;\n    if (!_1371)\n    {\n        _1378 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1378 = _1371;\n    }\n    bool _1386;\n    if (!_1378)\n    {\n        _1386 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1393;\n    if (!_1386)\n    {\n        _1393 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1393 = _1386;\n    }\n    bool _1400;\n    if (!_1393)\n    {\n        _1400 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1400 = _1393;\n    }\n    if (_1400)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1410 = vec4(world_pos, 1.0);\n    float _1416 = dot(fa_mesh_fs_params[16], _1410);\n    if (!(_1416 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1438 = vec2(dot(fa_mesh_fs_params[14], _1410), dot(fa_mesh_fs_params[15], _1410)) / vec2(_1416);\n    int _1442 = int(fa_mesh_fs_params[18].x);\n    int _1446 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1446) + clamp(int(floor(((_1438.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1446 - 1)) * _1442)) + clamp(int(floor(((_1438.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1442 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1522 = fa_cluster_texel(param);\n    return ivec2(int(_1522.x), int(_1522.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _4322 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _4325 = fwidth(_4322);\n    bool _4328 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4335;\n    if (!_4328)\n    {\n        _4335 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _4335 = _4328;\n    }\n    if (_4335)\n    {\n        fa_rt_slope = min(1.5 * _4325, 0.100000001490116119384765625 * _4322);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _4351 = fa_cluster_lookup(param);\n    fa_cl_slot = _4351.x;\n    fa_cl_local = _4351.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _4582 = fa_linear_to_srgb(param);\n        c = _4582;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _4590 = fa_srgb_to_linear(param_1);\n            c = _4590;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _326;\n    if (i.front_facing)\n    {\n        _326 = i.world_normal;\n    }\n    else\n    {\n        _326 = -i.world_normal;\n    }\n    vec3 _350 = normalize(i.world_tangent.xyz - (_326 * dot(_326, i.world_tangent.xyz)));\n    vec3 _377 = normalize(((_350 * m.x) + ((cross(_326, _350) * i.world_tangent.w) * m.y)) + (_326 * m.z));\n    vec3 _380;\n    if (i.front_facing)\n    {\n        _380 = _377;\n    }\n    else\n    {\n        _380 = -_377;\n    }\n    return _380;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _4730 = fa_tex_fix(param_2, param_3);\n    vec4 _6718 = base_t;\n    _6718.x = _4730.x;\n    _6718.y = _4730.y;\n    _6718.z = _4730.z;\n    base_t = _6718;\n    vec4 _4744 = (_6718 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _6514 = i.world_normal;\n    vec2 _6537 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _4780 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_4780 * 2.0) - vec3(1.0);\n        bool _4787 = fa_mesh_fs_params[57].w > 0.5;\n        bool _4794;\n        if (_4787)\n        {\n            _4794 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _4794 = _4787;\n        }\n        if (_4794)\n        {\n            _6537 = m.xy;\n        }\n        else\n        {\n            vec3 _4803 = m;\n            vec2 _4805 = _4803.xy * fa_mesh_fs_params[6].x;\n            vec3 _6726 = _4803;\n            _6726.x = _4805.x;\n            _6726.y = _4805.y;\n            m = _6726;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _6726;\n            _6514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _4835 = fa_tex_fix(param_12, param_13);\n    vec4 _6729 = mrt;\n    _6729.x = _4835.x;\n    _6729.y = _4835.y;\n    _6729.z = _4835.z;\n    mrt = _6729;\n    vec4 _4865 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _4865.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _4876 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _4908 = fa_tex_fix(param_20, param_21);\n    float _6519 = fa_mesh_fs_params[20].x;\n    float _6520 = fa_mesh_fs_params[20].y;\n    float _6523 = fa_mesh_fs_params[20].z;\n    float _6522 = fa_mesh_fs_params[21].w;\n    float _6525 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _6519 *= _4876.y;\n            _6520 *= _4876.z;\n            _6522 *= _4865.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _6523 *= mrt.x;\n            _6525 *= mrt.w;\n        }\n    }\n    return Surface(_4744.xyz, _4744.w, _6514, clamp(fa_mesh_fs_params[5].x * _4835.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _4835.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_4876.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _4908), _6519, _6520, fa_mesh_fs_params[21].xyz, _6522, _6523, fa_mesh_fs_params[20].w, _6525, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _6537);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1602 = rect.zw - rect.xy;\n    vec2 _1606 = _1602 * atlas;\n    vec2 _1610 = ddx * _1606;\n    vec2 _1614 = ddy * _1606;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1602), clamp(0.5 * log2(max(max(dot(_1610, _1610), dot(_1614, _1614)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1647 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return;\n    }\n    vec3 _1660 = dFdx(world_pos);\n    vec3 _1663 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1667 = fa_cluster_texel(param);\n    int _1671 = int(_1667.w);\n    if (_1671 < 1)\n    {\n        return;\n    }\n    int _1681 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1681;\n    vec4 _1685 = fa_light_texel(param_1);\n    vec2 _1688 = _1685.yz;\n    int _1692 = int(_1685.w);\n    int param_2 = _1681 + 1;\n    vec4 _1697 = fa_light_texel(param_2);\n    float _1698 = _1697.x;\n    int _1704 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1708 = int(_1667.z);\n    vec3 _1973;\n    for (int k = 0; k < _1671; k++)\n    {\n        int _1721 = _1708 + k;\n        int param_3 = _1692 + (_1721 >> 2);\n        int _1738 = (_1681 + 2) + (int(fa_light_texel(param_3)[_1721 & 3]) * 7);\n        int param_4 = _1738 + 6;\n        vec4 _1743 = fa_light_texel(param_4);\n        if (((int(_1743.w + 0.5) >> _1704) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1738;\n        vec4 _1758 = fa_light_texel(param_5);\n        int param_6 = _1738 + 1;\n        vec4 _1763 = fa_light_texel(param_6);\n        int param_7 = _1738 + 2;\n        vec4 _1768 = fa_light_texel(param_7);\n        vec3 _1771 = _1758.xyz;\n        float _1776 = dot(_1771, world_pos) + _1758.w;\n        vec3 _1778 = _1763.xyz;\n        float _1783 = dot(_1778, world_pos) + _1763.w;\n        vec3 _1785 = _1768.xyz;\n        float _1790 = dot(_1785, world_pos) + _1768.w;\n        bool _1795 = abs(_1776) > 0.5;\n        bool _1803;\n        if (!_1795)\n        {\n            _1803 = abs(_1783) > 0.5;\n        }\n        else\n        {\n            _1803 = _1795;\n        }\n        bool _1811;\n        if (!_1803)\n        {\n            _1811 = abs(_1790) > 0.5;\n        }\n        else\n        {\n            _1811 = _1803;\n        }\n        if (_1811)\n        {\n            continue;\n        }\n        float _1826 = clamp(dot(geo_normal, normalize(_1785)) * _1743.z, 0.0, 1.0);\n        if (_1826 <= 0.0)\n        {\n            continue;\n        }\n        float _1846 = (clamp((0.5 - abs(_1790)) * 10.0, 0.0, 1.0) * _1826) * _1743.x;\n        vec2 _1854 = vec2(_1776 + 0.5, 0.5 - _1783);\n        vec2 _1864 = vec2(dot(_1771, _1660), dot(_1778, _1660));\n        vec2 _1874 = vec2(dot(_1771, _1663), dot(_1778, _1663));\n        int param_8 = _1738 + 5;\n        vec4 _1879 = fa_light_texel(param_8);\n        int param_9 = _1738 + 3;\n        vec4 _1884 = fa_light_texel(param_9);\n        int param_10 = _1738 + 4;\n        vec4 _1889 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _1879.xyz;\n        bool _1899 = _1884.z > _1884.x;\n        if (_1899)\n        {\n            vec4 param_11 = _1884;\n            vec2 param_12 = _1854;\n            vec2 param_13 = _1688;\n            vec2 param_14 = _1864;\n            vec2 param_15 = _1874;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1698 > 0.5) && (_1698 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _1925 = fa_dc_to_linear(param_16);\n                vec4 _6614 = tx;\n                _6614.x = _1925.x;\n                _6614.y = _1925.y;\n                _6614.z = _1925.z;\n                tx = _6614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_1846 * tex_a) * _1879.w, 0.0, 1.0)));\n        if (_1889.z > _1889.x)\n        {\n            vec4 param_17 = _1889;\n            vec2 param_18 = _1854;\n            vec2 param_19 = _1688;\n            vec2 param_20 = _1864;\n            vec2 param_21 = _1874;\n            vec4 _1969 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1698 > 1.5)\n            {\n                vec3 param_22 = _1969.xyz;\n                vec3 _1979 = fa_dc_to_srgb(param_22);\n                _1973 = _1979;\n            }\n            else\n            {\n                _1973 = _1969.xyz;\n            }\n            vec3 _1988 = (_1973 * 2.0) - vec3(1.0);\n            vec2 _1993 = _1988.xy * _1743.y;\n            vec3 _2015 = (normalize(_1771) * _1993.x) + (normalize(_1778) * _1993.y);\n            vec3 _2018 = normalize(normal);\n            normal = normalize(mix(_2018, normalize((_2018 * max(_1988.z, 0.0500000007450580596923828125)) + (_2015 - (_2018 * dot(_2018, _2015)))), vec3(clamp(_1846 * (_1899 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _3785 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _3785;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _3894 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _3900 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_3894 > 0.0005000000237487256526947021484375)\n    {\n        if (_3900)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3894;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _3894;\n        }\n    }\n    bool _3952 = fa_mesh_fs_params[42].w > 0.0;\n    if (_3952)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _3983 = fa_mesh_fs_params[47].w > 0.0;\n    if (_3983)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_3900 || _3952) || _3983)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _3805 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3808 = _3805.x;\n    float _3810 = _3805.z;\n    vec2 e = vec2(_3808, _3810);\n    if (_3805.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_3810)) * ((_3808 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3808)) * ((_3810 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _5038 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _5043 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _5048 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _5053 = fa_light_texel(param_3);\n    bool _5056 = _5053.z < 0.5;\n    bool _5064;\n    if (!_5056)\n    {\n        _5064 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _5064 = _5056;\n    }\n    if (_5064)\n    {\n        return vec3(0.0);\n    }\n    float _5071 = max(_5038.w, 9.9999997473787516355514526367188e-05);\n    vec3 _5074 = _5043.xyz;\n    vec3 _5078 = _5038.xyz;\n    vec3 _5082 = (fa_world_pos - _5078) / vec3(_5071);\n    vec3 _5091 = min(_5082 + vec3(0.5), (_5074 - vec3(0.5)) - _5082);\n    float _5100 = min(_5091.x, min(_5091.y, _5091.z));\n    if (!(_5100 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _5115 = _5074 - vec3(1.0);\n    vec3 _5116 = clamp(_5082, vec3(0.0), _5115);\n    vec3 _5124 = min(floor(_5116), max(_5074 - vec3(2.0), vec3(0.0)));\n    vec3 _5128 = _5116 - _5124;\n    vec3 _5140 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _5071));\n    int _5145 = int(_5048.y + 0.5);\n    float _5150 = 0.3257350027561187744140625 * n.y;\n    float _5154 = 0.3257350027561187744140625 * n.z;\n    float _5158 = 0.3257350027561187744140625 * n.x;\n    float _5165 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _5172 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _5181 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _5188 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _5201 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _5208 = 8 + int(_5053.w);\n    float _5235;\n    float _5248;\n    float _5262;\n    for (int k = 0; k < _5208; k++)\n    {\n        float _5221 = float(k & 1);\n        float _5225 = float((k >> 1) & 1);\n        float _5229 = float((k >> 2) & 1);\n        if (_5221 > 0.5)\n        {\n            _5235 = _5128.x;\n        }\n        else\n        {\n            _5235 = 1.0 - _5128.x;\n        }\n        if (_5225 > 0.5)\n        {\n            _5248 = _5128.y;\n        }\n        else\n        {\n            _5248 = 1.0 - _5128.y;\n        }\n        if (_5229 > 0.5)\n        {\n            _5262 = _5128.z;\n        }\n        else\n        {\n            _5262 = 1.0 - _5128.z;\n        }\n        float _5272 = (_5235 * _5248) * _5262;\n        if (!(_5272 > 0.0))\n        {\n            continue;\n        }\n        vec3 _5285 = min(_5124 + vec3(_5221, _5225, _5229), _5115);\n        int _5305 = int(((_5048.x + _5285.x) + (_5043.x * (_5285.y + (_5043.y * _5285.z)))) + 0.5);\n        vec2 _5320 = vec2(float(_5305 % _5145) * 10.0, 1024.0 + (float(_5305 / _5145) * 11.0));\n        vec2 param_4 = _5320 + vec2(9.5, 10.5);\n        vec4 _5328 = fa_gi_fetch(param_4);\n        bool _5331 = _5328.y < 0.5;\n        bool _5340;\n        if (!_5331)\n        {\n            _5340 = _5328.x > _5053.y;\n        }\n        else\n        {\n            _5340 = _5331;\n        }\n        if (_5340)\n        {\n            continue;\n        }\n        vec3 _5352 = _5140 - (_5078 + (_5285 * _5071));\n        float _5355 = length(_5352);\n        vec3 _5361 = _5352 / vec3(max(_5355, 9.9999997473787516355514526367188e-05));\n        float _5371 = max(9.9999997473787516355514526367188e-05, (dot(-_5361, n) + 1.0) * 0.5);\n        float w = _5272 * (_5371 * _5371);\n        vec3 param_5 = _5361;\n        vec2 param_6 = (_5320 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _5391 = fa_gi_fetch(param_6);\n        float _5398 = _5355 / max(_5048.z, 9.9999997473787516355514526367188e-05);\n        float _5401 = _5391.x;\n        if (_5398 > _5401)\n        {\n            float _5414 = max(_5391.y - (_5401 * _5401), 0.0);\n            float _5419 = _5398 - _5401;\n            float _5428 = _5414 / max(_5414 + (_5419 * _5419), 9.9999999600419720025001879548654e-13);\n            w *= ((_5428 * _5428) * _5428);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _5320 + vec2(0.5, 10.5);\n        vec2 param_8 = _5320 + vec2(1.5, 10.5);\n        vec2 param_9 = _5320 + vec2(2.5, 10.5);\n        vec2 param_10 = _5320 + vec2(3.5, 10.5);\n        vec2 param_11 = _5320 + vec2(4.5, 10.5);\n        vec2 param_12 = _5320 + vec2(5.5, 10.5);\n        vec2 param_13 = _5320 + vec2(6.5, 10.5);\n        vec2 param_14 = _5320 + vec2(7.5, 10.5);\n        vec2 param_15 = _5320 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _5150)) + (fa_gi_fetch(param_9).xyz * _5154)) + (fa_gi_fetch(param_10).xyz * _5158)) + (fa_gi_fetch(param_11).xyz * _5165)) + (fa_gi_fetch(param_12).xyz * _5172)) + (fa_gi_fetch(param_13).xyz * _5181)) + (fa_gi_fetch(param_14).xyz * _5188)) + (fa_gi_fetch(param_15).xyz * _5201)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_5100 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _5556;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _5556 = _5053.x;\n    }\n    else\n    {\n        _5556 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_5048.w * _5556);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _5580 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _5585 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _5590 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _5590) && (k < 8); k++)\n    {\n        int param = _5585 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _5580;\n        vec3 _5615 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5620 = param_3 * left;\n        acc += (_5615 * _5620);\n        left -= _5620;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _5649 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5649;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _5691 = vec4(fa_world_pos, 1.0);\n        vec2 _5710 = vec2(dot(fa_mesh_fs_params[26], _5691), dot(fa_mesh_fs_params[27], _5691)) / vec2(max(dot(fa_mesh_fs_params[28], _5691), 9.9999997473787516355514526367188e-05));\n        float _5719;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _5719 = (_5710.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5719 = 0.5 - (_5710.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_5710.x * 0.5) + 0.5, _5719) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4292;\n    if (fa_lm.z > 0.5)\n    {\n        _4292 = 0.0;\n    }\n    else\n    {\n        _4292 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _4303 = _4292 < 1.0;\n    bool _4309;\n    if (_4303)\n    {\n        int param = li;\n        _4309 = fa_light_baked(param);\n    }\n    else\n    {\n        _4309 = _4303;\n    }\n    return _4309 ? _4292 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _621 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _634 = (c - (ru * hx)) - p;\n        vec3 _640 = ru * (2.0 * hx);\n        float _646 = max(dot(_640, _640), 9.9999999392252902907785028219223e-09);\n        float _650 = dot(_634, _640);\n        float t = clamp((-_650) / _646, 0.0, 1.0);\n        if (_621)\n        {\n            float _665 = dot(r, _640);\n            float _671 = _646 - (_665 * _665);\n            if (abs(_671) > (9.9999997473787516355514526367188e-06 * _646))\n            {\n                t = clamp(((dot(r, _634) * _665) - _650) / _671, 0.0, 1.0);\n            }\n        }\n        return (p + _634) + (_640 * t);\n    }\n    vec3 q = p;\n    float _703 = dot(r, axis);\n    bool _711;\n    if (_621)\n    {\n        _711 = abs(_703) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _711 = _621;\n    }\n    if (_711)\n    {\n        float _721 = dot(c - p, axis) / _703;\n        if (_721 > 0.0)\n        {\n            q = p + (r * _721);\n        }\n    }\n    vec3 _734 = q - c;\n    vec2 xy = vec2(dot(_734, ru), dot(_734, uu));\n    if (shape > 0.5)\n    {\n        float _749 = length(xy);\n        if (_749 > hx)\n        {\n            xy *= (hx / _749);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _541 = dot(d, right);\n    float _545 = dot(d, up);\n    float _556;\n    if (((_541 * _541) + (_545 * _545)) > 1.0000000133514319600180897396058e-10)\n    {\n        _556 = atan(_545, _541) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _556 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_556 - floor(_556)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _392 = abs(d);\n    float _394 = _392.x;\n    float _396 = _392.y;\n    bool _397 = _394 >= _396;\n    bool _405;\n    if (_397)\n    {\n        _405 = _394 >= _392.z;\n    }\n    else\n    {\n        _405 = _397;\n    }\n    int _406;\n    if (_405)\n    {\n        _406 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _420;\n        if (_396 >= _392.z)\n        {\n            _420 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _420 = (d.z > 0.0) ? 4 : 5;\n        }\n        _406 = _420;\n    }\n    return _406;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _787 = fa_light_base(param);\n    bool _791 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _787;\n    vec4 _795 = fa_light_texel(param_1);\n    int param_2 = _787 + 1;\n    vec4 _800 = fa_light_texel(param_2);\n    float _803 = _800.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _815 = _791 && (_803 > 2.5);\n    fa_light_is_area = _815;\n    bool _817 = _803 < 0.5;\n    vec3 l;\n    if (_817)\n    {\n        l = normalize(_795.xyz);\n        if (_791)\n        {\n            int param_3 = _787 + 6;\n            vec4 _831 = fa_light_texel(param_3);\n            if (_831.z > 0.5)\n            {\n                int param_4 = _787 + 4;\n                vec4 _841 = fa_light_texel(param_4);\n                int param_5 = _787 + 5;\n                vec4 _846 = fa_light_texel(param_5);\n                vec2 param_6 = _831.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _841.xyz) * _841.w, (-dot(world_pos, _846.xyz)) * _846.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _876 = _795.xyz;\n        vec3 _878 = _876 - world_pos;\n        vec3 to_light = _878;\n        float _881 = length(_878);\n        float reach = _881;\n        bool front = true;\n        if (_815)\n        {\n            int param_8 = _787 + 7;\n            reach = max(_881 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _787 + 4;\n            vec4 _905 = fa_light_texel(param_9);\n            int param_10 = _787 + 5;\n            vec4 _910 = fa_light_texel(param_10);\n            int param_11 = _787 + 6;\n            vec4 _915 = fa_light_texel(param_11);\n            float _916 = _915.w;\n            int param_12 = _787 + 2;\n            vec3 _923 = normalize(fa_light_texel(param_12).xyz);\n            bool _925 = _916 > 1.5;\n            bool _933;\n            if (!_925)\n            {\n                _933 = dot(_923, to_light) < 0.0;\n            }\n            else\n            {\n                _933 = _925;\n            }\n            front = _933;\n            vec3 r = vec3(0.0);\n            vec3 _942 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _946 = dot(n, n) > 0.5;\n            bool _954;\n            if (_946)\n            {\n                _954 = dot(_942, _942) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _954 = _946;\n            }\n            if (_954)\n            {\n                r = reflect(-normalize(_942), normalize(n));\n            }\n            vec3 param_13 = _876;\n            vec3 param_14 = _923;\n            vec3 param_15 = _905.xyz;\n            vec3 param_16 = _910.xyz;\n            float param_17 = _905.w;\n            float param_18 = _910.w;\n            float param_19 = _916;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _990 = length(to_light);\n        dist = _990;\n        l = to_light / vec3(max(_990, 9.9999997473787516355514526367188e-05));\n        float _1004 = reach / max(_795.w, 0.001000000047497451305389404296875);\n        float _1010 = clamp(1.0 - (_1004 * _1004), 0.0, 1.0);\n        float _1012;\n        if (front)\n        {\n            _1012 = _1010 * _1010;\n        }\n        else\n        {\n            _1012 = 0.0;\n        }\n        atten = _1012;\n        bool _1023 = _803 < 2.5;\n        if ((_803 > 1.5) && _1023)\n        {\n            int param_22 = _787 + 2;\n            vec4 _1031 = fa_light_texel(param_22);\n            float _1041 = _1031.w;\n            int param_23 = _787 + 3;\n            vec4 _1046 = fa_light_texel(param_23);\n            float _1047 = _1046.x;\n            float cos_inner = _1047;\n            if (_1047 > 1.5)\n            {\n                cos_inner = mix(_1041, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1041, cos_inner, dot(-l, normalize(_1031.xyz)));\n        }\n        if (_791 && (_803 < 1.5))\n        {\n            int param_24 = _787 + 6;\n            vec4 _1071 = fa_light_texel(param_24);\n            if (_1071.z > 0.5)\n            {\n                vec3 _1079 = -to_light;\n                int param_25 = _787 + 4;\n                int param_26 = _787 + 5;\n                vec3 _1093 = fa_light_texel(param_25).xyz;\n                vec3 _1097 = fa_light_texel(param_26).xyz;\n                vec3 _1106 = vec3(dot(_1079, _1093), dot(_1079, _1097), dot(_1079, cross(_1093, _1097)));\n                vec3 param_27 = _1106;\n                int _1110 = fa_cube_face(param_27);\n                int param_28 = _1110;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1137 = vec2(dot(_1106, cross(param_29, param_30)), dot(_1106, param_30)) / vec2(max(dot(_1106, param_29), 9.9999997473787516355514526367188e-05));\n                int _1141 = _1110 / 3;\n                vec2 param_31 = _1071.xy + (vec2(float(_1110 - (_1141 * 3)), float(_1141)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1137.x), 0.5 - (0.5 * _1137.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _787 + 7;\n            vec4 _1171 = fa_light_texel(param_33);\n            if (_1171.z > 0.5)\n            {\n                int param_34 = _787 + 2;\n                int param_35 = _787 + 4;\n                int param_36 = _787 + 5;\n                vec2 param_37 = _1171.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_791 && _1023)\n            {\n                int param_42 = _787 + 6;\n                vec4 _1218 = fa_light_texel(param_42);\n                int param_43 = _787 + 7;\n                vec4 _1223 = fa_light_texel(param_43);\n                bool _1226 = _1218.z > 0.5;\n                bool _1233;\n                if (!_1226)\n                {\n                    _1233 = _1223.z > 0.5;\n                }\n                else\n                {\n                    _1233 = _1226;\n                }\n                if (_1233)\n                {\n                    int param_44 = _787 + 2;\n                    vec4 _1240 = fa_light_texel(param_44);\n                    vec3 _1244 = normalize(_1240.xyz);\n                    int param_45 = _787 + 4;\n                    vec4 _1249 = fa_light_texel(param_45);\n                    int param_46 = _787 + 5;\n                    vec4 _1254 = fa_light_texel(param_46);\n                    if (_1226)\n                    {\n                        vec3 _1262 = -to_light;\n                        float _1269 = _1240.w;\n                        float _1285 = 0.5 / max(dot(_1262, _1244) * (sqrt(max(1.0 - (_1269 * _1269), 0.0)) / max(_1269, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1218.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1262, _1249.xyz) * _1285), 0.5 - (dot(_1262, _1254.xyz) * _1285));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1223.z > 0.5)\n                    {\n                        vec2 param_49 = _1223.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1244;\n                        vec3 param_52 = _1249.xyz;\n                        vec3 param_53 = _1254.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _6468 = _800.xyz * atten;\n    if (_791)\n    {\n        _6468 *= fa_light_tint;\n    }\n    int _1353;\n    if (_817)\n    {\n        _1353 = 0;\n    }\n    else\n    {\n        _1353 = ((_803 > 1.5) && (_803 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _6468, atten, 1.0, dist, _1353);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3327 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3330 = _3327.w > 0.5;\n    bool _3340;\n    if (_3330)\n    {\n        _3340 = abs(d - _3327.x) <= tol;\n    }\n    else\n    {\n        _3340 = _3330;\n    }\n    if (_3340)\n    {\n        best = min(best, mod(floor(_3327.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2142 = fa_shadow_depth(param, param_1);\n    float _2146;\n    if (conv.x < 0.5)\n    {\n        _2146 = _2142;\n    }\n    else\n    {\n        _2146 = (conv.y * conv.z) / (conv.z - (_2142 * (conv.z - conv.y)));\n    }\n    return _2146;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2192 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2198 = vec2(cos(_2192), sin(_2192));\n    vec2 dir = _2198;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2207;\n        if (k < 0.0)\n        {\n            _2207 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2207 = k;\n        }\n        float _2226 = clamp((_2207 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2245 = sqrt((float(i) + 0.5) * 0.0625) * _2226;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2245));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2259 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2259 < (zr - (_2245 * plane)))\n            {\n                sum += _2259;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2287 = sum / cnt;\n        float _2297;\n        if (k < 0.0)\n        {\n            _2297 = (-k) / max(_2287, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2297 = k;\n        }\n        radius = clamp(((max(zr - _2287, 0.0) * unit) * _2297) / texel_m, 1.5, 16.0);\n        dir = _2198;\n    }\n    float lit = 0.0;\n    int _2323 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2323; i_1++)\n    {\n        float _2342 = sqrt((float(i_1) + 0.5) / float(_2323)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2342));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2342 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2323);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2547 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2554;\n    if (!_2547)\n    {\n        _2554 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2554 = _2547;\n    }\n    if (_2554)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2567 = fa_light_texel(param);\n    float _2568 = _2567.x;\n    if (_2568 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2577 = int(_2568 + 0.5);\n    int param_1 = _2577;\n    vec4 _2581 = fa_light_texel(param_1);\n    int param_2 = _2577 + 1;\n    vec4 _2586 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2589 = _2581.y;\n    if (_2589 > 0.0)\n    {\n        float _2606 = 1.0 - smoothstep(0.75 * _2589, _2589, length(world - fa_shadows[27].xyz));\n        fade = _2606;\n        if (_2606 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2581.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2630 = (_2577 + 2) + (face * 6);\n    int param_4 = _2630;\n    int param_5 = _2630 + 1;\n    int param_6 = _2630 + 3;\n    vec4 _2644 = fa_light_texel(param_6);\n    int param_7 = _2630 + 4;\n    vec4 _2649 = fa_light_texel(param_7);\n    int param_8 = _2630 + 5;\n    vec4 _2654 = fa_light_texel(param_8);\n    float _2666 = _2654.x * max(dot(_2644, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2671 = clamp(dot(n, l), 0.0, 1.0);\n    float _2694 = clamp(dot(n, _2644.xyz), -1.0, 1.0);\n    float _2713 = min(sqrt(1.0 - (_2694 * _2694)) / max(abs(dot(n, world - lpos)) / max(dot(_2644, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2716 = _2586.y;\n    float _2718;\n    if (_2716 > 0.0)\n    {\n        _2718 = _2716;\n    }\n    else\n    {\n        _2718 = 1.5 * _2666;\n    }\n    vec4 _2738 = vec4(world + (n * (_2718 * sqrt(1.0 - (_2671 * _2671)))), 1.0);\n    float _2742 = dot(_2644, _2738);\n    float _2745 = _2654.y;\n    if (_2742 < _2745)\n    {\n        return 1.0;\n    }\n    vec2 _2760 = vec2(dot(fa_light_texel(param_4), _2738), dot(fa_light_texel(param_5), _2738)) / vec2(_2742);\n    float _2762 = _2760.x;\n    bool _2765 = _2762 < _2649.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > _2649.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2760.y < _2649.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2760.y > _2649.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    if (_2792)\n    {\n        return 1.0;\n    }\n    float _2798 = _2586.x;\n    float _2800;\n    if (_2798 > 0.0)\n    {\n        _2800 = _2798;\n    }\n    else\n    {\n        _2800 = 1.5 * _2666;\n    }\n    vec2 param_9 = _2760;\n    vec4 param_10 = _2649;\n    float param_11 = _2742 - (_2800 * (1.0 + (0.5 * _2713)));\n    float param_12 = _2666;\n    float param_13 = 1.0;\n    float param_14 = _2654.z * 0.25;\n    float param_15 = (_2666 * min(_2713, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2745, _2654.z);\n    int param_17 = int(_2581.z + 0.5);\n    float param_18 = _2581.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3360 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3366;\n    if (_3360)\n    {\n        _3366 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3366 = _3360;\n    }\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    if (_3372)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3384 = fa_light_texel(param);\n        float _3385 = _3384.z;\n        if (_3385 > 0.5)\n        {\n            traced = true;\n            float _3398 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3404 = ((0.00200000009499490261077880859375 * _3398) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3410 = vec4(world, 1.0);\n            float _3415 = dot(fa_mesh_fs_params[28], _3410);\n            if (_3415 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3432 = vec2(dot(fa_mesh_fs_params[26], _3410), dot(fa_mesh_fs_params[27], _3410)) / vec2(_3415);\n                float _3437 = (_3432.x * 0.5) + 0.5;\n                float _3441;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3441 = (_3432.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3441 = 0.5 - (_3432.y * 0.5);\n                }\n                bool _3457 = _3437 >= 0.0;\n                bool _3463;\n                if (_3457)\n                {\n                    _3463 = _3437 < 1.0;\n                }\n                else\n                {\n                    _3463 = _3457;\n                }\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3441 >= 0.0;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3441 < 1.0;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                if (_3475)\n                {\n                    ivec2 _3482 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3493 = clamp(ivec2(vec2(_3437, _3441) * fa_mesh_fs_params[24].zw), ivec2(0), _3482 - ivec2(1));\n                    float _3497;\n                    if (_3385 < 1.5)\n                    {\n                        _3497 = 1.0;\n                    }\n                    else\n                    {\n                        _3497 = (_3385 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3512 = texelFetch(fa_screen_tex_fa_shadow_smp, _3493, 0);\n                    bool _3515 = _3512.w > 0.5;\n                    bool _3525;\n                    if (_3515)\n                    {\n                        _3525 = abs(_3398 - _3512.x) <= _3404;\n                    }\n                    else\n                    {\n                        _3525 = _3515;\n                    }\n                    if (_3525)\n                    {\n                        best = mod(floor(_3512.z / _3497), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3493 + ivec2(-1);\n                        ivec2 param_2 = _3482;\n                        float param_3 = _3398;\n                        float param_4 = _3404;\n                        float param_5 = _3497;\n                        float param_6 = best;\n                        float _3551 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3551;\n                        ivec2 param_7 = _3493 + ivec2(0, -1);\n                        ivec2 param_8 = _3482;\n                        float param_9 = _3398;\n                        float param_10 = _3404;\n                        float param_11 = _3497;\n                        float param_12 = _3551;\n                        float _3566 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3566;\n                        ivec2 param_13 = _3493 + ivec2(1, -1);\n                        ivec2 param_14 = _3482;\n                        float param_15 = _3398;\n                        float param_16 = _3404;\n                        float param_17 = _3497;\n                        float param_18 = _3566;\n                        float _3581 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3581;\n                        ivec2 param_19 = _3493 + ivec2(-1, 0);\n                        ivec2 param_20 = _3482;\n                        float param_21 = _3398;\n                        float param_22 = _3404;\n                        float param_23 = _3497;\n                        float param_24 = _3581;\n                        float _3596 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3596;\n                        ivec2 param_25 = _3493 + ivec2(1, 0);\n                        ivec2 param_26 = _3482;\n                        float param_27 = _3398;\n                        float param_28 = _3404;\n                        float param_29 = _3497;\n                        float param_30 = _3596;\n                        float _3611 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3611;\n                        ivec2 param_31 = _3493 + ivec2(-1, 1);\n                        ivec2 param_32 = _3482;\n                        float param_33 = _3398;\n                        float param_34 = _3404;\n                        float param_35 = _3497;\n                        float param_36 = _3611;\n                        float _3626 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3626;\n                        ivec2 param_37 = _3493 + ivec2(0, 1);\n                        ivec2 param_38 = _3482;\n                        float param_39 = _3398;\n                        float param_40 = _3404;\n                        float param_41 = _3497;\n                        float param_42 = _3626;\n                        float _3641 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3641;\n                        ivec2 param_43 = _3493 + ivec2(1);\n                        ivec2 param_44 = _3482;\n                        float param_45 = _3398;\n                        float param_46 = _3404;\n                        float param_47 = _3497;\n                        float param_48 = _3641;\n                        float _3656 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3656;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3659 = !traced;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    if (_3666)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2085;\n    if (i == 0)\n    {\n        _2085 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2101;\n        if (i == 1)\n        {\n            _2101 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2109;\n            if (i == 2)\n            {\n                _2109 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2109 = fa_shadows[24].w;\n            }\n            _2101 = _2109;\n        }\n        _2085 = _2101;\n    }\n    return _2085;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2388 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2393 = clamp(dot(n, l), 0.0, 1.0);\n    float _2399 = sqrt(1.0 - (_2393 * _2393));\n    float _2407 = min(_2399 / max(_2393, 0.20000000298023223876953125), 4.0);\n    float _2412;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2412 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2412 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2437 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2412 * _2399)), 1.0);\n    float _2444 = _2437.x;\n    bool _2447 = _2444 < fa_shadows[ci * 1 + 16].x;\n    bool _2456;\n    if (!_2447)\n    {\n        _2456 = _2444 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2456 = _2447;\n    }\n    bool _2465;\n    if (!_2456)\n    {\n        _2465 = _2437.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2465 = _2456;\n    }\n    bool _2474;\n    if (!_2465)\n    {\n        _2474 = _2437.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2474 = _2465;\n    }\n    bool _2481;\n    if (!_2474)\n    {\n        _2481 = _2437.z > 1.0;\n    }\n    else\n    {\n        _2481 = _2474;\n    }\n    if (_2481)\n    {\n        return -1.0;\n    }\n    float _2489;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2489 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2489 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2437.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2437.z - ((_2489 * (1.0 + (0.5 * _2407))) / _2388);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2388;\n    float param_5 = _2388 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2407, 3.0)) * 0.5) / _2388;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2867 = int(fa_shadows[25].x + 0.5);\n    if (_2867 < 1)\n    {\n        return 1.0;\n    }\n    float _2882 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _2867 - 1;\n    if (_2882 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2894 = _2867 > 1;\n    bool _2901;\n    if (_2894)\n    {\n        _2901 = _2882 > fa_shadows[24].x;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    if (_2901)\n    {\n        ci = 1;\n    }\n    bool _2905 = _2867 > 2;\n    bool _2912;\n    if (_2905)\n    {\n        _2912 = _2882 > fa_shadows[24].y;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        ci = 2;\n    }\n    bool _2916 = _2867 > 3;\n    bool _2923;\n    if (_2916)\n    {\n        _2923 = _2882 > fa_shadows[24].z;\n    }\n    else\n    {\n        _2923 = _2916;\n    }\n    if (_2923)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2934 = min(_2867, 4);\n    float _2975;\n    for (int c = ci; c < _2934; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _2954 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _2954;\n            break;\n        }\n        if (_2954 < 0.0)\n        {\n            continue;\n        }\n        s = _2954;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2975 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2975 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _2994 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _2975, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_2882 - (fa_shadow_split_at(param_7) - _2994)) / _2994, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3026;\n        if ((ci + 1) < _2867)\n        {\n            _3026 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3026 = 1.0;\n        }\n        s = mix(s, _3026, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3134 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3140;\n    if (_3134)\n    {\n        _3140 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3140 = _3134;\n    }\n    if (_3140)\n    {\n        float _3154 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3162 = vec4(fa_world_pos, 1.0);\n        float _3168 = dot(fa_mesh_fs_params[28], _3162);\n        if (_3168 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3187 = vec2(dot(fa_mesh_fs_params[26], _3162), dot(fa_mesh_fs_params[27], _3162)) / vec2(_3168);\n            float _3192 = (_3187.x * 0.5) + 0.5;\n            float _3196;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3196 = (_3187.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3196 = 0.5 - (_3187.y * 0.5);\n            }\n            bool _3212 = _3192 >= 0.0;\n            bool _3218;\n            if (_3212)\n            {\n                _3218 = _3192 < 1.0;\n            }\n            else\n            {\n                _3218 = _3212;\n            }\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3196 >= 0.0;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3196 < 1.0;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            if (_3230)\n            {\n                vec4 _3255 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3192, _3196) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3258 = _3255.w > 0.5;\n                bool _3274;\n                if (_3258)\n                {\n                    _3274 = abs(_3154 - _3255.x) <= (((0.00200000009499490261077880859375 * _3154) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3274 = _3258;\n                }\n                if (_3274)\n                {\n                    rt_hit = true;\n                    rt_vis = _3255.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3281 = !rt_hit;\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    if (_3288)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3304;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3304 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3304 = rt_vis;\n        }\n        return _3304;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _4034 = fa_mesh_fs_params[24].x < 0.5;\n    bool _4041;\n    if (!_4034)\n    {\n        _4041 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4041 = _4034;\n    }\n    if (_4041)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4054 = fa_light_texel(param);\n    float _4055 = _4054.y;\n    float len = _4055;\n    if (_4055 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4067 = length(world - fa_mesh_fs_params[0].xyz);\n    float _4076 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _4067);\n    if (_4076 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4082 = len;\n    float _4085 = min(_4082, 0.89999997615814208984375 * dist);\n    len = _4085;\n    float _4091 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4067);\n    float _4096 = _4091 + (0.5 * _4085);\n    vec3 _4102 = world + (gn * _4091);\n    float _4104 = fa_shadow_noise();\n    float occ = 0.0;\n    float _4166;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4120 = (float(k) + _4104) * 0.083333335816860198974609375;\n        vec3 _4128 = _4102 + (l * (_4120 * len));\n        vec4 _4134 = vec4(_4128, 1.0);\n        float _4139 = dot(fa_mesh_fs_params[28], _4134);\n        if (_4139 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _4157 = vec2(dot(fa_mesh_fs_params[26], _4134), dot(fa_mesh_fs_params[27], _4134)) / vec2(_4139);\n        float _4161 = _4157.x * 0.5;\n        float _4162 = _4161 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _4166 = (_4157.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4166 = 0.5 - (_4157.y * 0.5);\n        }\n        bool _4182 = _4162 < 0.0;\n        bool _4189;\n        if (!_4182)\n        {\n            _4189 = _4162 >= 1.0;\n        }\n        else\n        {\n            _4189 = _4182;\n        }\n        bool _4196;\n        if (!_4189)\n        {\n            _4196 = _4166 < 0.0;\n        }\n        else\n        {\n            _4196 = _4189;\n        }\n        bool _4203;\n        if (!_4196)\n        {\n            _4203 = _4166 >= 1.0;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        if (_4203)\n        {\n            break;\n        }\n        vec4 _4227 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4162, _4166) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_4227.w < 0.5)\n        {\n            continue;\n        }\n        float _4245 = (dot(fa_mesh_fs_params[29].xyz, _4128) + fa_mesh_fs_params[29].w) - _4227.x;\n        if ((_4245 > _4091) && (_4245 < _4096))\n        {\n            occ = max(occ, (1.0 - (_4120 * _4120)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_4162, 0.5 - _4161), min(_4166, 1.0 - _4166))));\n        }\n    }\n    return 1.0 - (occ * _4076);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _4377 = fa_baked_keep(param);\n    if (_4377 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _4403 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _6494 = _4403.color;\n    float _6495 = _4403.attenuation;\n    float _6496 = _4403.shadow;\n    bool _4406 = _4403.type == 0;\n    if (_4406 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _4403.direction;\n        float _4417 = fa_shadow_factor(param_5, param_6);\n        _6496 = _4417;\n        _6494 *= _4417;\n    }\n    else\n    {\n        bool _4428 = _4403.type != 0;\n        bool _4434;\n        if (_4428)\n        {\n            _4434 = _6495 > 0.0;\n        }\n        else\n        {\n            _4434 = _4428;\n        }\n        if (_4434)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4403.direction;\n            float _4453 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6496 = _4453;\n            _6494 *= _4453;\n        }\n    }\n    bool _4463 = fa_mesh_fs_params[24].x > 0.5;\n    bool _4469;\n    if (_4463)\n    {\n        _4469 = _6495 > 0.0;\n    }\n    else\n    {\n        _4469 = _4463;\n    }\n    if (_4469)\n    {\n        float _4476;\n        if (_4406)\n        {\n            _4476 = 1000000000.0;\n        }\n        else\n        {\n            _4476 = _4403._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _4403.direction;\n        float param_18 = _4476;\n        float _4494 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6496 *= _4494;\n        _6494 *= _4494;\n    }\n    float _4507 = _6495;\n    float _4508 = _4507 * _4377;\n    _6495 = _4508;\n    vec3 _4512 = _6494;\n    vec3 _4513 = _4512 * _4377;\n    _6494 = _4513;\n    return LightSample(_4403.direction, _4513, _4508, _6496, _4403._distance, _4403.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4527;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _4527 = 1.0;\n    }\n    else\n    {\n        _4527 = fa_material[0].x;\n    }\n    return (s.albedo * l.color) * _4527;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3054 = int(fa_shadows[25].x + 0.5);\n    float _3064 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3069 = _3054 > 0;\n    bool _3078;\n    if (_3069)\n    {\n        int param = _3054 - 1;\n        _3078 = _3064 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3078 = _3069;\n    }\n    if (_3078)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3084 = _3054 > 1;\n        bool _3091;\n        if (_3084)\n        {\n            _3091 = _3064 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3091 = _3084;\n        }\n        if (_3091)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3097 = _3054 > 2;\n        bool _3104;\n        if (_3097)\n        {\n            _3104 = _3064 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3104 = _3097;\n        }\n        if (_3104)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3110 = _3054 > 3;\n        bool _3117;\n        if (_3110)\n        {\n            _3117 = _3064 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3117 = _3110;\n        }\n        if (_3117)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _4614 = ivec2(frag) & ivec2(3);\n    int _4617 = _4614.x;\n    int _4620 = _4614.y;\n    int _4621 = _4620 & 1;\n    int _4634 = _4620 >> 1;\n    return (float((4 * ((2 * ((_4617 & 1) ^ _4621)) + _4621)) + ((2 * ((_4617 >> 1) ^ _4634)) + _4634)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _4657 = fa_mesh_fs_params[54].z > 0.5;\n    if (_4657)\n    {\n        vec3 param = c;\n        vec3 _4662 = fa_linear_to_srgb(param);\n        c = _4662;\n    }\n    float _4667 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _4672;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _4672 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4672 = 0.5;\n    }\n    c = floor((c * _4667) + vec3(_4672)) / vec3(_4667);\n    if (_4657)\n    {\n        vec3 param_2 = c;\n        vec3 _4698 = fa_srgb_to_linear(param_2);\n        c = _4698;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _6285 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6285 = -_6285;\n    }\n    vec2 param = fa_uv;\n    vec2 _5824 = fa_retro_uv(param);\n    vec3 _5834 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n    Surface _5842 = fa_standard_surface(param_2);\n    vec3 _6316 = _5842.albedo;\n    float _6317 = _5842.alpha;\n    vec3 _6318 = _5842.normal;\n    float _6319 = _5842.metallic;\n    float _6320 = _5842.roughness;\n    float _6321 = _5842.occlusion;\n    vec3 _6322 = _5842.emission;\n    float _6323 = _5842.clearcoat;\n    float _6324 = _5842.clearcoat_roughness;\n    vec3 _6325 = _5842.sheen_color;\n    float _6326 = _5842.sheen_roughness;\n    float _6327 = _5842.anisotropy;\n    float _6328 = _5842.anisotropy_rotation;\n    float _6329 = _5842.specular;\n    float _6330 = _5842.ior;\n    vec3 _6331 = _5842.specular_color;\n    float _6332 = _5842.transmission;\n    float _6333 = _5842.thickness;\n    vec3 _6334 = _5842.attenuation_color;\n    float _6335 = _5842.attenuation_distance;\n    float _6336 = _5842.hair;\n    float _6337 = _5842.hair_shift;\n    float _6338 = _5842.hair_secondary_shift;\n    vec3 _6339 = _5842.hair_secondary_color;\n    float _6340 = _5842.hair_wrap;\n    vec2 _6341 = _5842.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n    Surface param_4 = _5842;\n    surface(param_3, param_4);\n    _6316 = param_4.albedo;\n    _6317 = param_4.alpha;\n    _6318 = param_4.normal;\n    _6319 = param_4.metallic;\n    _6320 = param_4.roughness;\n    _6321 = param_4.occlusion;\n    _6322 = param_4.emission;\n    _6323 = param_4.clearcoat;\n    _6324 = param_4.clearcoat_roughness;\n    _6325 = param_4.sheen_color;\n    _6326 = param_4.sheen_roughness;\n    _6327 = param_4.anisotropy;\n    _6328 = param_4.anisotropy_rotation;\n    _6329 = param_4.specular;\n    _6330 = param_4.ior;\n    _6331 = param_4.specular_color;\n    _6332 = param_4.transmission;\n    _6333 = param_4.thickness;\n    _6334 = param_4.attenuation_color;\n    _6335 = param_4.attenuation_distance;\n    _6336 = param_4.hair;\n    _6337 = param_4.hair_shift;\n    _6338 = param_4.hair_secondary_shift;\n    _6339 = param_4.hair_secondary_color;\n    _6340 = param_4.hair_wrap;\n    _6341 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _6285;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6316 = param_7;\n    _6318 = param_8;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _6316;\n    }\n    else\n    {\n        vec3 _5881 = _6318;\n        vec3 _5882 = normalize(_5881);\n        _6318 = _5882;\n        vec3 param_9 = _5882;\n        vec3 lit = (fa_indirect_diffuse(param_9) * _6316) * _6321;\n        int _5901 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5901; ln++)\n        {\n            int param_10 = ln;\n            int _5914 = fa_cl_light(param_10);\n            int param_11 = _5914;\n            if (fa_baked_keep(param_11) <= 0.0)\n            {\n                continue;\n            }\n            int param_12 = _5914;\n            vec3 param_13 = fa_world_pos;\n            vec3 param_14 = _6285;\n            LightSample _5930 = fa_light_shadowed(param_12, param_13, param_14);\n            SurfaceInput param_15 = SurfaceInput(fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing);\n            Surface param_16 = Surface(_6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334, _6335, _6336, _6337, _6338, _6339, _6340, _6341);\n            LightSample param_17 = _5930;\n            lit += light(param_15, param_16, param_17);\n        }\n        result = lit;\n    }\n    vec3 _5945 = result;\n    vec3 _5946 = _5945 + _6322;\n    result = _5946;\n    vec3 param_18 = _5946;\n    vec3 param_19 = fa_world_pos;\n    result = fa_shadow_debug(param_18, param_19);\n    bool _5955 = fa_mesh_fs_params[7].w > 0.0;\n    bool _5962;\n    if (!_5955)\n    {\n        _5962 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _5962 = _5955;\n    }\n    if (_5962)\n    {\n        vec3 _5971 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _5977 = dot(_5971, fa_mesh_fs_params[9].xyz);\n        bool _5981 = fa_mesh_fs_params[9].w > 0.5;\n        float _5982;\n        if (_5981)\n        {\n            _5982 = _5977;\n        }\n        else\n        {\n            _5982 = length(_5971);\n        }\n        float _5994 = _5982 - fa_mesh_fs_params[8].x;\n        if (_5994 > 0.0)\n        {\n            float _6003 = fa_mesh_fs_params[7].w * _5994;\n            float tau = _6003 * _6003;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _6019;\n                if (_5981)\n                {\n                    _6019 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _5977);\n                }\n                else\n                {\n                    _6019 = fa_mesh_fs_params[0].y;\n                }\n                float _6040 = mix(_6019, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _5982, 0.0, 1.0));\n                float _6044 = fa_world_pos.y - _6040;\n                float _6049 = _6040 - fa_mesh_fs_params[8].z;\n                float _6054 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _6057 = _6049 <= 0.0;\n                bool _6058 = !_6057;\n                bool _6064;\n                if (_6058)\n                {\n                    _6064 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6064 = _6057;\n                }\n                float _6065;\n                if (_6064)\n                {\n                    _6065 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _6065 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _6049, 80.0));\n                }\n                bool _6092;\n                if (_6058)\n                {\n                    _6092 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6092 = _6057;\n                }\n                float _6093;\n                if (_6092)\n                {\n                    _6093 = fa_mesh_fs_params[8].y * _6049;\n                }\n                else\n                {\n                    _6093 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6049, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _6118 = _6054 <= 0.0;\n                bool _6125;\n                if (!_6118)\n                {\n                    _6125 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6125 = _6118;\n                }\n                float _6126;\n                if (_6125)\n                {\n                    _6126 = fa_mesh_fs_params[8].y * _6054;\n                }\n                else\n                {\n                    _6126 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _6054, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _6153;\n                if (abs(_6044) < 0.001000000047497451305389404296875)\n                {\n                    _6153 = _6065;\n                }\n                else\n                {\n                    _6153 = (_6126 - _6093) / _6044;\n                }\n                tau += (_5994 * max(_6153, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_5982 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_20 = result;\n        vec3 _6223 = fa_retro_depth(param_20);\n        result = _6223;\n    }\n    fa_frag_color = vec4(result, _6317);\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_78",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_271",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_skin"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_443",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
                "offset": 0,
                "glsl_name": "fa_mesh_fs_params"
              }
            ]
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2095",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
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
            "inst_name": "_4533",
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
      }
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _74 = fa_mesh_vs_params[11].x > 0.0;\n    bool _82;\n    if (_74)\n    {\n        _82 = p.w > 0.0;\n    }\n    else\n    {\n        _82 = _74;\n    }\n    if (_82)\n    {\n        vec2 _96 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _97 = p;\n        float _100 = p.w;\n        float _111 = p.w;\n        vec2 _112 = (floor(((_97.xy / vec2(_100)) * _96) + vec2(0.5)) / _96) * _111;\n        p.x = _112.x;\n        p.y = _112.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _124;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _124 = uv * p.w;\n    }\n    else\n    {\n        _124 = uv;\n    }\n    return _124;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _299;\n    if (has_prev)\n    {\n        _299 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _299 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _314 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _534 = _314.world_pos;\n    mat4 _318 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _325 = vec4(_534, 1.0);\n    fa_world_pos = _534;\n    fa_world_normal = _314.world_normal;\n    fa_world_tangent = _314.world_tangent;\n    fa_vertex_color = _314.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _325;\n    vec4 _346 = fa_retro_snap(param_6);\n    vec2 param_7 = _314.uv;\n    vec4 param_8 = _346;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_318 * _325).z;\n    fa_pre_r0 = vec3(_318[0].x, _318[1].x, _318[2].x);\n    fa_pre_r1 = vec3(_318[0].y, _318[1].y, _318[2].y);\n    fa_pre_r2 = vec3(_318[0].z, _318[1].z, _318[2].z);\n    gl_Position = _346;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_299)\n    {\n        vec4 _406 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _325).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_534 + (fa_prev_model() * _406).xyz) - (model * _406).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    vec4 _269 = (_988 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _931 = i.world_normal;\n    vec2 _954 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = fa_mesh_fs_params[20].x;\n    float _937 = fa_mesh_fs_params[20].y;\n    float _940 = fa_mesh_fs_params[20].z;\n    float _939 = fa_mesh_fs_params[21].w;\n    float _942 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _931, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _936, _937, fa_mesh_fs_params[21].xyz, _939, _940, fa_mesh_fs_params[20].w, _942, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _954);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_66",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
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
            "inst_name": "_295",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
          }
        ],
        "samplers": [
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
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 4,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _310 = int(fa_skin[0].y);\n    if (_310 < 0)\n    {\n        return;\n    }\n    int param = _310;\n    vec4 _319 = fa_pal_texel(param);\n    int _325 = min(int(_319.x), 64);\n    int _329 = int(_319.y);\n    int _334 = max(int(_319.z), 1);\n    int _338 = int(_319.w);\n    int _341 = _338 & 1;\n    int _342 = 1 + _341;\n    int _346 = _342 + ((_338 >> 1) & 1);\n    if (gl_VertexID >= _329)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _386;\n    for (int i = 0; i < _325; i++)\n    {\n        int param_1 = (_310 + 1) + (i >> 1);\n        vec4 _381 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _386 = _381.xy;\n        }\n        else\n        {\n            _386 = _381.zw;\n        }\n        int _404 = ((int(_386.x) * _329) + gl_VertexID) * _346;\n        int param_2 = _404;\n        int param_3 = _334;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _386.y);\n        if (shading)\n        {\n            if (_341 != 0)\n            {\n                int param_4 = _404 + 1;\n                int param_5 = _334;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _386.y);\n            }\n            if ((_338 & 2) != 0)\n            {\n                int param_6 = _404 + _342;\n                int param_7 = _334;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _386.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _463 = tangent;\n    vec3 _465 = _463.xyz + dt;\n    tangent.x = _465.x;\n    tangent.y = _465.y;\n    tangent.z = _465.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _202 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _202) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_202 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _103 = fa_mesh_vs_params[11].x > 0.0;\n    bool _111;\n    if (_103)\n    {\n        _111 = p.w > 0.0;\n    }\n    else\n    {\n        _111 = _103;\n    }\n    if (_111)\n    {\n        vec2 _125 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        vec2 _141 = (floor(((_126.xy / vec2(_129)) * _125) + vec2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _153;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _492 = fa_pal_texel(param);\n    int _497 = min(int(_492.x), 64);\n    int _501 = int(_492.y);\n    int _506 = max(int(_492.z), 1);\n    int _510 = int(_492.w);\n    int _518 = (1 + (_510 & 1)) + ((_510 >> 1) & 1);\n    if (gl_VertexID >= _501)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _549;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _544 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _549 = _544.xy;\n        }\n        else\n        {\n            _549 = _544.zw;\n        }\n        int param_2 = ((int(_549.x) * _501) + gl_VertexID) * _518;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _549.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _585 = int(fa_skin[0].z);\n    if (_585 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _585;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _695;\n    if (has_prev)\n    {\n        _695 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _695 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _710 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _946 = _710.world_pos;\n    mat4 _714 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _721 = vec4(_946, 1.0);\n    fa_world_pos = _946;\n    fa_world_normal = _710.world_normal;\n    fa_world_tangent = _710.world_tangent;\n    fa_vertex_color = _710.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _721;\n    vec4 _742 = fa_retro_snap(param_6);\n    vec2 param_7 = _710.uv;\n    vec4 param_8 = _742;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_714 * _721).z;\n    fa_pre_r0 = vec3(_714[0].x, _714[1].x, _714[2].x);\n    fa_pre_r1 = vec3(_714[0].y, _714[1].y, _714[2].y);\n    fa_pre_r2 = vec3(_714[0].z, _714[1].z, _714[2].z);\n    gl_Position = _742;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_695)\n    {\n        vec4 _801 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _721).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_946 + (fa_prev_model() * _801).xyz) - (model * _801).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    vec4 _269 = (_988 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _931 = i.world_normal;\n    vec2 _954 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = fa_mesh_fs_params[20].x;\n    float _937 = fa_mesh_fs_params[20].y;\n    float _940 = fa_mesh_fs_params[20].z;\n    float _939 = fa_mesh_fs_params[21].w;\n    float _942 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _931, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _936, _937, fa_mesh_fs_params[21].xyz, _939, _940, fa_mesh_fs_params[20].w, _942, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _954);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_96",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_307",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_691",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _285 = int(fa_skin[0].x);\n    if (_285 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _319 = _285 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _319;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _319 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _319 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _192 = cross(model[1].xyz, model[2].xyz);\n    float _196 = (dot(model[0].xyz, _192) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_192 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _196, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _196), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_93)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _93;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _434 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _434;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _434 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _434 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _576;\n    if (has_prev)\n    {\n        _576 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _576 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _591 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _832 = _591.world_pos;\n    mat4 _595 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _602 = vec4(_832, 1.0);\n    fa_world_pos = _832;\n    fa_world_normal = _591.world_normal;\n    fa_world_tangent = _591.world_tangent;\n    fa_vertex_color = _591.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _602;\n    vec4 _623 = fa_retro_snap(param_6);\n    vec2 param_7 = _591.uv;\n    vec4 param_8 = _623;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_595 * _602).z;\n    fa_pre_r0 = vec3(_595[0].x, _595[1].x, _595[2].x);\n    fa_pre_r1 = vec3(_595[0].y, _595[1].y, _595[2].y);\n    fa_pre_r2 = vec3(_595[0].z, _595[1].z, _595[2].z);\n    gl_Position = _623;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_576)\n    {\n        vec4 _683 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _602).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_832 + (fa_prev_model() * _683).xyz) - (model * _683).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    vec4 _269 = (_988 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _931 = i.world_normal;\n    vec2 _954 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = fa_mesh_fs_params[20].x;\n    float _937 = fa_mesh_fs_params[20].y;\n    float _940 = fa_mesh_fs_params[20].z;\n    float _939 = fa_mesh_fs_params[21].w;\n    float _942 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _931, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _936, _937, fa_mesh_fs_params[21].xyz, _939, _940, fa_mesh_fs_params[20].w, _942, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _954);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_86",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_282",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_572",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _557 = int(fa_skin[0].y);\n    if (_557 < 0)\n    {\n        return;\n    }\n    int param = _557;\n    vec4 _566 = fa_pal_texel(param);\n    int _572 = min(int(_566.x), 64);\n    int _576 = int(_566.y);\n    int _581 = max(int(_566.z), 1);\n    int _585 = int(_566.w);\n    int _588 = _585 & 1;\n    int _589 = 1 + _588;\n    int _593 = _589 + ((_585 >> 1) & 1);\n    if (gl_VertexID >= _576)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _633;\n    for (int i = 0; i < _572; i++)\n    {\n        int param_1 = (_557 + 1) + (i >> 1);\n        vec4 _628 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _633 = _628.xy;\n        }\n        else\n        {\n            _633 = _628.zw;\n        }\n        int _651 = ((int(_633.x) * _576) + gl_VertexID) * _593;\n        int param_2 = _651;\n        int param_3 = _581;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _633.y);\n        if (shading)\n        {\n            if (_588 != 0)\n            {\n                int param_4 = _651 + 1;\n                int param_5 = _581;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _633.y);\n            }\n            if ((_585 & 2) != 0)\n            {\n                int param_6 = _651 + _589;\n                int param_7 = _581;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _633.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _710 = tangent;\n    vec3 _712 = _710.xyz + dt;\n    tangent.x = _712.x;\n    tangent.y = _712.y;\n    tangent.z = _712.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _309 = int(fa_skin[0].x);\n    if (_309 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _343 = _309 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _343;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _343 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _343 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _220 = (dot(model[0].xyz, _216) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _220, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _220), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _125;\n    if (_117)\n    {\n        _125 = p.w > 0.0;\n    }\n    else\n    {\n        _125 = _117;\n    }\n    if (_125)\n    {\n        vec2 _139 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        vec2 _155 = (floor(((_140.xy / vec2(_143)) * _139) + vec2(0.5)) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _167;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, int base)\n{\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _458 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _458;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _458 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _458 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _739 = fa_pal_texel(param);\n    int _744 = min(int(_739.x), 64);\n    int _748 = int(_739.y);\n    int _753 = max(int(_739.z), 1);\n    int _757 = int(_739.w);\n    int _765 = (1 + (_757 & 1)) + ((_757 >> 1) & 1);\n    if (gl_VertexID >= _748)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _796;\n    for (int i = 0; i < _744; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _791 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _796 = _791.xy;\n        }\n        else\n        {\n            _796 = _791.zw;\n        }\n        int param_2 = ((int(_796.x) * _748) + gl_VertexID) * _765;\n        int param_3 = _753;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _796.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _832 = int(fa_skin[0].z);\n    if (_832 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _832;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_vel_params[8].w + 0.5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * fa_prev_skin_matrix(param_3, param_4, param_5)) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _937;\n    if (has_prev)\n    {\n        _937 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _937 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _952 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1210 = _952.world_pos;\n    mat4 _956 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _963 = vec4(_1210, 1.0);\n    fa_world_pos = _1210;\n    fa_world_normal = _952.world_normal;\n    fa_world_tangent = _952.world_tangent;\n    fa_vertex_color = _952.color;\n    vec4 param_6 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _963;\n    vec4 _984 = fa_retro_snap(param_6);\n    vec2 param_7 = _952.uv;\n    vec4 param_8 = _984;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_956 * _963).z;\n    fa_pre_r0 = vec3(_956[0].x, _956[1].x, _956[2].x);\n    fa_pre_r1 = vec3(_956[0].y, _956[1].y, _956[2].y);\n    fa_pre_r2 = vec3(_956[0].z, _956[1].z, _956[2].z);\n    gl_Position = _984;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_937)\n    {\n        vec4 _1043 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _963).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1210 + (fa_prev_model() * _1043).xyz) - (model * _1043).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    bool param_11 = fa_vel_params[8].z > 0.5;\n    fa_prepass_vertex(param_5, param_6, param_7, param_8, param_9, param_10, param_11);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _200;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _253 = fa_tex_fix(param_2, param_3);\n    vec4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    vec4 _269 = (_988 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _931 = i.world_normal;\n    vec2 _954 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _308 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_308 * 2.0) - vec3(1.0);\n        bool _316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            vec3 _332 = m;\n            vec2 _334 = _332.xy * fa_mesh_fs_params[6].x;\n            vec3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _365 = fa_tex_fix(param_12, param_13);\n    vec4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    vec4 _397 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = fa_mesh_fs_params[20].x;\n    float _937 = fa_mesh_fs_params[20].y;\n    float _940 = fa_mesh_fs_params[20].z;\n    float _939 = fa_mesh_fs_params[21].w;\n    float _942 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    return Surface(_269.xyz, _269.w, _931, clamp(fa_mesh_fs_params[5].x * _365.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _441), _936, _937, fa_mesh_fs_params[21].xyz, _939, _940, fa_mesh_fs_params[20].w, _942, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _954);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    vec2 param = fa_uv;\n    vec2 _601 = fa_retro_uv(param);\n    vec3 _611 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _626 = normalize(param_3.normal);\n    vec3 _641 = normalize(vec3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    vec2 e = _641.xy / vec2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 12,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_306",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_933",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 58,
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
      }
    }
  }
}
