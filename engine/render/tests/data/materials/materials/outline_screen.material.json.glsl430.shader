{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "17255c20d05f4c6c86153eb367504a5db811b03f6b1f83d61602e4592ec0f44a",
  "slang": "glsl430",
  "params": [
    "outlineColor",
    "outlineWidth"
  ],
  "textures": [
    "outlineMask"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nlayout(binding = 0) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _146 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_146 >> 16) & 255), float((_146 >> 8) & 255), float(_146 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _195 = cross(model[1].xyz, model[2].xyz);\n    float _199 = (dot(model[0].xyz, _195) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_195 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _199, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _199), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _293 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _297 = length(v.world_normal);\n    if ((_293 <= 0.0) || (_297 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _323 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_297), 0.0);\n    vec2 _335 = (_323.xy * clip.w) - (clip.xy * _323.w);\n    float _340 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _335.x = _335.x * _340;\n    float _348 = length(_335);\n    if (_348 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _362 = ((_335 / vec2(_348)) * _293) * 2.0;\n        _362.x = _362.x / _340;\n        float _370 = clip.w;\n        vec4 _372 = clip;\n        vec2 _374 = _372.xy + (_362 * _370);\n        clip.x = _374.x;\n        clip.y = _374.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _73 = fa_mesh_vs_params[11].x > 0.0;\n    bool _80;\n    if (_73)\n    {\n        _80 = p.w > 0.0;\n    }\n    else\n    {\n        _80 = _73;\n    }\n    if (_80)\n    {\n        vec2 _94 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _95 = p;\n        float _98 = p.w;\n        float _109 = p.w;\n        vec2 _110 = (floor(((_95.xy / vec2(_98)) * _94) + vec2(0.5)) / _94) * _109;\n        p.x = _110.x;\n        p.y = _110.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _122;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _122 = uv * p.w;\n    }\n    else\n    {\n        _122 = uv;\n    }\n    return _122;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _395 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _559 = _395.world_pos;\n    fa_world_pos = _559;\n    fa_world_normal = _395.world_normal;\n    fa_world_tangent = _395.world_tangent;\n    fa_vertex_color = _395.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_559, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _395;\n        vec4 param_7 = clip;\n        vec3 param_8 = _559;\n        vec4 _437 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _437;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _448 = fa_retro_snap(param_9);\n    clip = _448;\n    vec2 param_10 = _395.uv;\n    vec4 param_11 = _448;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5691[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8875;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8875 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8875 = uv;\n    }\n    return _8875;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1696 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1703;\n    if (!_1696)\n    {\n        _1703 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1703 = _1696;\n    }\n    bool _1711;\n    if (!_1703)\n    {\n        _1711 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1711 = _1703;\n    }\n    bool _1718;\n    if (!_1711)\n    {\n        _1718 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1718 = _1711;\n    }\n    bool _1725;\n    if (!_1718)\n    {\n        _1725 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1725 = _1718;\n    }\n    if (_1725)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1735 = vec4(world_pos, 1.0);\n    float _1741 = dot(fa_mesh_fs_params[16], _1735);\n    if (!(_1741 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1763 = vec2(dot(fa_mesh_fs_params[14], _1735), dot(fa_mesh_fs_params[15], _1735)) / vec2(_1741);\n    int _1767 = int(fa_mesh_fs_params[18].x);\n    int _1771 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1771) + clamp(int(floor(((_1763.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1771 - 1)) * _1767)) + clamp(int(floor(((_1763.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1767 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1847 = fa_cluster_texel(param);\n    return ivec2(int(_1847.x), int(_1847.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7635 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7638 = fwidth(_7635);\n    bool _7641 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7648;\n    if (!_7641)\n    {\n        _7648 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7648 = _7641;\n    }\n    if (_7648)\n    {\n        fa_rt_slope = min(1.5 * _7638, 0.100000001490116119384765625 * _7635);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7663 = fa_cluster_lookup(param);\n    fa_cl_slot = _7663.x;\n    fa_cl_local = _7663.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8859 = fa_linear_to_srgb(param);\n        c = _8859;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8867 = fa_srgb_to_linear(param_1);\n            c = _8867;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _618;\n    if (i.front_facing)\n    {\n        _618 = i.world_normal;\n    }\n    else\n    {\n        _618 = -i.world_normal;\n    }\n    vec3 _642 = normalize(i.world_tangent.xyz - (_618 * dot(_618, i.world_tangent.xyz)));\n    vec3 _669 = normalize(((_642 * m.x) + ((cross(_618, _642) * i.world_tangent.w) * m.y)) + (_618 * m.z));\n    vec3 _672;\n    if (i.front_facing)\n    {\n        _672 = _669;\n    }\n    else\n    {\n        _672 = -_669;\n    }\n    return _672;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9021 = fa_tex_fix(param_2, param_3);\n    vec4 _12491 = base_t;\n    _12491.x = _9021.x;\n    _12491.y = _9021.y;\n    _12491.z = _9021.z;\n    base_t = _12491;\n    vec4 _9035 = (_12491 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12198 = i.world_normal;\n    vec2 _12221 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9070 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9070 * 2.0) - vec3(1.0);\n        bool _9077 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9084;\n        if (_9077)\n        {\n            _9084 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9084 = _9077;\n        }\n        if (_9084)\n        {\n            _12221 = m.xy;\n        }\n        else\n        {\n            vec3 _9093 = m;\n            vec2 _9095 = _9093.xy * fa_mesh_fs_params[6].x;\n            vec3 _12499 = _9093;\n            _12499.x = _9095.x;\n            _12499.y = _9095.y;\n            m = _12499;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12499;\n            _12198 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9125 = fa_tex_fix(param_12, param_13);\n    vec4 _12502 = mrt;\n    _12502.x = _9125.x;\n    _12502.y = _9125.y;\n    _12502.z = _9125.z;\n    mrt = _12502;\n    vec4 _9155 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _9155.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _9166 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _9198 = fa_tex_fix(param_20, param_21);\n    float _12203 = fa_mesh_fs_params[20].x;\n    float _12204 = fa_mesh_fs_params[20].y;\n    float _12207 = fa_mesh_fs_params[20].z;\n    float _12206 = fa_mesh_fs_params[21].w;\n    float _12209 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12203 *= _9166.y;\n            _12204 *= _9166.z;\n            _12206 *= _9155.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12207 *= mrt.x;\n            _12209 *= mrt.w;\n        }\n    }\n    return Surface(_9035.xyz, _9035.w, _12198, clamp(fa_mesh_fs_params[5].x * _9125.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9125.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9166.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9198), _12203, _12204, fa_mesh_fs_params[21].xyz, _12206, _12207, fa_mesh_fs_params[20].w, _12209, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _12221);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1927 = rect.zw - rect.xy;\n    vec2 _1931 = _1927 * atlas;\n    vec2 _1935 = ddx * _1931;\n    vec2 _1939 = ddy * _1931;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1927), clamp(0.5 * log2(max(max(dot(_1935, _1935), dot(_1939, _1939)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1972 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1979;\n    if (!_1972)\n    {\n        _1979 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1979 = _1972;\n    }\n    if (_1979)\n    {\n        return;\n    }\n    vec3 _1985 = dFdx(world_pos);\n    vec3 _1988 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1992 = fa_cluster_texel(param);\n    int _1996 = int(_1992.w);\n    if (_1996 < 1)\n    {\n        return;\n    }\n    int _2006 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2006;\n    vec4 _2010 = fa_light_texel(param_1);\n    vec2 _2013 = _2010.yz;\n    int _2017 = int(_2010.w);\n    int param_2 = _2006 + 1;\n    vec4 _2022 = fa_light_texel(param_2);\n    float _2023 = _2022.x;\n    int _2029 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2033 = int(_1992.z);\n    vec3 _2298;\n    for (int k = 0; k < _1996; k++)\n    {\n        int _2046 = _2033 + k;\n        int param_3 = _2017 + (_2046 >> 2);\n        int _2063 = (_2006 + 2) + (int(fa_light_texel(param_3)[_2046 & 3]) * 7);\n        int param_4 = _2063 + 6;\n        vec4 _2068 = fa_light_texel(param_4);\n        if (((int(_2068.w + 0.5) >> _2029) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2063;\n        vec4 _2083 = fa_light_texel(param_5);\n        int param_6 = _2063 + 1;\n        vec4 _2088 = fa_light_texel(param_6);\n        int param_7 = _2063 + 2;\n        vec4 _2093 = fa_light_texel(param_7);\n        vec3 _2096 = _2083.xyz;\n        float _2101 = dot(_2096, world_pos) + _2083.w;\n        vec3 _2103 = _2088.xyz;\n        float _2108 = dot(_2103, world_pos) + _2088.w;\n        vec3 _2110 = _2093.xyz;\n        float _2115 = dot(_2110, world_pos) + _2093.w;\n        bool _2120 = abs(_2101) > 0.5;\n        bool _2128;\n        if (!_2120)\n        {\n            _2128 = abs(_2108) > 0.5;\n        }\n        else\n        {\n            _2128 = _2120;\n        }\n        bool _2136;\n        if (!_2128)\n        {\n            _2136 = abs(_2115) > 0.5;\n        }\n        else\n        {\n            _2136 = _2128;\n        }\n        if (_2136)\n        {\n            continue;\n        }\n        float _2151 = clamp(dot(geo_normal, normalize(_2110)) * _2068.z, 0.0, 1.0);\n        if (_2151 <= 0.0)\n        {\n            continue;\n        }\n        float _2171 = (clamp((0.5 - abs(_2115)) * 10.0, 0.0, 1.0) * _2151) * _2068.x;\n        vec2 _2179 = vec2(_2101 + 0.5, 0.5 - _2108);\n        vec2 _2189 = vec2(dot(_2096, _1985), dot(_2103, _1985));\n        vec2 _2199 = vec2(dot(_2096, _1988), dot(_2103, _1988));\n        int param_8 = _2063 + 5;\n        vec4 _2204 = fa_light_texel(param_8);\n        int param_9 = _2063 + 3;\n        vec4 _2209 = fa_light_texel(param_9);\n        int param_10 = _2063 + 4;\n        vec4 _2214 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2204.xyz;\n        bool _2224 = _2209.z > _2209.x;\n        if (_2224)\n        {\n            vec4 param_11 = _2209;\n            vec2 param_12 = _2179;\n            vec2 param_13 = _2013;\n            vec2 param_14 = _2189;\n            vec2 param_15 = _2199;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2023 > 0.5) && (_2023 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2250 = fa_dc_to_linear(param_16);\n                vec4 _12299 = tx;\n                _12299.x = _2250.x;\n                _12299.y = _2250.y;\n                _12299.z = _2250.z;\n                tx = _12299;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2171 * tex_a) * _2204.w, 0.0, 1.0)));\n        if (_2214.z > _2214.x)\n        {\n            vec4 param_17 = _2214;\n            vec2 param_18 = _2179;\n            vec2 param_19 = _2013;\n            vec2 param_20 = _2189;\n            vec2 param_21 = _2199;\n            vec4 _2294 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2023 > 1.5)\n            {\n                vec3 param_22 = _2294.xyz;\n                vec3 _2304 = fa_dc_to_srgb(param_22);\n                _2298 = _2304;\n            }\n            else\n            {\n                _2298 = _2294.xyz;\n            }\n            vec3 _2313 = (_2298 * 2.0) - vec3(1.0);\n            vec2 _2318 = _2313.xy * _2068.y;\n            vec3 _2340 = (normalize(_2096) * _2318.x) + (normalize(_2103) * _2318.y);\n            vec3 _2343 = normalize(normal);\n            normal = normalize(mix(_2343, normalize((_2343 * max(_2313.z, 0.0500000007450580596923828125)) + (_2340 - (_2343 * dot(_2343, _2340)))), vec3(clamp(_2171 * (_2224 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9527 = ix < org.x;\n    bool _9536;\n    if (!_9527)\n    {\n        _9536 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9536 = _9527;\n    }\n    bool _9544;\n    if (!_9536)\n    {\n        _9544 = iz < org.y;\n    }\n    else\n    {\n        _9544 = _9536;\n    }\n    bool _9553;\n    if (!_9544)\n    {\n        _9553 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9553 = _9544;\n    }\n    if (_9553)\n    {\n        return 0.0;\n    }\n    int _9563 = ((ix & 31) * 32) + (iz & 31);\n    int _9568 = base + (_9563 >> 2);\n    vec4 _9579 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9568 & 1023, _9568 >> 10), 0);\n    int _9582 = _9563 & 3;\n    float _9586;\n    if (_9582 == 0)\n    {\n        _9586 = _9579.x;\n    }\n    else\n    {\n        float _9594;\n        if (_9582 == 1)\n        {\n            _9594 = _9579.y;\n        }\n        else\n        {\n            float _9602;\n            if (_9582 == 2)\n            {\n                _9602 = _9579.z;\n            }\n            else\n            {\n                _9602 = _9579.w;\n            }\n            _9594 = _9602;\n        }\n        _9586 = _9594;\n    }\n    return float(y < (_9586 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9632 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9637 = _9632.xz - vec2(0.5);\n    vec2 _9640 = floor(_9637);\n    vec2 _9644 = _9637 - _9640;\n    int _9648 = int(_9640.x);\n    int _9652 = int(_9640.y);\n    int _9656 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9664 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9648;\n    int param_1 = _9652;\n    float _9672 = _9632.y;\n    float param_2 = _9672;\n    int param_3 = _9656;\n    ivec2 param_4 = _9664;\n    int _9680 = _9648 + 1;\n    int param_5 = _9680;\n    int param_6 = _9652;\n    float param_7 = _9672;\n    int param_8 = _9656;\n    ivec2 param_9 = _9664;\n    int _9694 = _9652 + 1;\n    int param_10 = _9648;\n    int param_11 = _9694;\n    float param_12 = _9672;\n    int param_13 = _9656;\n    ivec2 param_14 = _9664;\n    int param_15 = _9680;\n    int param_16 = _9694;\n    float param_17 = _9672;\n    int param_18 = _9656;\n    ivec2 param_19 = _9664;\n    float _9724 = _9644.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9724), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9724), _9644.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9314 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9324 = _9314 + vec3(dot(_9314, _9314.yzx + vec3(33.3300018310546875)));\n    return fract((_9324.x + _9324.y) * _9324.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9338 = floor(p);\n    vec2 _9341 = fract(p);\n    vec2 _9349 = (_9341 * _9341) * (vec2(3.0) - (_9341 * 2.0));\n    vec2 _9354 = mod(_9338, vec2(period));\n    vec2 _9361 = mod(_9338 + vec2(1.0), vec2(period));\n    vec2 param = _9354;\n    vec2 param_1 = vec2(_9361.x, _9354.y);\n    float _9373 = _9349.x;\n    vec2 param_2 = vec2(_9354.x, _9361.y);\n    vec2 param_3 = _9361;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9373), mix(fa_hash21(param_2), fa_hash21(param_3), _9373), _9349.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9416 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9416 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9424 = xz * 3.0;\n    vec2 _9430 = mod(floor(_9424), vec2(3840.0));\n    vec2 param = _9430 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9448 = fract(_9424) - vec2(0.5);\n    vec2 param_1 = _9430 + vec2(3.0);\n    vec2 param_2 = _9430 + vec2(29.0);\n    vec2 _9466 = _9448 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9430 + vec2(17.0);\n    float _9478 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9481 = length(_9466);\n    float _9486 = _9481 - (_9478 * 0.3499999940395355224609375);\n    return (_9466 / vec2(max(_9481, 9.9999997473787516355514526367188e-05))) * ((sin(_9486 * 70.0) * (((1.0 - _9478) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9486)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9448.x), abs(_9448.y))))) * _9416);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9740 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9740;\n    float _9744 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9744;\n    float _9748 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9748;\n    if (((_9740 <= 0.0) && (_9744 <= 0.0)) && (_9748 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9766 = 1.0 - fa_shelter(param);\n    float _9768 = wet;\n    float _9769 = _9768 * _9766;\n    wet = _9769;\n    float _9771 = snow;\n    float _9772 = _9771 * _9766;\n    snow = _9772;\n    float _9774 = pud;\n    float _9775 = _9774 * _9766;\n    pud = _9775;\n    if (((_9769 <= 0.0) && (_9772 <= 0.0)) && (_9775 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9790 = s.normal;\n    float _9794 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9790).y);\n    float _9797 = s.metallic;\n    float _9799 = 1.0 - clamp(_9797, 0.0, 1.0);\n    float _9803 = 1.0 - _9794;\n    float _9804 = wet * _9803;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9804) * _9799));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9804);\n    float _9827 = (0.300000011920928955078125 * _9804) * _9799;\n    if (_9827 > s.clearcoat)\n    {\n        s.clearcoat = _9827;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9840;\n    if (pud > 0.0)\n    {\n        _9840 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9840 = 0.0;\n    }\n    if (_9840 > 0.0)\n    {\n        vec2 _9858 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9858 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9858 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9891 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9840) * _9803;\n        if (_9891 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9891));\n            float _9906 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9906 > 0.0)\n            {\n                vec2 param_5 = _9858;\n                float param_6 = _9906;\n                float param_7 = fa_footprint;\n                vec2 _9918 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9918.x, 0.0, _9918.y) * _9891);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9891));\n            s.metallic *= (1.0 - _9891);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9891);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9891);\n            s.clearcoat = max(s.clearcoat, _9891);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9794 * 0.949999988079071044921875));\n    s.metallic *= _9803;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9794);\n    s.clearcoat *= _9803;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5616 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5624 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5627 = int(_5616);\n    int _5630 = int(_5624);\n    float _5640 = _5624 - float(_5630);\n    int _5695 = (_5627 * 9) + _5630;\n    int _5715 = ((_5627 + 1) * 9) + _5630;\n    return mix(mix(_5691[_5695], _5691[_5695 + 1], _5640), mix(_5691[_5715], _5691[_5715 + 1], _5640), _5616 - float(_5627));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12107 = false;\n    float _12108 = 1.0;\n    float _12109 = 1.0;\n    float _12110 = 1.0;\n    float _12111 = 0.0;\n    float _12112 = 0.0;\n    float _12113 = 0.0;\n    float _12114 = 0.0;\n    float _12116 = 1.0;\n    bool _12117 = false;\n    vec3 _12118 = vec3(0.0);\n    float _12119 = 1.0;\n    float _12120 = 1.0;\n    float _12121 = 1.0;\n    float _12122 = 0.0;\n    float _12123 = 0.0;\n    vec3 _12124 = vec3(1.0, 0.0, 0.0);\n    vec3 _12125 = vec3(0.0, 0.0, 1.0);\n    float _12126 = 1.0;\n    float _12127 = 1.0;\n    bool _12128 = false;\n    float _12129 = 0.0;\n    vec3 _12130 = vec3(1.0, 0.0, 0.0);\n    float _12131 = 0.0;\n    float _12132 = 0.0;\n    vec3 _12133 = vec3(1.0);\n    float _12134 = 0.0;\n    float _5774 = clamp(s.specular, 0.0, 1.0);\n    float _5778 = clamp(s.ior, 1.0, 3.0);\n    bool _5783 = (_5774 != 1.0) || (_5778 != 1.5);\n    bool _5791;\n    if (!_5783)\n    {\n        _5791 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5791 = _5783;\n    }\n    if (_5791)\n    {\n        float _5799 = (_5778 - 1.0) / (_5778 + 1.0);\n        f0 = mix(min(vec3(_5799 * _5799) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5774, s.albedo, vec3(metallic));\n        _12108 = mix(_5774, 1.0, metallic);\n        _12107 = true;\n    }\n    float _5826 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5826 > 0.0)\n    {\n        float _5834 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12111 = _5826;\n        _12112 = _5834;\n        float _5841 = _5834 * _5834;\n        _12113 = _5841;\n        _12114 = _5841 * _5841;\n        float _5853 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12116 = _5853;\n        _12109 = 1.0 - (_5826 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5853, 0.0, 1.0), 5.0))));\n        _12107 = true;\n    }\n    vec3 _5872 = max(s.sheen_color, vec3(0.0));\n    float _5881 = max(_5872.x, max(_5872.y, _5872.z));\n    if (_5881 > 0.0)\n    {\n        float _5889 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12117 = true;\n        _12118 = _5872;\n        _12119 = _5889;\n        _12120 = _5889 * _5889;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5889;\n        float _5906 = fa_sheen_albedo(param, param_1);\n        _12122 = _5906;\n        _12121 = 1.0 - min(_5881 * _5906, 1.0);\n        _12107 = true;\n    }\n    _12110 = _12109 * _12121;\n    float _5925 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5925 != 0.0)\n    {\n        vec3 _5940 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5940;\n        if (dot(_5940, _5940) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5952 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5952.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5952.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5952.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5956 = t;\n        vec3 _5957 = normalize(_5956);\n        t = _5957;\n        vec3 _5982 = normalize((_5957 * cos(s.anisotropy_rotation)) + ((cross(n, _5957) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12124 = _5982;\n        _12125 = cross(n, _5982);\n        float _5992 = roughness * roughness;\n        float _5998 = mix(_5992, 1.0, _5925 * _5925);\n        bool _6000 = _5925 > 0.0;\n        _12126 = _6000 ? _5998 : _5992;\n        _12127 = _6000 ? _5992 : _5998;\n        _12123 = _5925;\n        _12107 = true;\n    }\n    float _6017 = clamp(s.hair, 0.0, 1.0);\n    if (_6017 > 0.0)\n    {\n        vec3 _6032 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6032;\n        if (dot(_6032, _6032) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6043 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6043.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6043.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6043.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6047 = t_1;\n        vec3 _6048 = normalize(_6047);\n        t_1 = _6048;\n        vec3 _6057 = cross(n, _6048) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12130 = normalize((t_1 * s.hair_flow.x) + (_6057 * s.hair_flow.y));\n        }\n        else\n        {\n            _12130 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6057 * sin(s.anisotropy_rotation)));\n        }\n        _12128 = true;\n        _12129 = _6017;\n        _12131 = clamp(s.hair_shift, -1.0, 1.0);\n        _12132 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12133 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12134 = clamp(s.hair_wrap, 0.0, 1.0) * _6017;\n        _12107 = true;\n    }\n    return FaLayers(_12107, _12108, _12109, _12110, _12111, _12112, _12113, _12114, i.world_normal, _12116, _12117, _12118, _12119, _12120, _12121, _12122, _12123, _12124, _12125, _12126, _12127, _12128, _12129, _12130, _12131, _12132, _12133, _12134);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4774 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4774;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5427 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5432 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5427 > 0.0005000000237487256526947021484375)\n    {\n        if (_5432)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5427;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5427;\n        }\n    }\n    bool _5483 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5483)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5514 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5514)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5432 || _5483) || _5514)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4794 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4797 = _4794.x;\n    float _4799 = _4794.z;\n    vec2 e = vec2(_4797, _4799);\n    if (_4794.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4799)) * ((_4797 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4797)) * ((_4799 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10006 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10011 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10016 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10021 = fa_light_texel(param_3);\n    bool _10024 = _10021.z < 0.5;\n    bool _10032;\n    if (!_10024)\n    {\n        _10032 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10032 = _10024;\n    }\n    if (_10032)\n    {\n        return vec3(0.0);\n    }\n    float _10039 = max(_10006.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10042 = _10011.xyz;\n    vec3 _10046 = _10006.xyz;\n    vec3 _10050 = (fa_world_pos - _10046) / vec3(_10039);\n    vec3 _10059 = min(_10050 + vec3(0.5), (_10042 - vec3(0.5)) - _10050);\n    float _10068 = min(_10059.x, min(_10059.y, _10059.z));\n    if (!(_10068 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10083 = _10042 - vec3(1.0);\n    vec3 _10084 = clamp(_10050, vec3(0.0), _10083);\n    vec3 _10092 = min(floor(_10084), max(_10042 - vec3(2.0), vec3(0.0)));\n    vec3 _10096 = _10084 - _10092;\n    vec3 _10107 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10039));\n    int _10112 = int(_10016.y + 0.5);\n    float _10117 = 0.3257350027561187744140625 * n.y;\n    float _10121 = 0.3257350027561187744140625 * n.z;\n    float _10125 = 0.3257350027561187744140625 * n.x;\n    float _10132 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10139 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10148 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10155 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10168 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10175 = 8 + int(_10021.w);\n    float _10202;\n    float _10215;\n    float _10229;\n    for (int k = 0; k < _10175; k++)\n    {\n        float _10188 = float(k & 1);\n        float _10192 = float((k >> 1) & 1);\n        float _10196 = float((k >> 2) & 1);\n        if (_10188 > 0.5)\n        {\n            _10202 = _10096.x;\n        }\n        else\n        {\n            _10202 = 1.0 - _10096.x;\n        }\n        if (_10192 > 0.5)\n        {\n            _10215 = _10096.y;\n        }\n        else\n        {\n            _10215 = 1.0 - _10096.y;\n        }\n        if (_10196 > 0.5)\n        {\n            _10229 = _10096.z;\n        }\n        else\n        {\n            _10229 = 1.0 - _10096.z;\n        }\n        float _10239 = (_10202 * _10215) * _10229;\n        if (!(_10239 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10252 = min(_10092 + vec3(_10188, _10192, _10196), _10083);\n        int _10272 = int(((_10016.x + _10252.x) + (_10011.x * (_10252.y + (_10011.y * _10252.z)))) + 0.5);\n        vec2 _10286 = vec2(float(_10272 % _10112) * 10.0, 1024.0 + (float(_10272 / _10112) * 11.0));\n        vec2 param_4 = _10286 + vec2(9.5, 10.5);\n        vec4 _10294 = fa_gi_fetch(param_4);\n        bool _10297 = _10294.y < 0.5;\n        bool _10306;\n        if (!_10297)\n        {\n            _10306 = _10294.x > _10021.y;\n        }\n        else\n        {\n            _10306 = _10297;\n        }\n        if (_10306)\n        {\n            continue;\n        }\n        vec3 _10318 = _10107 - (_10046 + (_10252 * _10039));\n        float _10321 = length(_10318);\n        vec3 _10327 = _10318 / vec3(max(_10321, 9.9999997473787516355514526367188e-05));\n        float _10337 = max(9.9999997473787516355514526367188e-05, (dot(-_10327, n) + 1.0) * 0.5);\n        float w = _10239 * (_10337 * _10337);\n        vec3 param_5 = _10327;\n        vec2 param_6 = (_10286 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10356 = fa_gi_fetch(param_6);\n        float _10363 = _10321 / max(_10016.z, 9.9999997473787516355514526367188e-05);\n        float _10366 = _10356.x;\n        if (_10363 > _10366)\n        {\n            float _10379 = max(_10356.y - (_10366 * _10366), 0.0);\n            float _10384 = _10363 - _10366;\n            float _10393 = _10379 / max(_10379 + (_10384 * _10384), 9.9999999600419720025001879548654e-13);\n            w *= ((_10393 * _10393) * _10393);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10286 + vec2(0.5, 10.5);\n        vec2 param_8 = _10286 + vec2(1.5, 10.5);\n        vec2 param_9 = _10286 + vec2(2.5, 10.5);\n        vec2 param_10 = _10286 + vec2(3.5, 10.5);\n        vec2 param_11 = _10286 + vec2(4.5, 10.5);\n        vec2 param_12 = _10286 + vec2(5.5, 10.5);\n        vec2 param_13 = _10286 + vec2(6.5, 10.5);\n        vec2 param_14 = _10286 + vec2(7.5, 10.5);\n        vec2 param_15 = _10286 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10117)) + (fa_gi_fetch(param_9).xyz * _10121)) + (fa_gi_fetch(param_10).xyz * _10125)) + (fa_gi_fetch(param_11).xyz * _10132)) + (fa_gi_fetch(param_12).xyz * _10139)) + (fa_gi_fetch(param_13).xyz * _10148)) + (fa_gi_fetch(param_14).xyz * _10155)) + (fa_gi_fetch(param_15).xyz * _10168)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10068 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10517;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10517 = _10021.x;\n    }\n    else\n    {\n        _10517 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10016.w * _10517);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10538 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10546;\n    if (_10538)\n    {\n        _10546 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10546 = _10538;\n    }\n    vec4 _10547;\n    if (_10546)\n    {\n        _10547 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10547 = fa_mesh_fs_params[0];\n    }\n    vec3 _10559 = normalize(_10547.xyz - fa_world_pos);\n    int _10564 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10569 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10569) && (k < 8); k++)\n    {\n        int param = _10564 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10559;\n        vec3 _10594 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10599 = param_3 * left;\n        acc += (_10594 * _10599);\n        left -= _10599;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10628 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10628;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10670 = vec4(fa_world_pos, 1.0);\n        vec2 _10689 = vec2(dot(fa_mesh_fs_params[26], _10670), dot(fa_mesh_fs_params[27], _10670)) / vec2(max(dot(fa_mesh_fs_params[28], _10670), 9.9999997473787516355514526367188e-05));\n        float _10698;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10698 = (_10689.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10698 = 0.5 - (_10689.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10689.x * 0.5) + 0.5, _10698) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7605;\n    if (fa_lm.z > 0.5)\n    {\n        _7605 = 0.0;\n    }\n    else\n    {\n        _7605 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7616 = _7605 < 1.0;\n    bool _7622;\n    if (_7616)\n    {\n        int param = li;\n        _7622 = fa_light_baked(param);\n    }\n    else\n    {\n        _7622 = _7616;\n    }\n    return _7622 ? _7605 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7836 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7842;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7842 = normalize(_7836);\n    }\n    else\n    {\n        _7842 = normalize(_7836 - world_pos);\n    }\n    vec3 _7857;\n    if (dot(gn, _7842) < 0.0)\n    {\n        _7857 = -gn;\n    }\n    else\n    {\n        _7857 = gn;\n    }\n    return _7857;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _922 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _935 = (c - (ru * hx)) - p;\n        vec3 _941 = ru * (2.0 * hx);\n        float _947 = max(dot(_941, _941), 9.9999999392252902907785028219223e-09);\n        float _951 = dot(_935, _941);\n        float t = clamp((-_951) / _947, 0.0, 1.0);\n        if (_922)\n        {\n            float _966 = dot(r, _941);\n            float _972 = _947 - (_966 * _966);\n            if (abs(_972) > (9.9999997473787516355514526367188e-06 * _947))\n            {\n                t = clamp(((dot(r, _935) * _966) - _951) / _972, 0.0, 1.0);\n            }\n        }\n        return (p + _935) + (_941 * t);\n    }\n    vec3 q = p;\n    float _1004 = dot(r, axis);\n    bool _1012;\n    if (_922)\n    {\n        _1012 = abs(_1004) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1012 = _922;\n    }\n    if (_1012)\n    {\n        float _1022 = dot(c - p, axis) / _1004;\n        if (_1022 > 0.0)\n        {\n            q = p + (r * _1022);\n        }\n    }\n    vec3 _1035 = q - c;\n    vec2 xy = vec2(dot(_1035, ru), dot(_1035, uu));\n    if (shape > 0.5)\n    {\n        float _1050 = length(xy);\n        if (_1050 > hx)\n        {\n            xy *= (hx / _1050);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _684 = abs(d);\n    float _686 = _684.x;\n    float _688 = _684.y;\n    bool _689 = _686 >= _688;\n    bool _697;\n    if (_689)\n    {\n        _697 = _686 >= _684.z;\n    }\n    else\n    {\n        _697 = _689;\n    }\n    int _698;\n    if (_697)\n    {\n        _698 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _712;\n        if (_688 >= _684.z)\n        {\n            _712 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _712 = (d.z > 0.0) ? 4 : 5;\n        }\n        _698 = _712;\n    }\n    return _698;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _842 = dot(d, right);\n    float _846 = dot(d, up);\n    float _857;\n    if (((_842 * _842) + (_846 * _846)) > 1.0000000133514319600180897396058e-10)\n    {\n        _857 = atan(_846, _842) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _857 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_857 - floor(_857)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1088 = fa_light_base(param);\n    bool _1092 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1088;\n    vec4 _1096 = fa_light_texel(param_1);\n    int param_2 = _1088 + 1;\n    vec4 _1101 = fa_light_texel(param_2);\n    float _1104 = _1101.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1116 = _1092 && (_1104 > 2.5);\n    fa_light_is_area = _1116;\n    bool _1118 = _1104 < 0.5;\n    vec3 l;\n    if (_1118)\n    {\n        l = normalize(_1096.xyz);\n        if (_1092)\n        {\n            int param_3 = _1088 + 6;\n            vec4 _1132 = fa_light_texel(param_3);\n            if (_1132.z > 0.5)\n            {\n                int param_4 = _1088 + 4;\n                vec4 _1142 = fa_light_texel(param_4);\n                int param_5 = _1088 + 5;\n                vec4 _1147 = fa_light_texel(param_5);\n                vec2 param_6 = _1132.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1142.xyz) * _1142.w, (-dot(world_pos, _1147.xyz)) * _1147.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1177 = _1096.xyz;\n        vec3 _1179 = _1177 - world_pos;\n        vec3 to_light = _1179;\n        float _1182 = length(_1179);\n        float reach = _1182;\n        bool front = true;\n        if (_1116)\n        {\n            int param_8 = _1088 + 7;\n            reach = max(_1182 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1088 + 4;\n            vec4 _1206 = fa_light_texel(param_9);\n            int param_10 = _1088 + 5;\n            vec4 _1211 = fa_light_texel(param_10);\n            int param_11 = _1088 + 6;\n            vec4 _1216 = fa_light_texel(param_11);\n            float _1217 = _1216.w;\n            int param_12 = _1088 + 2;\n            vec3 _1224 = normalize(fa_light_texel(param_12).xyz);\n            bool _1226 = _1217 > 1.5;\n            bool _1234;\n            if (!_1226)\n            {\n                _1234 = dot(_1224, to_light) < 0.0;\n            }\n            else\n            {\n                _1234 = _1226;\n            }\n            front = _1234;\n            vec3 r = vec3(0.0);\n            bool _1241 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1252;\n            if (_1241)\n            {\n                _1252 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1252 = _1241;\n            }\n            vec4 _1253;\n            if (_1252)\n            {\n                _1253 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1253 = fa_mesh_fs_params[0];\n            }\n            vec3 _1266 = _1253.xyz - world_pos;\n            bool _1270 = dot(n, n) > 0.5;\n            bool _1278;\n            if (_1270)\n            {\n                _1278 = dot(_1266, _1266) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1278 = _1270;\n            }\n            if (_1278)\n            {\n                r = reflect(-normalize(_1266), normalize(n));\n            }\n            vec3 param_13 = _1177;\n            vec3 param_14 = _1224;\n            vec3 param_15 = _1206.xyz;\n            vec3 param_16 = _1211.xyz;\n            float param_17 = _1206.w;\n            float param_18 = _1211.w;\n            float param_19 = _1217;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1314 = length(to_light);\n        dist = _1314;\n        l = to_light / vec3(max(_1314, 9.9999997473787516355514526367188e-05));\n        float _1328 = reach / max(_1096.w, 0.001000000047497451305389404296875);\n        float _1334 = clamp(1.0 - (_1328 * _1328), 0.0, 1.0);\n        float _1336;\n        if (front)\n        {\n            _1336 = _1334 * _1334;\n        }\n        else\n        {\n            _1336 = 0.0;\n        }\n        atten = _1336;\n        bool _1347 = _1104 < 2.5;\n        if ((_1104 > 1.5) && _1347)\n        {\n            int param_22 = _1088 + 2;\n            vec4 _1355 = fa_light_texel(param_22);\n            float _1365 = _1355.w;\n            int param_23 = _1088 + 3;\n            vec4 _1370 = fa_light_texel(param_23);\n            float _1371 = _1370.x;\n            float cos_inner = _1371;\n            if (_1371 > 1.5)\n            {\n                cos_inner = mix(_1365, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1365, cos_inner, dot(-l, normalize(_1355.xyz)));\n        }\n        if (_1092 && (_1104 < 1.5))\n        {\n            int param_24 = _1088 + 6;\n            vec4 _1395 = fa_light_texel(param_24);\n            if (_1395.z > 0.5)\n            {\n                vec3 _1403 = -to_light;\n                int param_25 = _1088 + 4;\n                int param_26 = _1088 + 5;\n                vec3 _1417 = fa_light_texel(param_25).xyz;\n                vec3 _1421 = fa_light_texel(param_26).xyz;\n                vec3 _1430 = vec3(dot(_1403, _1417), dot(_1403, _1421), dot(_1403, cross(_1417, _1421)));\n                vec3 param_27 = _1430;\n                int _1434 = fa_cube_face(param_27);\n                int param_28 = _1434;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1461 = vec2(dot(_1430, cross(param_29, param_30)), dot(_1430, param_30)) / vec2(max(dot(_1430, param_29), 9.9999997473787516355514526367188e-05));\n                int _1465 = _1434 / 3;\n                vec2 param_31 = _1395.xy + (vec2(float(_1434 - (_1465 * 3)), float(_1465)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1461.x), 0.5 - (0.5 * _1461.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1088 + 7;\n            vec4 _1495 = fa_light_texel(param_33);\n            if (_1495.z > 0.5)\n            {\n                int param_34 = _1088 + 2;\n                int param_35 = _1088 + 4;\n                int param_36 = _1088 + 5;\n                vec2 param_37 = _1495.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1092 && _1347)\n            {\n                int param_42 = _1088 + 6;\n                vec4 _1542 = fa_light_texel(param_42);\n                int param_43 = _1088 + 7;\n                vec4 _1547 = fa_light_texel(param_43);\n                bool _1550 = _1542.z > 0.5;\n                bool _1557;\n                if (!_1550)\n                {\n                    _1557 = _1547.z > 0.5;\n                }\n                else\n                {\n                    _1557 = _1550;\n                }\n                if (_1557)\n                {\n                    int param_44 = _1088 + 2;\n                    vec4 _1564 = fa_light_texel(param_44);\n                    vec3 _1568 = normalize(_1564.xyz);\n                    int param_45 = _1088 + 4;\n                    vec4 _1573 = fa_light_texel(param_45);\n                    int param_46 = _1088 + 5;\n                    vec4 _1578 = fa_light_texel(param_46);\n                    if (_1550)\n                    {\n                        vec3 _1586 = -to_light;\n                        float _1593 = _1564.w;\n                        float _1609 = 0.5 / max(dot(_1586, _1568) * (sqrt(max(1.0 - (_1593 * _1593), 0.0)) / max(_1593, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1542.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1586, _1573.xyz) * _1609), 0.5 - (dot(_1586, _1578.xyz) * _1609));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1547.z > 0.5)\n                    {\n                        vec2 param_49 = _1547.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1568;\n                        vec3 param_52 = _1573.xyz;\n                        vec3 param_53 = _1578.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12095 = _1101.xyz * atten;\n    if (_1092)\n    {\n        _12095 *= fa_light_tint;\n    }\n    int _1678;\n    if (_1118)\n    {\n        _1678 = 0;\n    }\n    else\n    {\n        _1678 = ((_1104 > 1.5) && (_1104 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12095, atten, 1.0, dist, _1678);\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2479 = fa_shadow_depth(param, param_1);\n    float _2483;\n    if (conv.x < 0.5)\n    {\n        _2483 = _2479;\n    }\n    else\n    {\n        _2483 = (conv.y * conv.z) / (conv.z - (_2479 * (conv.z - conv.y)));\n    }\n    return _2483;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2383;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2383 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2383 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2383, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2529 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2535 = vec2(cos(_2529), sin(_2529));\n    vec2 dir = _2535;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2544;\n        if (k < 0.0)\n        {\n            _2544 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2544 = k;\n        }\n        float _2567 = clamp((_2544 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2585 = sqrt((float(i) + 0.5) * 0.0625) * _2567;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2585));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2599 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2599 < (zr - (_2585 * plane)))\n            {\n                sum += _2599;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2627 = sum / cnt;\n        float _2637;\n        if (k < 0.0)\n        {\n            _2637 = (-k) / max(_2627, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2637 = k;\n        }\n        fa_shadow_want = ((max(zr - _2627, 0.0) * unit) * _2637) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2535;\n    }\n    float lit = 0.0;\n    int _2665 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2665; i_1++)\n    {\n        float _2684 = sqrt((float(i_1) + 0.5) / float(_2665)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2684));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2684 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2665);\n}\n\nfloat fa_vsm_sample(int level, vec3 world, vec3 n, vec3 l)\n{\n    int param = level;\n    vec4 _2901 = fa_vsm_texel(param);\n    int param_1 = 12;\n    vec4 _2905 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    vec4 _2909 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    vec4 _2912 = fa_vsm_texel(param_3);\n    float _2917 = exp2(float(level));\n    vec3 _2922 = _2905.xyz;\n    vec3 _2926 = _2909.xyz;\n    vec2 _2930 = _2901.xy;\n    vec2 _2933 = vec2(0.125 * _2917);\n    vec2 _2935 = floor((vec2(dot(world, _2922), dot(world, _2926)) - _2930) / _2933);\n    float _2937 = _2935.x;\n    bool _2938 = _2937 < 0.0;\n    bool _2945;\n    if (!_2938)\n    {\n        _2945 = _2935.y < 0.0;\n    }\n    else\n    {\n        _2945 = _2938;\n    }\n    bool _2952;\n    if (!_2945)\n    {\n        _2952 = _2937 >= 64.0;\n    }\n    else\n    {\n        _2952 = _2945;\n    }\n    bool _2959;\n    if (!_2952)\n    {\n        _2959 = _2935.y >= 64.0;\n    }\n    else\n    {\n        _2959 = _2952;\n    }\n    if (_2959)\n    {\n        return -1.0;\n    }\n    ivec2 _2973 = (ivec2(_2901.zw + vec2(0.5)) + ivec2(_2935)) & ivec2(63);\n    int _2981 = (_2973.y * 64) + _2973.x;\n    int param_4 = (1024 * (1 + level)) + (_2981 >> 2);\n    vec4 _2991 = fa_vsm_texel(param_4);\n    int _2994 = _2981 & 3;\n    float _2998;\n    if (_2994 == 0)\n    {\n        _2998 = _2991.x;\n    }\n    else\n    {\n        float _3006;\n        if (_2994 == 1)\n        {\n            _3006 = _2991.y;\n        }\n        else\n        {\n            float _3014;\n            if (_2994 == 2)\n            {\n                _3014 = _2991.z;\n            }\n            else\n            {\n                _3014 = _2991.w;\n            }\n            _3006 = _3014;\n        }\n        _2998 = _3006;\n    }\n    if (_2998 < 0.5)\n    {\n        return -1.0;\n    }\n    float _3034 = float(_2998 > 8191.5);\n    int _3043 = int((_2998 - (_3034 * 8192.0)) + 0.5) - 1;\n    int _3048 = int(_2912.w + 0.5);\n    int param_5 = 16;\n    vec4 _3051 = fa_vsm_texel(param_5);\n    float _3055 = _2917 * 0.0009765625;\n    float _3060 = clamp(dot(n, l), 0.0, 1.0);\n    float _3066 = sqrt(1.0 - (_3060 * _3060));\n    float _3072 = min(_3066 / max(_3060, 0.20000000298023223876953125), 4.0);\n    float _3077;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3077 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3077 = _2917 * 0.00146484375;\n    }\n    vec3 _3093 = world + (n * (_3077 * _3066));\n    int _3123 = _3043 / _3048;\n    vec2 _3139 = (vec2(float(_3043 - (_3123 * _3048)), float(_3123)) * 136.0) + vec2(4.0, 4.0 + _3051.w);\n    vec2 _3145 = _3051.xy;\n    float _3170 = max(_3051.z, 0.001000000047497451305389404296875);\n    float _3175;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3175 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3175 = _2917 * 0.00146484375;\n    }\n    fa_vsm_fresh = _3034;\n    vec2 param_6 = (_3139 + clamp((((vec2(dot(_3093, _2922), dot(_3093, _2926)) - _2930) / _2933) - _2935) * 128.0, vec2(-4.0), vec2(132.0))) / _3145;\n    vec4 param_7 = vec4((_3139 - vec2(3.5)) / _3145, (_3139 + vec2(131.5)) / _3145);\n    float param_8 = clamp((dot(_3093, _2912.xyz) - _2905.w) * _2909.w, 0.0, 1.0) - ((_3175 * (1.0 + (0.5 * _3072))) / _3170);\n    float param_9 = _3055;\n    float param_10 = _3170;\n    float param_11 = _3170 * 0.25;\n    float param_12 = ((_3055 * min(_3072, 3.0)) * 0.5) / _3170;\n    vec3 param_13 = vec3(0.0);\n    int param_14 = int(fa_shadows[25].z + 0.5);\n    float param_15 = fa_shadows[25].w;\n    float _3237 = fa_shadow_filter(param_6, param_7, param_8, param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n    return _3237;\n}\n\nfloat fa_vsm_sun(vec3 world, vec3 n, vec3 l)\n{\n    float _3249 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    if (_3249 > fa_shadows[24].x)\n    {\n        return 1.0;\n    }\n    int param = 15;\n    vec4 _3261 = fa_vsm_texel(param);\n    int _3266 = int(_3261.w + 0.5);\n    float _3281 = log2(max(((_3261.x * _3249) + _3261.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3261.z;\n    int _3287 = clamp(int(floor(_3281)), 0, _3266);\n    bool _3299 = _3287 < _3266;\n    float _3301;\n    if (((fa_shadows[25].y > 0.0) && (_3281 > 0.0)) && _3299)\n    {\n        _3301 = clamp((fract(_3281) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n    }\n    else\n    {\n        _3301 = 0.0;\n    }\n    bool _3323 = (int(fa_shadows[25].z + 0.5) == 2) && _3299;\n    bool wide = _3323;\n    int _3326;\n    if (_3323)\n    {\n        _3326 = min((_3287 + 2), _3266);\n    }\n    else\n    {\n        _3326 = _3287;\n    }\n    int level = _3326;\n    fa_shadow_rmax = 3.5;\n    float s = -1.0;\n    float s2 = -1.0;\n    int shown = -1;\n    float shown_fresh = 0.0;\n    int _3342 = _3266 + 3;\n    for (int i = 0; i < _3342; i++)\n    {\n        if (level > _3266)\n        {\n            break;\n        }\n        int param_1 = level;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3367 = fa_vsm_sample(param_1, param_2, param_3, param_4);\n        if (wide)\n        {\n            wide = false;\n            bool _3377 = (_3367 >= 0.0) && (_3367 < 1.0);\n            bool _3388;\n            if (_3377)\n            {\n                _3388 = (fa_shadow_want * exp2(float(level - _3287))) > 3.5;\n            }\n            else\n            {\n                _3388 = _3377;\n            }\n            if (!_3388)\n            {\n                level = _3287;\n                continue;\n            }\n            s = _3367;\n            shown = level;\n            shown_fresh = fa_vsm_fresh;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = _3367;\n            break;\n        }\n        if (_3367 < 0.0)\n        {\n            level++;\n            continue;\n        }\n        s = _3367;\n        shown = level;\n        shown_fresh = fa_vsm_fresh;\n        if ((_3301 <= 0.0) || (level != _3287))\n        {\n            break;\n        }\n        level++;\n    }\n    fa_shadow_rmax = 16.0;\n    fa_vsm_level = shown;\n    fa_vsm_fresh = shown_fresh;\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (s2 >= 0.0)\n    {\n        s = mix(s, s2, _3301);\n    }\n    float _3448 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n    return mix(s, 1.0, clamp((_3249 - (fa_shadows[24].x - _3448)) / _3448, 0.0, 1.0));\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2422;\n    if (i == 0)\n    {\n        _2422 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2438;\n        if (i == 1)\n        {\n            _2438 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2446;\n            if (i == 2)\n            {\n                _2446 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2446 = fa_shadows[24].w;\n            }\n            _2438 = _2446;\n        }\n        _2422 = _2438;\n    }\n    return _2422;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2730 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2735 = clamp(dot(n, l), 0.0, 1.0);\n    float _2741 = sqrt(1.0 - (_2735 * _2735));\n    float _2749 = min(_2741 / max(_2735, 0.20000000298023223876953125), 4.0);\n    float _2754;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2754 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2754 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2779 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2754 * _2741)), 1.0);\n    float _2786 = _2779.x;\n    bool _2789 = _2786 < fa_shadows[ci * 1 + 16].x;\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2786 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    bool _2807;\n    if (!_2798)\n    {\n        _2807 = _2779.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2807 = _2798;\n    }\n    bool _2816;\n    if (!_2807)\n    {\n        _2816 = _2779.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2816 = _2807;\n    }\n    bool _2823;\n    if (!_2816)\n    {\n        _2823 = _2779.z > 1.0;\n    }\n    else\n    {\n        _2823 = _2816;\n    }\n    if (_2823)\n    {\n        return -1.0;\n    }\n    float _2831;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2831 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2831 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2779.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2779.z - ((_2831 * (1.0 + (0.5 * _2749))) / _2730);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2730;\n    float param_5 = _2730 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2749, 3.0)) * 0.5) / _2730;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    float _2884 = fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n    return _2884;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3783 = int(fa_shadows[25].x + 0.5);\n    if (_3783 < 1)\n    {\n        return 1.0;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 param = world;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _3800 = fa_vsm_sun(param, param_1, param_2);\n        return _3800;\n    }\n    float _3811 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param_3 = _3783 - 1;\n    if (_3811 > fa_shadow_split_at(param_3))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3823 = _3783 > 1;\n    bool _3830;\n    if (_3823)\n    {\n        _3830 = _3811 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3830 = _3823;\n    }\n    if (_3830)\n    {\n        ci = 1;\n    }\n    bool _3834 = _3783 > 2;\n    bool _3841;\n    if (_3834)\n    {\n        _3841 = _3811 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3841 = _3834;\n    }\n    if (_3841)\n    {\n        ci = 2;\n    }\n    bool _3845 = _3783 > 3;\n    bool _3852;\n    if (_3845)\n    {\n        _3852 = _3811 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3852 = _3845;\n    }\n    if (_3852)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3863 = min(_3783, 4);\n    float _3904;\n    for (int c = ci; c < _3863; c++)\n    {\n        int param_4 = c;\n        vec3 param_5 = world;\n        vec3 param_6 = n;\n        vec3 param_7 = l;\n        float _3883 = fa_shadow_cascade(param_4, param_5, param_6, param_7);\n        if (s >= 0.0)\n        {\n            s2 = _3883;\n            break;\n        }\n        if (_3883 < 0.0)\n        {\n            continue;\n        }\n        s = _3883;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_8 = ci - 1;\n                _3904 = fa_shadow_split_at(param_8);\n            }\n            else\n            {\n                _3904 = fa_shadows[28].w;\n            }\n            int param_9 = ci;\n            float _3923 = fa_shadows[25].y * max(fa_shadow_split_at(param_9) - _3904, 9.9999997473787516355514526367188e-05);\n            int param_10 = ci;\n            t = clamp((_3811 - (fa_shadow_split_at(param_10) - _3923)) / _3923, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3955;\n        if ((ci + 1) < _3783)\n        {\n            _3955 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3955 = 1.0;\n        }\n        s = mix(s, _3955, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4124 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4130;\n    if (_4124)\n    {\n        _4130 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4130 = _4124;\n    }\n    if (_4130)\n    {\n        float _4144 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4152 = vec4(fa_world_pos, 1.0);\n        float _4158 = dot(fa_mesh_fs_params[28], _4152);\n        if (_4158 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4177 = vec2(dot(fa_mesh_fs_params[26], _4152), dot(fa_mesh_fs_params[27], _4152)) / vec2(_4158);\n            float _4182 = (_4177.x * 0.5) + 0.5;\n            float _4186;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4186 = (_4177.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4186 = 0.5 - (_4177.y * 0.5);\n            }\n            bool _4202 = _4182 >= 0.0;\n            bool _4208;\n            if (_4202)\n            {\n                _4208 = _4182 < 1.0;\n            }\n            else\n            {\n                _4208 = _4202;\n            }\n            bool _4214;\n            if (_4208)\n            {\n                _4214 = _4186 >= 0.0;\n            }\n            else\n            {\n                _4214 = _4208;\n            }\n            bool _4220;\n            if (_4214)\n            {\n                _4220 = _4186 < 1.0;\n            }\n            else\n            {\n                _4220 = _4214;\n            }\n            if (_4220)\n            {\n                vec4 _4245 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4182, _4186) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4248 = _4245.w > 0.5;\n                bool _4264;\n                if (_4248)\n                {\n                    _4264 = abs(_4144 - _4245.x) <= (((0.00200000009499490261077880859375 * _4144) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4264 = _4248;\n                }\n                if (_4264)\n                {\n                    rt_hit = true;\n                    rt_vis = _4245.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4271 = !rt_hit;\n    bool _4278;\n    if (!_4271)\n    {\n        _4278 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4278 = _4271;\n    }\n    if (_4278)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4287 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4287;\n    }\n    if (rt_hit)\n    {\n        float _4294;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4294 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4294 = rt_vis;\n        }\n        return _4294;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4317 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4320 = _4317.w > 0.5;\n    bool _4330;\n    if (_4320)\n    {\n        _4330 = abs(d - _4317.x) <= tol;\n    }\n    else\n    {\n        _4330 = _4320;\n    }\n    if (_4330)\n    {\n        best = min(best, mod(floor(_4317.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3463 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3470;\n    if (!_3463)\n    {\n        _3470 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3470 = _3463;\n    }\n    if (_3470)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3483 = fa_light_texel(param);\n    float _3484 = _3483.x;\n    if (_3484 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3493 = int(_3484 + 0.5);\n    int param_1 = _3493;\n    vec4 _3497 = fa_light_texel(param_1);\n    int param_2 = _3493 + 1;\n    vec4 _3502 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3505 = _3497.y;\n    if (_3505 > 0.0)\n    {\n        float _3522 = 1.0 - smoothstep(0.75 * _3505, _3505, length(world - fa_shadows[27].xyz));\n        fade = _3522;\n        if (_3522 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3497.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3546 = (_3493 + 2) + (face * 6);\n    int param_4 = _3546;\n    int param_5 = _3546 + 1;\n    int param_6 = _3546 + 3;\n    vec4 _3560 = fa_light_texel(param_6);\n    int param_7 = _3546 + 4;\n    vec4 _3565 = fa_light_texel(param_7);\n    int param_8 = _3546 + 5;\n    vec4 _3570 = fa_light_texel(param_8);\n    float _3582 = _3570.x * max(dot(_3560, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3587 = clamp(dot(n, l), 0.0, 1.0);\n    float _3610 = clamp(dot(n, _3560.xyz), -1.0, 1.0);\n    float _3629 = min(sqrt(1.0 - (_3610 * _3610)) / max(abs(dot(n, world - lpos)) / max(dot(_3560, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3632 = _3502.y;\n    float _3634;\n    if (_3632 > 0.0)\n    {\n        _3634 = _3632;\n    }\n    else\n    {\n        _3634 = 1.5 * _3582;\n    }\n    vec4 _3654 = vec4(world + (n * (_3634 * sqrt(1.0 - (_3587 * _3587)))), 1.0);\n    float _3658 = dot(_3560, _3654);\n    float _3661 = _3570.y;\n    if (_3658 < _3661)\n    {\n        return 1.0;\n    }\n    vec2 _3676 = vec2(dot(fa_light_texel(param_4), _3654), dot(fa_light_texel(param_5), _3654)) / vec2(_3658);\n    float _3678 = _3676.x;\n    bool _3681 = _3678 < _3565.x;\n    bool _3690;\n    if (!_3681)\n    {\n        _3690 = _3678 > _3565.z;\n    }\n    else\n    {\n        _3690 = _3681;\n    }\n    bool _3699;\n    if (!_3690)\n    {\n        _3699 = _3676.y < _3565.y;\n    }\n    else\n    {\n        _3699 = _3690;\n    }\n    bool _3708;\n    if (!_3699)\n    {\n        _3708 = _3676.y > _3565.w;\n    }\n    else\n    {\n        _3708 = _3699;\n    }\n    if (_3708)\n    {\n        return 1.0;\n    }\n    float _3714 = _3502.x;\n    float _3716;\n    if (_3714 > 0.0)\n    {\n        _3716 = _3714;\n    }\n    else\n    {\n        _3716 = 1.5 * _3582;\n    }\n    vec2 param_9 = _3676;\n    vec4 param_10 = _3565;\n    float param_11 = _3658 - (_3716 * (1.0 + (0.5 * _3629)));\n    float param_12 = _3582;\n    float param_13 = 1.0;\n    float param_14 = _3570.z * 0.25;\n    float param_15 = (_3582 * min(_3629, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3661, _3570.z);\n    int param_17 = int(_3497.z + 0.5);\n    float param_18 = _3497.w;\n    float _3767 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _3767, fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4350 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4356;\n    if (_4350)\n    {\n        _4356 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4356 = _4350;\n    }\n    bool _4362;\n    if (_4356)\n    {\n        _4362 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4362 = _4356;\n    }\n    if (_4362)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4374 = fa_light_texel(param);\n        float _4375 = _4374.z;\n        if (_4375 > 0.5)\n        {\n            traced = true;\n            float _4388 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4394 = ((0.00200000009499490261077880859375 * _4388) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4400 = vec4(world, 1.0);\n            float _4405 = dot(fa_mesh_fs_params[28], _4400);\n            if (_4405 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4422 = vec2(dot(fa_mesh_fs_params[26], _4400), dot(fa_mesh_fs_params[27], _4400)) / vec2(_4405);\n                float _4427 = (_4422.x * 0.5) + 0.5;\n                float _4431;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4431 = (_4422.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4431 = 0.5 - (_4422.y * 0.5);\n                }\n                bool _4447 = _4427 >= 0.0;\n                bool _4453;\n                if (_4447)\n                {\n                    _4453 = _4427 < 1.0;\n                }\n                else\n                {\n                    _4453 = _4447;\n                }\n                bool _4459;\n                if (_4453)\n                {\n                    _4459 = _4431 >= 0.0;\n                }\n                else\n                {\n                    _4459 = _4453;\n                }\n                bool _4465;\n                if (_4459)\n                {\n                    _4465 = _4431 < 1.0;\n                }\n                else\n                {\n                    _4465 = _4459;\n                }\n                if (_4465)\n                {\n                    ivec2 _4472 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4483 = clamp(ivec2(vec2(_4427, _4431) * fa_mesh_fs_params[24].zw), ivec2(0), _4472 - ivec2(1));\n                    float _4487;\n                    if (_4375 < 1.5)\n                    {\n                        _4487 = 1.0;\n                    }\n                    else\n                    {\n                        _4487 = (_4375 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4502 = texelFetch(fa_screen_tex_fa_shadow_smp, _4483, 0);\n                    bool _4505 = _4502.w > 0.5;\n                    bool _4515;\n                    if (_4505)\n                    {\n                        _4515 = abs(_4388 - _4502.x) <= _4394;\n                    }\n                    else\n                    {\n                        _4515 = _4505;\n                    }\n                    if (_4515)\n                    {\n                        best = mod(floor(_4502.z / _4487), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4483 + ivec2(-1);\n                        ivec2 param_2 = _4472;\n                        float param_3 = _4388;\n                        float param_4 = _4394;\n                        float param_5 = _4487;\n                        float param_6 = best;\n                        float _4540 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4540;\n                        ivec2 param_7 = _4483 + ivec2(0, -1);\n                        ivec2 param_8 = _4472;\n                        float param_9 = _4388;\n                        float param_10 = _4394;\n                        float param_11 = _4487;\n                        float param_12 = _4540;\n                        float _4555 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4555;\n                        ivec2 param_13 = _4483 + ivec2(1, -1);\n                        ivec2 param_14 = _4472;\n                        float param_15 = _4388;\n                        float param_16 = _4394;\n                        float param_17 = _4487;\n                        float param_18 = _4555;\n                        float _4570 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4570;\n                        ivec2 param_19 = _4483 + ivec2(-1, 0);\n                        ivec2 param_20 = _4472;\n                        float param_21 = _4388;\n                        float param_22 = _4394;\n                        float param_23 = _4487;\n                        float param_24 = _4570;\n                        float _4585 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4585;\n                        ivec2 param_25 = _4483 + ivec2(1, 0);\n                        ivec2 param_26 = _4472;\n                        float param_27 = _4388;\n                        float param_28 = _4394;\n                        float param_29 = _4487;\n                        float param_30 = _4585;\n                        float _4600 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4600;\n                        ivec2 param_31 = _4483 + ivec2(-1, 1);\n                        ivec2 param_32 = _4472;\n                        float param_33 = _4388;\n                        float param_34 = _4394;\n                        float param_35 = _4487;\n                        float param_36 = _4600;\n                        float _4615 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4615;\n                        ivec2 param_37 = _4483 + ivec2(0, 1);\n                        ivec2 param_38 = _4472;\n                        float param_39 = _4388;\n                        float param_40 = _4394;\n                        float param_41 = _4487;\n                        float param_42 = _4615;\n                        float _4630 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4630;\n                        ivec2 param_43 = _4483 + ivec2(1);\n                        ivec2 param_44 = _4472;\n                        float param_45 = _4388;\n                        float param_46 = _4394;\n                        float param_47 = _4487;\n                        float param_48 = _4630;\n                        float _4645 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4645;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4648 = !traced;\n    bool _4655;\n    if (!_4648)\n    {\n        _4655 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4655 = _4648;\n    }\n    if (_4655)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _4668 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4668;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6802 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6809;\n    if (!_6802)\n    {\n        _6809 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6809 = _6802;\n    }\n    if (_6809)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6822 = fa_light_texel(param);\n    float _6823 = _6822.y;\n    float len = _6823;\n    if (_6823 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6833 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6841;\n    if (_6833)\n    {\n        _6841 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6841 = _6833;\n    }\n    vec4 _6842;\n    if (_6841)\n    {\n        _6842 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6842 = fa_mesh_fs_params[0];\n    }\n    float _6853 = length(world - _6842.xyz);\n    float _6862 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6853);\n    if (_6862 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6868 = len;\n    float _6871 = min(_6868, 0.89999997615814208984375 * dist);\n    len = _6871;\n    float _6876 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6853);\n    float _6881 = _6876 + (0.5 * _6871);\n    vec3 _6887 = world + (gn * _6876);\n    float _6889 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6950;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6904 = (float(k) + _6889) * 0.083333335816860198974609375;\n        vec3 _6912 = _6887 + (l * (_6904 * len));\n        vec4 _6918 = vec4(_6912, 1.0);\n        float _6923 = dot(fa_mesh_fs_params[28], _6918);\n        if (_6923 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6941 = vec2(dot(fa_mesh_fs_params[26], _6918), dot(fa_mesh_fs_params[27], _6918)) / vec2(_6923);\n        float _6945 = _6941.x * 0.5;\n        float _6946 = _6945 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6950 = (_6941.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6950 = 0.5 - (_6941.y * 0.5);\n        }\n        bool _6966 = _6946 < 0.0;\n        bool _6973;\n        if (!_6966)\n        {\n            _6973 = _6946 >= 1.0;\n        }\n        else\n        {\n            _6973 = _6966;\n        }\n        bool _6980;\n        if (!_6973)\n        {\n            _6980 = _6950 < 0.0;\n        }\n        else\n        {\n            _6980 = _6973;\n        }\n        bool _6987;\n        if (!_6980)\n        {\n            _6987 = _6950 >= 1.0;\n        }\n        else\n        {\n            _6987 = _6980;\n        }\n        if (_6987)\n        {\n            break;\n        }\n        vec4 _7011 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6946, _6950) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7011.w < 0.5)\n        {\n            continue;\n        }\n        float _7029 = (dot(fa_mesh_fs_params[29].xyz, _6912) + fa_mesh_fs_params[29].w) - _7011.x;\n        if ((_7029 > _6876) && (_7029 < _6881))\n        {\n            occ = max(occ, (1.0 - (_6904 * _6904)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6946, 0.5 - _6945), min(_6950, 1.0 - _6950))));\n        }\n    }\n    return 1.0 - (occ * _6862);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7689 = fa_baked_keep(param);\n    if (_7689 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7715 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12178 = _7715.color;\n    float _12179 = _7715.attenuation;\n    float _12180 = _7715.shadow;\n    bool _7718 = _7715.type == 0;\n    if (_7718 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7715.direction;\n        float _7729 = fa_shadow_factor(param_5, param_6);\n        _12180 = _7729;\n        _12178 *= _7729;\n    }\n    else\n    {\n        bool _7740 = _7715.type != 0;\n        bool _7746;\n        if (_7740)\n        {\n            _7746 = _12179 > 0.0;\n        }\n        else\n        {\n            _7746 = _7740;\n        }\n        if (_7746)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7715.direction;\n            float _7765 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12180 = _7765;\n            _12178 *= _7765;\n        }\n    }\n    bool _7775 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7781;\n    if (_7775)\n    {\n        _7781 = _12179 > 0.0;\n    }\n    else\n    {\n        _7781 = _7775;\n    }\n    if (_7781)\n    {\n        float _7788;\n        if (_7718)\n        {\n            _7788 = 1000000000.0;\n        }\n        else\n        {\n            _7788 = _7715._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7715.direction;\n        float param_18 = _7788;\n        float _7806 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12180 *= _7806;\n        _12178 *= _7806;\n    }\n    float _7819 = _12179;\n    float _7820 = _7819 * _7689;\n    _12179 = _7820;\n    vec3 _7824 = _12178;\n    vec3 _7825 = _7824 * _7689;\n    _12178 = _7825;\n    return LightSample(_7715.direction, _7825, _7820, _12180, _7715._distance, _7715.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7896 = v - (n * dot(v, n));\n    vec3 t = _7896;\n    float _7900 = dot(_7896, _7896);\n    float l2 = _7900;\n    if (_7900 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7910;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7910 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7910 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7910;\n        l2 = dot(_7910, _7910);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8297;\n    if ((j == 0) || (j == 7))\n    {\n        _8297 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8307;\n        if ((j == 3) || (j == 4))\n        {\n            _8307 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8307 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8297 = _8307;\n    }\n    float _8328;\n    if ((j == 1) || (j == 2))\n    {\n        _8328 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8337;\n        if ((j == 5) || (j == 6))\n        {\n            _8337 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8337 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8328 = _8337;\n    }\n    return (pc + (ex * _8297)) + (ey * _8328);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7945 = dot(a, a);\n    float _7949 = dot(b, b);\n    if ((_7945 < 1.0000000195414813782625560981111e-24) || (_7949 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7963 = a * inversesqrt(_7945);\n    vec3 _7968 = b * inversesqrt(_7949);\n    float _7972 = dot(_7963, _7968);\n    float _7975 = abs(_7972);\n    float g = (((((((((((0.0416471660137176513671875 * _7975) - 0.1924748718738555908203125) * _7975) + 0.4179156124591827392578125) * _7975) - 0.616057217121124267578125) * _7975) + 0.777722418308258056640625) * _7975) - 0.999542415142059326171875) * _7975) + 1.570791721343994140625;\n    if (_7972 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7972 * _7972), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7963, _7968) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8032 = a.z > 0.0;\n    bool _8036 = b.z > 0.0;\n    if (_8032 && _8036)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8032 != _8036)\n        {\n            vec3 _8071 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8071.z = 0.0;\n            if (_8032)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8071;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8071;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8071;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8071;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8120 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _8146 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _8172 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _8198 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8120;\n    vec3 param_1 = _8146;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _8146;\n    vec3 param_7 = _8172;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _8172;\n    vec3 param_13 = _8198;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _8198;\n    vec3 param_19 = _8120;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8366 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8384;\n    for (int k = 0; k < (2 * _8366); k++)\n    {\n        bool _8381 = k >= _8366;\n        if (_8381)\n        {\n            _8384 = k - _8366;\n        }\n        else\n        {\n            _8384 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8366 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8430 = 2 * _8384;\n            int param_4 = _8430 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8430 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8430 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8467 = bvec4(_8381);\n        vec4 param_16 = vec4(_8467.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8467.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8467.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8467.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8478 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8381)\n        {\n            vec2 _12468 = sum;\n            _12468.y = _12468.y + _8478;\n            sum = _12468;\n        }\n        else\n        {\n            vec2 _12471 = sum;\n            _12471.x = _12471.x + _8478;\n            sum = _12471;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8502 = fa_light_base(param);\n    int param_1 = _8502;\n    int param_2 = _8502 + 1;\n    int param_3 = _8502 + 2;\n    int param_4 = _8502 + 4;\n    vec4 _8524 = fa_light_texel(param_4);\n    int param_5 = _8502 + 5;\n    vec4 _8529 = fa_light_texel(param_5);\n    int param_6 = _8502 + 6;\n    vec4 _8534 = fa_light_texel(param_6);\n    float _8535 = _8534.w;\n    vec3 _8540 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8542 = _8535 < 1.5;\n    bool _8549;\n    if (_8542)\n    {\n        _8549 = dot(normalize(fa_light_texel(param_3).xyz), _8540) >= 0.0;\n    }\n    else\n    {\n        _8549 = _8542;\n    }\n    if (_8549)\n    {\n        return vec3(0.0);\n    }\n    bool _8558 = (_8535 > 0.5) && _8542;\n    float _8562 = _8558 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8565 = _8524.xyz;\n    float _8567 = _8524.w;\n    vec3 _8573 = _8529.xyz;\n    float _8575 = _8529.w;\n    vec3 up = _8573 * (_8575 * _8562);\n    float _8581;\n    if (_8558)\n    {\n        _8581 = (3.1415927410125732421875 * _8567) * _8567;\n    }\n    else\n    {\n        _8581 = (4.0 * _8567) * _8575;\n    }\n    if (_8535 > 1.5)\n    {\n        vec3 _8607 = cross(_8565, -_8540);\n        vec3 perp = _8607;\n        float _8611 = dot(_8607, _8607);\n        vec3 _8614;\n        if (_8611 > 1.0000000133514319600180897396058e-10)\n        {\n            _8614 = perp * inversesqrt(_8611);\n        }\n        else\n        {\n            _8614 = _8573;\n        }\n        perp = _8614;\n        up = _8614 * _8575;\n    }\n    float _8635 = max(_8581, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8645 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8645;\n    vec3 param_10 = n;\n    vec3 param_11 = _8540;\n    vec3 param_12 = _8645;\n    vec3 param_13 = n;\n    vec3 param_14 = _8565 * (_8567 * _8562);\n    vec3 param_15 = _8645;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8676 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8676;\n    vec2 param_21 = _8676 + vec2(64.0, 0.0);\n    vec4 _8686 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8535;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8698 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8698.x) + (((f0 * _8686.x) + ((vec3(f90) - f0) * _8686.y)) * _8698.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8540, _8540)) + _8635) / _8635) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6413 = 1.0 / alpha;\n    return ((2.0 + _6413) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6413)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6448 = max(dot(L.nc, l), 0.0);\n    float _6454 = max(dot(L.nc, h), 0.0);\n    float _6463 = ((_6454 * _6454) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6463) * _6463)) * (0.5 / max(mix((2.0 * _6448) * L.coat_ndv, _6448 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6448)) * _6448;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8735;\n    if (L.sheen_on)\n    {\n        _8735 = L.sheen_scale;\n    }\n    else\n    {\n        _8735 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8735);\n    vec3 _8748 = normalize(l + v);\n    int param = li;\n    vec3 _8759 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8768 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8748), 0.0);\n        float param_3 = _8768;\n        float param_4 = ndv;\n        result += ((L.sheen * _8759) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8768)) * _8768) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8748;\n        float param_8 = max(dot(v, _8748), 0.0);\n        result += (_8759 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6316 = tdh / at;\n    float _6320 = bdh / ab;\n    float _6332 = ((_6316 * _6316) + (_6320 * _6320)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6332) * _6332);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6516 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6520 = max(_6516 * 0.25, 1.0);\n    float _6542 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6546 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6542) * pow(sqrt(max(1.0 - (_6542 * _6542), 0.0)), _6516)) * (_6516 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6546) * pow(sqrt(max(1.0 - (_6546 * _6546), 0.0)), _6520)) * (_6520 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6593 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6606 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6672 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6672) * _6672);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6606 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6593);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6606;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6606 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6593, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6593));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5580 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5583 = _5580.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5583 * _5583, exp2((-9.27999973297119140625) * ndv)) * _5583) + _5580.y)) + _5580.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5013 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5020 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5027 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5033 = dot(bx.xyz, d);\n    float _5037 = dot(by.xyz, d);\n    float _5041 = dot(bz.xyz, d);\n    float _5047;\n    if (_5033 > 9.9999999747524270787835121154785e-07)\n    {\n        _5047 = (1.0 - _5013) / _5033;\n    }\n    else\n    {\n        float _5061;\n        if (_5033 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5061 = ((-1.0) - _5013) / _5033;\n        }\n        else\n        {\n            _5061 = 1000000015047466219876688855040.0;\n        }\n        _5047 = _5061;\n    }\n    float tx = _5047;\n    float _5078;\n    if (_5037 > 9.9999999747524270787835121154785e-07)\n    {\n        _5078 = (1.0 - _5020) / _5037;\n    }\n    else\n    {\n        float _5091;\n        if (_5037 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5091 = ((-1.0) - _5020) / _5037;\n        }\n        else\n        {\n            _5091 = 1000000015047466219876688855040.0;\n        }\n        _5078 = _5091;\n    }\n    float ty = _5078;\n    float _5107;\n    if (_5041 > 9.9999999747524270787835121154785e-07)\n    {\n        _5107 = (1.0 - _5027) / _5041;\n    }\n    else\n    {\n        float _5120;\n        if (_5041 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5120 = ((-1.0) - _5027) / _5041;\n        }\n        else\n        {\n            _5120 = 1000000015047466219876688855040.0;\n        }\n        _5107 = _5120;\n    }\n    float _5132 = tx;\n    float _5135 = (_5132 > 0.0) ? _5132 : 1000000015047466219876688855040.0;\n    tx = _5135;\n    float _5136 = ty;\n    float _5139 = (_5136 > 0.0) ? _5136 : 1000000015047466219876688855040.0;\n    ty = _5139;\n    float _5149 = min(_5135, min(_5139, (_5107 > 0.0) ? _5107 : 1000000015047466219876688855040.0));\n    if (_5149 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5165 = (fa_world_pos + (d * _5149)) - posw.xyz;\n    vec3 _5170;\n    if (dot(_5165, _5165) > 1.0000000133514319600180897396058e-10)\n    {\n        _5170 = normalize(_5165);\n    }\n    else\n    {\n        _5170 = d;\n    }\n    return _5170;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4846;\n    if (lv == 0)\n    {\n        _4846 = 0.0;\n    }\n    else\n    {\n        _4846 = res + 2.0;\n    }\n    float _4856;\n    if (lv == 0)\n    {\n        _4856 = 0.0;\n    }\n    else\n    {\n        _4856 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4846, _4856)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4902;\n    if (res > 64.5)\n    {\n        _4902 = 5.0;\n    }\n    else\n    {\n        _4902 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4917 = clamp(rough, 0.0, 1.0) * (_4902 - 1.0);\n    int _4924 = int(min(floor(_4917), _4902 - 2.0));\n    float _4929 = _4917 - float(_4924);\n    vec3 param = d;\n    vec2 _4933 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4924;\n    vec2 param_4 = _4933;\n    vec3 _4943 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4929 < 0.00200000009499490261077880859375)\n    {\n        return _4943;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4924 + 1;\n    vec2 param_8 = _4933;\n    return mix(_4943, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4929));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5196 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5200 = _5196 > 0.0005000000237487256526947021484375;\n    bool _5207;\n    if (_5200)\n    {\n        _5207 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5207 = _5200;\n    }\n    if (_5207)\n    {\n        float _5213 = rough * rough;\n        float _5242 = 0.60000002384185791015625 * _5213;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5213)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5242, 0.0500000007450580596923828125 + _5242, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5213 * 0.60000002384185791015625)) * _5196;\n    }\n    vec4 _5306;\n    vec4 _5327;\n    vec4 _5341;\n    vec4 _5355;\n    vec4 _5369;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5196;\n        bool _5296;\n        if (_5200)\n        {\n            _5296 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5296 = _5200;\n        }\n        bool run = _5296;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5306 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5306 = fa_mesh_fs_params[47];\n            }\n            origin = _5306.xy;\n            res = _5306.z;\n            wgt = _5306.w;\n            run = _5306.w > 0.0;\n            if (t == 1)\n            {\n                _5327 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5327 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5341 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5341 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5355 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5355 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5369 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5369 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5327;\n                vec4 param_2 = _5341;\n                vec4 param_3 = _5355;\n                vec4 param_4 = _5369;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6136 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6136, _6136) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6136), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6164;\n            if (L.aniso >= 0.0)\n            {\n                _6164 = L.b;\n            }\n            else\n            {\n                _6164 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6164, v), _6164), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6195 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6195.x) + (vec3(L.f90) * _6195.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6265 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6265.x) + _6265.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7133 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7137 = fa_xm_origin(param_1);\n    vec2 _7143 = (uv * _7133) - vec2(0.5);\n    vec2 _7146 = fract(_7143);\n    vec2 _7149 = floor(_7143);\n    vec2 param_2 = _7133;\n    vec2 param_3 = _7137;\n    vec2 param_4 = _7149;\n    vec2 param_5 = _7133;\n    vec2 param_6 = _7137;\n    vec2 param_7 = _7149 + vec2(1.0, 0.0);\n    vec2 param_8 = _7133;\n    vec2 param_9 = _7137;\n    vec2 param_10 = _7149 + vec2(0.0, 1.0);\n    vec2 param_11 = _7133;\n    vec2 param_12 = _7137;\n    vec2 param_13 = _7149 + vec2(1.0);\n    vec3 _7191 = vec3(_7146.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7191), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7191), vec3(_7146.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _7210 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _7214 = clamp(lod, 0.0, _7210);\n    int _7218 = int(floor(_7214));\n    int param = _7218;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _7228 = float(_7218);\n    float _7229 = _7214 - _7228;\n    bool _7231 = _7229 > 0.001000000047497451305389404296875;\n    bool _7238;\n    if (_7231)\n    {\n        _7238 = _7228 < _7210;\n    }\n    else\n    {\n        _7238 = _7231;\n    }\n    if (_7238)\n    {\n        int param_2 = _7218 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_7229));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7264 = fa_env_brdf(param, param_1);\n    vec3 _7288 = ((vec3(1.0) - clamp((f0 * _7264.x) + (vec3(f90) * _7264.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7288;\n    float _7294 = max(s.thickness, 0.0);\n    bool _7299 = _7294 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7299)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7294);\n    }\n    bool _7324 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7330;\n    if (_7324)\n    {\n        _7330 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7330 = _7324;\n    }\n    bool _7337;\n    if (!_7330)\n    {\n        _7337 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7337 = _7330;\n    }\n    if (_7337)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7352 = vec4(fa_world_pos, 1.0);\n    float _7357 = dot(fa_mesh_fs_params[28], _7352);\n    vec2 uv0 = vec2(0.5);\n    if (_7357 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7375 = vec2(dot(fa_mesh_fs_params[26], _7352), dot(fa_mesh_fs_params[27], _7352)) / vec2(_7357);\n        float _7383;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7383 = (_7375.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7383 = 0.5 - (_7375.y * 0.5);\n        }\n        uv0 = vec2((_7375.x * 0.5) + 0.5, _7383);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7404 = fa_xm_size(param_2);\n        vec2 _7412 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7404);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7412), 0).w > 0.5)\n        {\n            int _7432 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7455 = abs(dx) > _7432;\n                    bool _7463;\n                    if (!_7455)\n                    {\n                        _7463 = abs(dy) > _7432;\n                    }\n                    else\n                    {\n                        _7463 = _7455;\n                    }\n                    if (_7463)\n                    {\n                        continue;\n                    }\n                    vec4 _7484 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7412 + vec2(float(dx), float(dy)), vec2(0.0), _7404 - vec2(1.0))), 0);\n                    if (_7484.w > 0.5)\n                    {\n                        acc += _7484.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7288 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7299)\n    {\n        vec4 _7532 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7294), 1.0);\n        float _7537 = dot(fa_mesh_fs_params[28], _7532);\n        uv = vec2(0.5);\n        if (_7537 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7554 = vec2(dot(fa_mesh_fs_params[26], _7532), dot(fa_mesh_fs_params[27], _7532)) / vec2(_7537);\n            float _7562;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7562 = (_7554.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7562 = 0.5 - (_7554.y * 0.5);\n            }\n            uv = vec2((_7554.x * 0.5) + 0.5, _7562);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _3996 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _3999;\n            if (_3996 == 0)\n            {\n                _3999 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4007;\n                if (_3996 == 1)\n                {\n                    _4007 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4015;\n                    if (_3996 == 2)\n                    {\n                        _4015 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4023;\n                        if (_3996 == 3)\n                        {\n                            _4023 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4033 = bvec3(_3996 == 4);\n                            _4023 = vec3(_4033.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4033.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4033.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4015 = _4023;\n                    }\n                    _4007 = _4015;\n                }\n                _3999 = _4007;\n            }\n            paint = mix(_3999, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4055 = int(fa_shadows[25].x + 0.5);\n    float _4065 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4068 = _4055 > 0;\n    bool _4077;\n    if (_4068)\n    {\n        int param = _4055 - 1;\n        _4077 = _4065 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4077 = _4068;\n    }\n    if (_4077)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4081 = _4055 > 1;\n        bool _4088;\n        if (_4081)\n        {\n            _4088 = _4065 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4088 = _4081;\n        }\n        if (_4088)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4092 = _4055 > 2;\n        bool _4099;\n        if (_4092)\n        {\n            _4099 = _4065 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4099 = _4092;\n        }\n        if (_4099)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4103 = _4055 > 3;\n        bool _4110;\n        if (_4103)\n        {\n            _4110 = _4065 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4110 = _4103;\n        }\n        if (_4110)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8891 = ivec2(frag) & ivec2(3);\n    int _8894 = _8891.x;\n    int _8897 = _8891.y;\n    int _8898 = _8897 & 1;\n    int _8911 = _8897 >> 1;\n    return (float((4 * ((2 * ((_8894 & 1) ^ _8898)) + _8898)) + ((2 * ((_8894 >> 1) ^ _8911)) + _8911)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8934 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8934)\n    {\n        vec3 param = c;\n        vec3 _8939 = fa_linear_to_srgb(param);\n        c = _8939;\n    }\n    float _8944 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8949;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8959;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8959 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8959 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8959, 0.0);\n        _8949 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8949 = 0.5;\n    }\n    c = floor((c * _8944) + vec3(_8949)) / vec3(_8944);\n    if (_8934)\n    {\n        vec3 param_2 = c;\n        vec3 _8989 = fa_srgb_to_linear(param_2);\n        c = _8989;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11699 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11699 = -_11699;\n    }\n    vec2 param = fa_uv;\n    vec2 _10804 = fa_retro_uv(param);\n    vec4 _11702 = fa_vertex_color;\n    bool _10813 = fa_vertex_color.w < (-0.5);\n    if (_10813)\n    {\n        _11702 = vec4(1.0);\n    }\n    bool _10821 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10829;\n    if (_10821)\n    {\n        _10829 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10829 = _10821;\n    }\n    vec4 _10830;\n    if (_10829)\n    {\n        _10830 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10830 = fa_mesh_fs_params[0];\n    }\n    vec3 _10842 = normalize(_10830.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11699, fa_world_tangent, _10804, _11702, _10842, gl_FrontFacing);\n    Surface _10850 = fa_standard_surface(param_2);\n    vec3 _11730 = _10850.albedo;\n    float _11731 = _10850.alpha;\n    vec3 _11732 = _10850.normal;\n    float _11733 = _10850.metallic;\n    float _11734 = _10850.roughness;\n    float _11735 = _10850.occlusion;\n    vec3 _11736 = _10850.emission;\n    float _11737 = _10850.clearcoat;\n    float _11738 = _10850.clearcoat_roughness;\n    vec3 _11739 = _10850.sheen_color;\n    float _11740 = _10850.sheen_roughness;\n    float _11741 = _10850.anisotropy;\n    float _11742 = _10850.anisotropy_rotation;\n    float _11743 = _10850.specular;\n    float _11744 = _10850.ior;\n    vec3 _11745 = _10850.specular_color;\n    float _11746 = _10850.transmission;\n    float _11747 = _10850.thickness;\n    vec3 _11748 = _10850.attenuation_color;\n    float _11749 = _10850.attenuation_distance;\n    float _11750 = _10850.hair;\n    float _11751 = _10850.hair_shift;\n    float _11752 = _10850.hair_secondary_shift;\n    vec3 _11753 = _10850.hair_secondary_color;\n    float _11754 = _10850.hair_wrap;\n    vec2 _11755 = _10850.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11699, fa_world_tangent, _10804, _11702, _10842, gl_FrontFacing);\n    Surface param_4 = _10850;\n    surface(param_3, param_4);\n    _11730 = param_4.albedo;\n    _11731 = param_4.alpha;\n    _11732 = param_4.normal;\n    _11733 = param_4.metallic;\n    _11734 = param_4.roughness;\n    _11735 = param_4.occlusion;\n    _11736 = param_4.emission;\n    _11737 = param_4.clearcoat;\n    _11738 = param_4.clearcoat_roughness;\n    _11739 = param_4.sheen_color;\n    _11740 = param_4.sheen_roughness;\n    _11741 = param_4.anisotropy;\n    _11742 = param_4.anisotropy_rotation;\n    _11743 = param_4.specular;\n    _11744 = param_4.ior;\n    _11745 = param_4.specular_color;\n    _11746 = param_4.transmission;\n    _11747 = param_4.thickness;\n    _11748 = param_4.attenuation_color;\n    _11749 = param_4.attenuation_distance;\n    _11750 = param_4.hair;\n    _11751 = param_4.hair_shift;\n    _11752 = param_4.hair_secondary_shift;\n    _11753 = param_4.hair_secondary_color;\n    _11754 = param_4.hair_wrap;\n    _11755 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11699;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11730 = param_7;\n    _11732 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11730, _11731, _11732, _11733, _11734, _11735, _11736, _11737, _11738, _11739, _11740, _11741, _11742, _11743, _11744, _11745, _11746, _11747, _11748, _11749, _11750, _11751, _11752, _11753, _11754, _11755);\n        vec3 param_10 = _11699;\n        fa_apply_weather(param_9, param_10);\n        _11730 = param_9.albedo;\n        _11731 = param_9.alpha;\n        _11732 = param_9.normal;\n        _11733 = param_9.metallic;\n        _11734 = param_9.roughness;\n        _11735 = param_9.occlusion;\n        _11736 = param_9.emission;\n        _11737 = param_9.clearcoat;\n        _11738 = param_9.clearcoat_roughness;\n        _11739 = param_9.sheen_color;\n        _11740 = param_9.sheen_roughness;\n        _11741 = param_9.anisotropy;\n        _11742 = param_9.anisotropy_rotation;\n        _11743 = param_9.specular;\n        _11744 = param_9.ior;\n        _11745 = param_9.specular_color;\n        _11746 = param_9.transmission;\n        _11747 = param_9.thickness;\n        _11748 = param_9.attenuation_color;\n        _11749 = param_9.attenuation_distance;\n        _11750 = param_9.hair;\n        _11751 = param_9.hair_shift;\n        _11752 = param_9.hair_secondary_shift;\n        _11753 = param_9.hair_secondary_color;\n        _11754 = param_9.hair_wrap;\n        _11755 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (_10813)\n    {\n        vec3 _10894;\n        if (fa_mesh_fs_params[54].z > 0.5)\n        {\n            vec3 param_11 = fa_vertex_color.xyz;\n            vec3 _10900 = fa_srgb_to_linear(param_11);\n            _10894 = _10900;\n        }\n        else\n        {\n            _10894 = fa_vertex_color.xyz;\n        }\n        result = _10894;\n    }\n    else\n    {\n        if (fa_mesh_fs_params[3].w > 0.5)\n        {\n            result = _11730;\n        }\n        else\n        {\n            vec3 _10920 = normalize(_11732);\n            float _10927 = clamp(_11733, 0.0, 1.0);\n            float _10931 = clamp(_11734, 0.0500000007450580596923828125, 1.0);\n            float _10935 = _10931 * _10931;\n            float _10939 = _10935 * _10935;\n            float _10944 = max(dot(_10920, _10842), 9.9999997473787516355514526367188e-05);\n            float _10950 = 1.0 - _10927;\n            float _10951 = clamp(_11746, 0.0, 1.0) * _10950;\n            vec3 _10960 = (_11730 * _10950) * (1.0 - _10951);\n            vec3 _10967 = mix(vec3(0.039999999105930328369140625), _11730, vec3(_10927));\n            vec3 f0 = _10967;\n            SurfaceInput param_12 = SurfaceInput(fa_world_pos, _11699, fa_world_tangent, _10804, _11702, _10842, gl_FrontFacing);\n            Surface param_13 = Surface(_11730, _11731, _11732, _11733, _11734, _11735, _11736, _11737, _11738, _11739, _11740, _11741, _11742, _11743, _11744, _11745, _11746, _11747, _11748, _11749, _11750, _11751, _11752, _11753, _11754, _11755);\n            vec3 param_14 = _10920;\n            vec3 param_15 = _10842;\n            float param_16 = _10927;\n            float param_17 = _10931;\n            vec3 param_18 = _10967;\n            FaLayers _10983 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            vec3 param_19 = _10920;\n            vec3 lit = (fa_indirect_diffuse(param_19) * _10960) * _11735;\n            if (_10983.on)\n            {\n                lit *= _10983.base_scale;\n            }\n            int _11005 = fa_cl_ndir + fa_cl_local;\n            float _11093;\n            for (int ln = 0; ln < _11005; ln++)\n            {\n                int param_20 = ln;\n                int _11018 = fa_cl_light(param_20);\n                int param_21 = _11018;\n                if (fa_baked_keep(param_21) <= 0.0)\n                {\n                    continue;\n                }\n                vec3 sgn = _11699;\n                bool _11031 = fa_mesh_fs_params[58].x > 0.0;\n                bool _11038;\n                if (_11031)\n                {\n                    int param_22 = _11018;\n                    _11038 = fa_light_type(param_22) < 2.5;\n                }\n                else\n                {\n                    _11038 = _11031;\n                }\n                if (_11038)\n                {\n                    int param_23 = _11018;\n                    vec3 param_24 = fa_world_pos;\n                    vec3 param_25 = _11699;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n                }\n                int param_26 = _11018;\n                vec3 param_27 = fa_world_pos;\n                vec3 param_28 = sgn;\n                LightSample _11057 = fa_light_shadowed(param_26, param_27, param_28);\n                float _11064 = dot(_10920, _11057.direction);\n                float _11065 = max(_11064, 0.0);\n                float _11071 = _11057.attenuation * _11057.shadow;\n                vec3 _11076 = normalize(_11057.direction + _10842);\n                float _11081 = max(dot(_10920, _11076), 0.0);\n                float _11086 = max(dot(_10842, _11076), 0.0);\n                if (fa_light_is_area)\n                {\n                    if (_10983.on)\n                    {\n                        _11093 = _10983.f90;\n                    }\n                    else\n                    {\n                        _11093 = 1.0;\n                    }\n                    int param_29 = _11018;\n                    vec3 param_30 = fa_world_pos;\n                    vec3 param_31 = _10920;\n                    vec3 param_32 = _10842;\n                    vec3 param_33 = _10960;\n                    vec3 param_34 = f0;\n                    float param_35 = _11093;\n                    float param_36 = _10931;\n                    float param_37 = _10944;\n                    float param_38 = _11071;\n                    vec3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                    if (_10983.on)\n                    {\n                        FaLayers param_39 = _10983;\n                        vec3 param_40 = area;\n                        int param_41 = _11018;\n                        vec3 param_42 = _10920;\n                        vec3 param_43 = _10842;\n                        vec3 param_44 = _11057.direction;\n                        float param_45 = _10944;\n                        float param_46 = _11071;\n                        area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                    }\n                    lit += area;\n                }\n                else\n                {\n                    if (_10983.on)\n                    {\n                        FaLayers param_47 = _10983;\n                        vec3 param_48 = _10960;\n                        vec3 param_49 = f0;\n                        vec3 param_50 = _10920;\n                        vec3 param_51 = _10842;\n                        vec3 param_52 = _11057.direction;\n                        vec3 param_53 = _11076;\n                        float param_54 = _11065;\n                        float param_55 = _10944;\n                        float param_56 = _11081;\n                        float param_57 = _11086;\n                        float param_58 = _10935;\n                        float param_59 = _10939;\n                        int param_60 = _11018;\n                        lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _11071));\n                    }\n                    else\n                    {\n                        float _11195 = ((_11081 * _11081) * (_10939 - 1.0)) + 1.0;\n                        int param_61 = _11018;\n                        lit += (((_10960 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11086, 5.0))) * (((_10939 / ((3.1415927410125732421875 * _11195) * _11195)) * (0.5 / max(mix((2.0 * _11065) * _10944, _11065 + _10944, _10935), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11065))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_11065 * _11071));\n                    }\n                }\n                if (_11031 && (!fa_light_is_area))\n                {\n                    float _11263 = clamp(-_11064, 0.0, 1.0);\n                    if (_11263 > 0.0)\n                    {\n                        int param_62 = _11018;\n                        lit += (((_10960 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_11071 * _11263) * pow(clamp(dot(_10842, -_11057.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                    }\n                }\n            }\n            FaLayers param_63 = _10983;\n            vec3 param_64 = _10920;\n            vec3 param_65 = _10842;\n            vec3 param_66 = f0;\n            float param_67 = _10931;\n            float param_68 = _11735;\n            lit += fa_layers_ibl(param_63, param_64, param_65, param_66, param_67, param_68);\n            if (_10951 > 0.0)\n            {\n                float _11324;\n                if (_10983.on)\n                {\n                    _11324 = _10983.f90;\n                }\n                else\n                {\n                    _11324 = 1.0;\n                }\n                float _11332;\n                if (_10983.on)\n                {\n                    _11332 = _10983.base_scale;\n                }\n                else\n                {\n                    _11332 = 1.0;\n                }\n                Surface param_69 = Surface(_11730, _11731, _11732, _11733, _11734, _11735, _11736, _11737, _11738, _11739, _11740, _11741, _11742, _11743, _11744, _11745, _11746, _11747, _11748, _11749, _11750, _11751, _11752, _11753, _11754, _11755);\n                vec3 param_70 = _10920;\n                vec3 param_71 = _10842;\n                float param_72 = _10931;\n                vec3 param_73 = f0;\n                float param_74 = _11324;\n                float param_75 = _11332;\n                float param_76 = _10951;\n                float param_77 = fa_tr_blend;\n                vec3 _11356 = fa_transmitted(param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, param_77);\n                fa_tr_blend = param_77;\n                lit += _11356;\n            }\n            result = lit;\n        }\n    }\n    if (!_10813)\n    {\n        result += _11736;\n    }\n    vec3 param_78 = result;\n    vec3 param_79 = fa_world_pos;\n    result = fa_shadow_debug(param_78, param_79);\n    bool _11377 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11384;\n    if (!_11377)\n    {\n        _11384 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11384 = _11377;\n    }\n    if (_11384)\n    {\n        bool _11400;\n        if (_10821)\n        {\n            _11400 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11400 = _10821;\n        }\n        vec4 _11401;\n        if (_11400)\n        {\n            _11401 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11401 = fa_mesh_fs_params[0];\n        }\n        vec3 _11411 = fa_world_pos - _11401.xyz;\n        float _11417 = dot(_11411, fa_mesh_fs_params[9].xyz);\n        bool _11421 = fa_mesh_fs_params[9].w > 0.5;\n        float _11422;\n        if (_11421)\n        {\n            _11422 = _11417;\n        }\n        else\n        {\n            _11422 = length(_11411);\n        }\n        float _11434 = _11422 - fa_mesh_fs_params[8].x;\n        if (_11434 > 0.0)\n        {\n            float _11443 = fa_mesh_fs_params[7].w * _11434;\n            float tau = _11443 * _11443;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11459;\n                if (_11421)\n                {\n                    _11459 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11417);\n                }\n                else\n                {\n                    bool _11479;\n                    if (_10821)\n                    {\n                        _11479 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11479 = _10821;\n                    }\n                    vec4 _11480;\n                    if (_11479)\n                    {\n                        _11480 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11480 = fa_mesh_fs_params[0];\n                    }\n                    _11459 = _11480.y;\n                }\n                float _11499 = mix(_11459, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11422, 0.0, 1.0));\n                float _11503 = fa_world_pos.y - _11499;\n                float _11508 = _11499 - fa_mesh_fs_params[8].z;\n                float _11513 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11516 = _11508 <= 0.0;\n                bool _11517 = !_11516;\n                bool _11523;\n                if (_11517)\n                {\n                    _11523 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11523 = _11516;\n                }\n                float _11524;\n                if (_11523)\n                {\n                    _11524 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11524 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11508, 80.0));\n                }\n                bool _11551;\n                if (_11517)\n                {\n                    _11551 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11551 = _11516;\n                }\n                float _11552;\n                if (_11551)\n                {\n                    _11552 = fa_mesh_fs_params[8].y * _11508;\n                }\n                else\n                {\n                    _11552 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11508, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11577 = _11513 <= 0.0;\n                bool _11584;\n                if (!_11577)\n                {\n                    _11584 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11584 = _11577;\n                }\n                float _11585;\n                if (_11584)\n                {\n                    _11585 = fa_mesh_fs_params[8].y * _11513;\n                }\n                else\n                {\n                    _11585 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11513, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11612;\n                if (abs(_11503) < 0.001000000047497451305389404296875)\n                {\n                    _11612 = _11524;\n                }\n                else\n                {\n                    _11612 = (_11585 - _11552) / _11503;\n                }\n                tau += (_11434 * max(_11612, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11422 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11665 = 1.0 - fa_tr_blend;\n        result /= vec3(_11665);\n        _11731 *= _11665;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_80 = result;\n        vec3 _11682 = fa_retro_depth(param_80);\n        result = _11682;\n    }\n    fa_frag_color = vec4(result, _11731);\n}\n\n",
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
            "inst_name": "_64",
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
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_274",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_735",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2432",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
                "offset": 0,
                "glsl_name": "fa_shadows"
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _450 = int(fa_skin[0].y);\n    return (_450 == (-2)) ? fa_anim_header : _450;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _460 = fa_morph_header();\n    if (_460 < 0)\n    {\n        return;\n    }\n    int param = _460;\n    vec4 _469 = fa_pal_texel(param);\n    int _475 = min(int(_469.x), 64);\n    int _479 = int(_469.y);\n    int _484 = max(int(_469.z), 1);\n    int _488 = int(_469.w);\n    int _491 = _488 & 1;\n    int _492 = 1 + _491;\n    int _496 = _492 + ((_488 >> 1) & 1);\n    if (gl_VertexID >= _479)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _536;\n    for (int i = 0; i < _475; i++)\n    {\n        int param_1 = (_460 + 1) + (i >> 1);\n        vec4 _531 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _536 = _531.xy;\n        }\n        else\n        {\n            _536 = _531.zw;\n        }\n        int _554 = ((int(_536.x) * _479) + gl_VertexID) * _496;\n        int param_2 = _554;\n        int param_3 = _484;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _536.y);\n        if (shading)\n        {\n            if (_491 != 0)\n            {\n                int param_4 = _554 + 1;\n                int param_5 = _484;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _536.y);\n            }\n            if ((_488 & 2) != 0)\n            {\n                int param_6 = _554 + _492;\n                int param_7 = _484;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _536.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _613 = tangent;\n    vec3 _615 = _613.xyz + dt;\n    tangent.x = _615.x;\n    tangent.y = _615.y;\n    tangent.z = _615.z;\n    bool _629;\n    if (shading)\n    {\n        _629 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _629 = shading;\n    }\n    if (_629)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_488 & 2) != 0)\n        {\n            vec4 _645 = tangent;\n            vec4 _647 = tangent;\n            vec4 _652 = tangent;\n            vec3 _654 = _652.xyz * inversesqrt(max(dot(_645.xyz, _647.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _654.x;\n            tangent.y = _654.y;\n            tangent.z = _654.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _225 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _225) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_225 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _323 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _327 = length(v.world_normal);\n    if ((_323 <= 0.0) || (_327 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _353 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_327), 0.0);\n    vec2 _365 = (_353.xy * clip.w) - (clip.xy * _353.w);\n    float _370 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _365.x = _365.x * _370;\n    float _378 = length(_365);\n    if (_378 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _392 = ((_365 / vec2(_378)) * _323) * 2.0;\n        _392.x = _392.x / _370;\n        float _400 = clip.w;\n        vec4 _402 = clip;\n        vec2 _404 = _402.xy + (_392 * _400);\n        clip.x = _404.x;\n        clip.y = _404.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _104 = fa_mesh_vs_params[11].x > 0.0;\n    bool _111;\n    if (_104)\n    {\n        _111 = p.w > 0.0;\n    }\n    else\n    {\n        _111 = _104;\n    }\n    if (_111)\n    {\n        vec2 _125 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        vec2 _141 = (floor(((_126.xy / vec2(_129)) * _125) + vec2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _153;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _686 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _868 = _686.world_pos;\n    fa_world_pos = _868;\n    fa_world_normal = _686.world_normal;\n    fa_world_tangent = _686.world_tangent;\n    fa_vertex_color = _686.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_868, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _686;\n        vec4 param_7 = clip;\n        vec3 param_8 = _868;\n        vec4 _728 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _728;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _739 = fa_retro_snap(param_9);\n    clip = _739;\n    vec2 param_10 = _686.uv;\n    vec4 param_11 = _739;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_96",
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
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_304",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_447",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_735",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2432",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
                "offset": 0,
                "glsl_name": "fa_shadows"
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "stage": "vertex",
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _165 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_165 >> 16) & 255), float((_165 >> 8) & 255), float(_165 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _424 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _424) & 65535u);\n    return float((weights[i >> 1] >> _424) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _471 = int(fa_skin[1].x);\n    if (_471 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _488 = uintBitsToFloat(weights[i]);\n            int _501 = base + ((int(joints[i]) + ((_488 < 0.0) ? 256 : 0)) * 3);\n            float _504 = abs(_488);\n            int param = _501;\n            r0 += (fa_pal_texel(param) * _504);\n            int param_1 = _501 + 1;\n            r1 += (fa_pal_texel(param_1) * _504);\n            int param_2 = _501 + 2;\n            r2 += (fa_pal_texel(param_2) * _504);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _471)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _555 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_555 == 0.0)\n            {\n                break;\n            }\n            int _566 = base + (param_6 * 3);\n            total += _555;\n            int param_7 = _566;\n            r0 += (fa_pal_texel(param_7) * _555);\n            int param_8 = _566 + 1;\n            r1 += (fa_pal_texel(param_8) * _555);\n            int param_9 = _566 + 2;\n            r2 += (fa_pal_texel(param_9) * _555);\n        }\n        if ((_471 < 8) && (total > 0.0))\n        {\n            vec4 _604 = vec4(total);\n            r0 /= _604;\n            r1 /= _604;\n            r2 /= _604;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _214 = cross(model[1].xyz, model[2].xyz);\n    float _218 = (dot(model[0].xyz, _214) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_214 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _218, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _218), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _312 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _316 = length(v.world_normal);\n    if ((_312 <= 0.0) || (_316 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _342 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_316), 0.0);\n    vec2 _354 = (_342.xy * clip.w) - (clip.xy * _342.w);\n    float _359 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _354.x = _354.x * _359;\n    float _367 = length(_354);\n    if (_367 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _381 = ((_354 / vec2(_367)) * _312) * 2.0;\n        _381.x = _381.x / _359;\n        float _389 = clip.w;\n        vec4 _391 = clip;\n        vec2 _393 = _391.xy + (_381 * _389);\n        clip.x = _393.x;\n        clip.y = _393.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        vec2 _114 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        vec2 _130 = (floor(((_115.xy / vec2(_118)) * _114) + vec2(0.5)) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _142;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _678 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _855 = _678.world_pos;\n    fa_world_pos = _855;\n    fa_world_normal = _678.world_normal;\n    fa_world_tangent = _678.world_tangent;\n    fa_vertex_color = _678.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_855, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _678;\n        vec4 param_7 = clip;\n        vec3 param_8 = _855;\n        vec4 _720 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _720;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _731 = fa_retro_snap(param_9);\n    clip = _731;\n    vec2 param_10 = _678.uv;\n    vec4 param_11 = _731;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _813 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _813;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_86",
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
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_293",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_458",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_735",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2432",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
                "offset": 0,
                "glsl_name": "fa_shadows"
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _709 = int(fa_skin[0].y);\n    return (_709 == (-2)) ? fa_anim_header : _709;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _719 = fa_morph_header();\n    if (_719 < 0)\n    {\n        return;\n    }\n    int param = _719;\n    vec4 _728 = fa_pal_texel(param);\n    int _734 = min(int(_728.x), 64);\n    int _738 = int(_728.y);\n    int _743 = max(int(_728.z), 1);\n    int _747 = int(_728.w);\n    int _750 = _747 & 1;\n    int _751 = 1 + _750;\n    int _755 = _751 + ((_747 >> 1) & 1);\n    if (gl_VertexID >= _738)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _795;\n    for (int i = 0; i < _734; i++)\n    {\n        int param_1 = (_719 + 1) + (i >> 1);\n        vec4 _790 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _795 = _790.xy;\n        }\n        else\n        {\n            _795 = _790.zw;\n        }\n        int _813 = ((int(_795.x) * _738) + gl_VertexID) * _755;\n        int param_2 = _813;\n        int param_3 = _743;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _795.y);\n        if (shading)\n        {\n            if (_750 != 0)\n            {\n                int param_4 = _813 + 1;\n                int param_5 = _743;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _795.y);\n            }\n            if ((_747 & 2) != 0)\n            {\n                int param_6 = _813 + _751;\n                int param_7 = _743;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _795.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _872 = tangent;\n    vec3 _874 = _872.xyz + dt;\n    tangent.x = _874.x;\n    tangent.y = _874.y;\n    tangent.z = _874.z;\n    bool _888;\n    if (shading)\n    {\n        _888 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _888 = shading;\n    }\n    if (_888)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_747 & 2) != 0)\n        {\n            vec4 _904 = tangent;\n            vec4 _906 = tangent;\n            vec4 _911 = tangent;\n            vec3 _913 = _911.xyz * inversesqrt(max(dot(_904.xyz, _906.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _913.x;\n            tangent.y = _913.y;\n            tangent.z = _913.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _450 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _450) & 65535u);\n    return float((weights[i >> 1] >> _450) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _497 = int(fa_skin[1].x);\n    if (_497 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _514 = uintBitsToFloat(weights[i]);\n            int _527 = base + ((int(joints[i]) + ((_514 < 0.0) ? 256 : 0)) * 3);\n            float _530 = abs(_514);\n            int param = _527;\n            r0 += (fa_pal_texel(param) * _530);\n            int param_1 = _527 + 1;\n            r1 += (fa_pal_texel(param_1) * _530);\n            int param_2 = _527 + 2;\n            r2 += (fa_pal_texel(param_2) * _530);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _497)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _581 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_581 == 0.0)\n            {\n                break;\n            }\n            int _592 = base + (param_6 * 3);\n            total += _581;\n            int param_7 = _592;\n            r0 += (fa_pal_texel(param_7) * _581);\n            int param_8 = _592 + 1;\n            r1 += (fa_pal_texel(param_8) * _581);\n            int param_9 = _592 + 2;\n            r2 += (fa_pal_texel(param_9) * _581);\n        }\n        if ((_497 < 8) && (total > 0.0))\n        {\n            vec4 _630 = vec4(total);\n            r0 /= _630;\n            r1 /= _630;\n            r2 /= _630;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _338 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _342 = length(v.world_normal);\n    if ((_338 <= 0.0) || (_342 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _368 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_342), 0.0);\n    vec2 _380 = (_368.xy * clip.w) - (clip.xy * _368.w);\n    float _385 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _380.x = _380.x * _385;\n    float _393 = length(_380);\n    if (_393 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _407 = ((_380 / vec2(_393)) * _338) * 2.0;\n        _407.x = _407.x / _385;\n        float _415 = clip.w;\n        vec4 _417 = clip;\n        vec2 _419 = _417.xy + (_407 * _415);\n        clip.x = _419.x;\n        clip.y = _419.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _945 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1137 = _945.world_pos;\n    fa_world_pos = _1137;\n    fa_world_normal = _945.world_normal;\n    fa_world_tangent = _945.world_tangent;\n    fa_vertex_color = _945.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1137, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _945;\n        vec4 param_7 = clip;\n        vec3 param_8 = _1137;\n        vec4 _987 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _987;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _998 = fa_retro_snap(param_9);\n    clip = _998;\n    vec2 param_10 = _945.uv;\n    vec4 param_11 = _998;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1100 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1100;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_319",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_484",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_735",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2432",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 30,
                "offset": 0,
                "glsl_name": "fa_shadows"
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "stage": "vertex",
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _314 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _318 = length(v.world_normal);\n    if ((_314 <= 0.0) || (_318 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _344 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_318), 0.0);\n    vec2 _356 = (_344.xy * clip.w) - (clip.xy * _344.w);\n    float _361 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _356.x = _356.x * _361;\n    float _369 = length(_356);\n    if (_369 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _383 = ((_356 / vec2(_369)) * _314) * 2.0;\n        _383.x = _383.x / _361;\n        float _391 = clip.w;\n        vec4 _393 = clip;\n        vec2 _395 = _393.xy + (_383 * _391);\n        clip.x = _395.x;\n        clip.y = _395.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _90 = fa_mesh_vs_params[11].x > 0.0;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        vec2 _111 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        vec2 _127 = (floor(((_112.xy / vec2(_115)) * _111) + vec2(0.5)) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _139;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _464;\n    if (has_prev)\n    {\n        _464 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _464 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _479 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _743 = _479.world_pos;\n    mat4 _482 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _489 = vec4(_743, 1.0);\n    fa_world_pos = _743;\n    fa_world_normal = _479.world_normal;\n    fa_world_tangent = _479.world_tangent;\n    fa_vertex_color = _479.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _489;\n    vec3 seen = _743;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _479;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _524 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _524;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _529 = fa_retro_snap(param_9);\n    clip = _529;\n    vec2 param_10 = _479.uv;\n    vec4 param_11 = _529;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_482 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_482[0].x, _482[1].x, _482[2].x);\n    fa_pre_r1 = vec3(_482[0].y, _482[1].y, _482[2].y);\n    fa_pre_r2 = vec3(_482[0].z, _482[1].z, _482[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_464)\n    {\n        vec4 _593 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _489).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_743 + (fa_prev_model() * _593).xyz) - (model * _593).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _205;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _258 = fa_tex_fix(param_2, param_3);\n    vec4 _975 = base_t;\n    _975.x = _258.x;\n    _975.y = _258.y;\n    _975.z = _258.z;\n    base_t = _975;\n    vec4 _274 = (_975 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _918 = i.world_normal;\n    vec2 _941 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_313 * 2.0) - vec3(1.0);\n        bool _321 = fa_mesh_fs_params[57].w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _941 = m.xy;\n        }\n        else\n        {\n            vec3 _337 = m;\n            vec2 _339 = _337.xy * fa_mesh_fs_params[6].x;\n            vec3 _983 = _337;\n            _983.x = _339.x;\n            _983.y = _339.y;\n            m = _983;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _983;\n            _918 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _370 = fa_tex_fix(param_12, param_13);\n    vec4 _986 = mrt;\n    _986.x = _370.x;\n    _986.y = _370.y;\n    _986.z = _370.z;\n    mrt = _986;\n    vec4 _402 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _446 = fa_tex_fix(param_20, param_21);\n    float _923 = fa_mesh_fs_params[20].x;\n    float _924 = fa_mesh_fs_params[20].y;\n    float _927 = fa_mesh_fs_params[20].z;\n    float _926 = fa_mesh_fs_params[21].w;\n    float _929 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _923 *= _414.y;\n            _924 *= _414.z;\n            _926 *= _402.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _927 *= mrt.x;\n            _929 *= mrt.w;\n        }\n    }\n    return Surface(_274.xyz, _274.w, _918, clamp(fa_mesh_fs_params[5].x * _370.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_414.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _446), _923, _924, fa_mesh_fs_params[21].xyz, _926, _927, fa_mesh_fs_params[20].w, _929, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _941);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _789 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _789 = -_789;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    bool _624 = fa_mesh_fs_params[65].x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    vec4 _633;\n    if (_632)\n    {\n        _633 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _633 = fa_mesh_fs_params[0];\n    }\n    vec3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _789, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _789, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _661 = normalize(param_3.normal);\n    vec3 _676 = normalize(vec3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    vec2 e = _676.xy / vec2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_82",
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
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_295",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_460",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _476 = int(fa_skin[0].y);\n    return (_476 == (-2)) ? fa_anim_header : _476;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _486 = fa_morph_header();\n    if (_486 < 0)\n    {\n        return;\n    }\n    int param = _486;\n    vec4 _495 = fa_pal_texel(param);\n    int _501 = min(int(_495.x), 64);\n    int _505 = int(_495.y);\n    int _510 = max(int(_495.z), 1);\n    int _514 = int(_495.w);\n    int _517 = _514 & 1;\n    int _518 = 1 + _517;\n    int _522 = _518 + ((_514 >> 1) & 1);\n    if (gl_VertexID >= _505)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _562;\n    for (int i = 0; i < _501; i++)\n    {\n        int param_1 = (_486 + 1) + (i >> 1);\n        vec4 _557 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _562 = _557.xy;\n        }\n        else\n        {\n            _562 = _557.zw;\n        }\n        int _580 = ((int(_562.x) * _505) + gl_VertexID) * _522;\n        int param_2 = _580;\n        int param_3 = _510;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _562.y);\n        if (shading)\n        {\n            if (_517 != 0)\n            {\n                int param_4 = _580 + 1;\n                int param_5 = _510;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _562.y);\n            }\n            if ((_514 & 2) != 0)\n            {\n                int param_6 = _580 + _518;\n                int param_7 = _510;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _562.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _639 = tangent;\n    vec3 _641 = _639.xyz + dt;\n    tangent.x = _641.x;\n    tangent.y = _641.y;\n    tangent.z = _641.z;\n    bool _655;\n    if (shading)\n    {\n        _655 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _655 = shading;\n    }\n    if (_655)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_514 & 2) != 0)\n        {\n            vec4 _671 = tangent;\n            vec4 _673 = tangent;\n            vec4 _678 = tangent;\n            vec3 _680 = _678.xyz * inversesqrt(max(dot(_671.xyz, _673.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _680.x;\n            tangent.y = _680.y;\n            tangent.z = _680.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _349 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _353 = length(v.world_normal);\n    if ((_349 <= 0.0) || (_353 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _379 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_353), 0.0);\n    vec2 _391 = (_379.xy * clip.w) - (clip.xy * _379.w);\n    float _396 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _391.x = _391.x * _396;\n    float _404 = length(_391);\n    if (_404 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _418 = ((_391 / vec2(_404)) * _349) * 2.0;\n        _418.x = _418.x / _396;\n        float _426 = clip.w;\n        vec4 _428 = clip;\n        vec2 _430 = _428.xy + (_418 * _426);\n        clip.x = _430.x;\n        clip.y = _430.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _126 = fa_mesh_vs_params[11].x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        vec2 _147 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        vec2 _163 = (floor(((_148.xy / vec2(_151)) * _147) + vec2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _175;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _707 = fa_pal_texel(param);\n    int _712 = min(int(_707.x), 64);\n    int _716 = int(_707.y);\n    int _721 = max(int(_707.z), 1);\n    int _725 = int(_707.w);\n    int _733 = (1 + (_725 & 1)) + ((_725 >> 1) & 1);\n    if (gl_VertexID >= _716)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _764;\n    for (int i = 0; i < _712; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _759 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _764 = _759.xy;\n        }\n        else\n        {\n            _764 = _759.zw;\n        }\n        int param_2 = ((int(_764.x) * _716) + gl_VertexID) * _733;\n        int param_3 = _721;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _764.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _800 = int(fa_skin[0].z);\n    int hp = _800;\n    if (_800 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _913;\n    if (has_prev)\n    {\n        _913 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _913 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _928 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1214 = _928.world_pos;\n    mat4 _931 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _938 = vec4(_1214, 1.0);\n    fa_world_pos = _1214;\n    fa_world_normal = _928.world_normal;\n    fa_world_tangent = _928.world_tangent;\n    fa_vertex_color = _928.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _938;\n    vec3 seen = _1214;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _928;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _973 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _973;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _978 = fa_retro_snap(param_9);\n    clip = _978;\n    vec2 param_10 = _928.uv;\n    vec4 param_11 = _978;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_931 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_931[0].x, _931[1].x, _931[2].x);\n    fa_pre_r1 = vec3(_931[0].y, _931[1].y, _931[2].y);\n    fa_pre_r2 = vec3(_931[0].z, _931[1].z, _931[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_913)\n    {\n        vec4 _1041 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _938).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1214 + (fa_prev_model() * _1041).xyz) - (model * _1041).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_330",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_473",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _453 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _453) & 65535u);\n    return float((weights[i >> 1] >> _453) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _499 = int(fa_skin[1].x);\n    if (_499 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _516 = uintBitsToFloat(weights[i]);\n            int _529 = base + ((int(joints[i]) + ((_516 < 0.0) ? 256 : 0)) * 3);\n            float _532 = abs(_516);\n            int param = _529;\n            r0 += (fa_pal_texel(param) * _532);\n            int param_1 = _529 + 1;\n            r1 += (fa_pal_texel(param_1) * _532);\n            int param_2 = _529 + 2;\n            r2 += (fa_pal_texel(param_2) * _532);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _499)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _583 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_583 == 0.0)\n            {\n                break;\n            }\n            int _594 = base + (param_6 * 3);\n            total += _583;\n            int param_7 = _594;\n            r0 += (fa_pal_texel(param_7) * _583);\n            int param_8 = _594 + 1;\n            r1 += (fa_pal_texel(param_8) * _583);\n            int param_9 = _594 + 2;\n            r2 += (fa_pal_texel(param_9) * _583);\n        }\n        if ((_499 < 8) && (total > 0.0))\n        {\n            vec4 _632 = vec4(total);\n            r0 /= _632;\n            r1 /= _632;\n            r2 /= _632;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _245 = cross(model[1].xyz, model[2].xyz);\n    float _249 = (dot(model[0].xyz, _245) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_245 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _249, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _249), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _341 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _345 = length(v.world_normal);\n    if ((_341 <= 0.0) || (_345 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _371 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_345), 0.0);\n    vec2 _383 = (_371.xy * clip.w) - (clip.xy * _371.w);\n    float _388 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _383.x = _383.x * _388;\n    float _396 = length(_383);\n    if (_396 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _410 = ((_383 / vec2(_396)) * _341) * 2.0;\n        _410.x = _410.x / _388;\n        float _418 = clip.w;\n        vec4 _420 = clip;\n        vec2 _422 = _420.xy + (_410 * _418);\n        clip.x = _422.x;\n        clip.y = _422.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _118 = fa_mesh_vs_params[11].x > 0.0;\n    bool _125;\n    if (_118)\n    {\n        _125 = p.w > 0.0;\n    }\n    else\n    {\n        _125 = _118;\n    }\n    if (_125)\n    {\n        vec2 _139 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        vec2 _155 = (floor(((_140.xy / vec2(_143)) * _139) + vec2(0.5)) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _167;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _717 = int(fa_skin[1].x);\n    if (_717 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _734 = uintBitsToFloat(weights[i]);\n            int _746 = base + ((int(joints[i]) + ((_734 < 0.0) ? 256 : 0)) * 3);\n            float _749 = abs(_734);\n            int param = _746;\n            r0 += (fa_prev_pal_texel(param) * _749);\n            int param_1 = _746 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _749);\n            int param_2 = _746 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _749);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _717)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _800 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_800 == 0.0)\n            {\n                break;\n            }\n            int _811 = base + (param_6 * 3);\n            total += _800;\n            int param_7 = _811;\n            r0 += (fa_prev_pal_texel(param_7) * _800);\n            int param_8 = _811 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _800);\n            int param_9 = _811 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _800);\n        }\n        if ((_717 < 8) && (total > 0.0))\n        {\n            vec4 _849 = vec4(total);\n            r0 /= _849;\n            r1 /= _849;\n            r2 /= _849;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1171 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1171;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _971;\n    if (has_prev)\n    {\n        _971 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _971 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _986 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1276 = _986.world_pos;\n    mat4 _989 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _996 = vec4(_1276, 1.0);\n    fa_world_pos = _1276;\n    fa_world_normal = _986.world_normal;\n    fa_world_tangent = _986.world_tangent;\n    fa_vertex_color = _986.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _996;\n    vec3 seen = _1276;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _986;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _1031 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1031;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _1036 = fa_retro_snap(param_9);\n    clip = _1036;\n    vec2 param_10 = _986.uv;\n    vec4 param_11 = _1036;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_989 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_989[0].x, _989[1].x, _989[2].x);\n    fa_pre_r1 = vec3(_989[0].y, _989[1].y, _989[2].y);\n    fa_pre_r2 = vec3(_989[0].z, _989[1].z, _989[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_971)\n    {\n        vec4 _1100 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _996).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1276 + (fa_prev_model() * _1100).xyz) - (model * _1100).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1231 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1231;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_322",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_487",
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
            "inst_name": "_967",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\nlayout(binding = 3) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _959 = int(fa_skin[0].y);\n    return (_959 == (-2)) ? fa_anim_header : _959;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _969 = fa_morph_header();\n    if (_969 < 0)\n    {\n        return;\n    }\n    int param = _969;\n    vec4 _978 = fa_pal_texel(param);\n    int _984 = min(int(_978.x), 64);\n    int _988 = int(_978.y);\n    int _993 = max(int(_978.z), 1);\n    int _997 = int(_978.w);\n    int _1000 = _997 & 1;\n    int _1001 = 1 + _1000;\n    int _1005 = _1001 + ((_997 >> 1) & 1);\n    if (gl_VertexID >= _988)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _1045;\n    for (int i = 0; i < _984; i++)\n    {\n        int param_1 = (_969 + 1) + (i >> 1);\n        vec4 _1040 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1045 = _1040.xy;\n        }\n        else\n        {\n            _1045 = _1040.zw;\n        }\n        int _1063 = ((int(_1045.x) * _988) + gl_VertexID) * _1005;\n        int param_2 = _1063;\n        int param_3 = _993;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1045.y);\n        if (shading)\n        {\n            if (_1000 != 0)\n            {\n                int param_4 = _1063 + 1;\n                int param_5 = _993;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _1045.y);\n            }\n            if ((_997 & 2) != 0)\n            {\n                int param_6 = _1063 + _1001;\n                int param_7 = _993;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _1045.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1122 = tangent;\n    vec3 _1124 = _1122.xyz + dt;\n    tangent.x = _1124.x;\n    tangent.y = _1124.y;\n    tangent.z = _1124.z;\n    bool _1138;\n    if (shading)\n    {\n        _1138 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1138 = shading;\n    }\n    if (_1138)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_997 & 2) != 0)\n        {\n            vec4 _1154 = tangent;\n            vec4 _1156 = tangent;\n            vec4 _1161 = tangent;\n            vec3 _1163 = _1161.xyz * inversesqrt(max(dot(_1154.xyz, _1156.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1163.x;\n            tangent.y = _1163.y;\n            tangent.z = _1163.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _484 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _484) & 65535u);\n    return float((weights[i >> 1] >> _484) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _530 = int(fa_skin[1].x);\n    if (_530 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _547 = uintBitsToFloat(weights[i]);\n            int _560 = base + ((int(joints[i]) + ((_547 < 0.0) ? 256 : 0)) * 3);\n            float _563 = abs(_547);\n            int param = _560;\n            r0 += (fa_pal_texel(param) * _563);\n            int param_1 = _560 + 1;\n            r1 += (fa_pal_texel(param_1) * _563);\n            int param_2 = _560 + 2;\n            r2 += (fa_pal_texel(param_2) * _563);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _530)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _614 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_614 == 0.0)\n            {\n                break;\n            }\n            int _625 = base + (param_6 * 3);\n            total += _614;\n            int param_7 = _625;\n            r0 += (fa_pal_texel(param_7) * _614);\n            int param_8 = _625 + 1;\n            r1 += (fa_pal_texel(param_8) * _614);\n            int param_9 = _625 + 2;\n            r2 += (fa_pal_texel(param_9) * _614);\n        }\n        if ((_530 < 8) && (total > 0.0))\n        {\n            vec4 _663 = vec4(total);\n            r0 /= _663;\n            r1 /= _663;\n            r2 /= _663;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _372 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _376 = length(v.world_normal);\n    if ((_372 <= 0.0) || (_376 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _402 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_376), 0.0);\n    vec2 _414 = (_402.xy * clip.w) - (clip.xy * _402.w);\n    float _419 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _414.x = _414.x * _419;\n    float _427 = length(_414);\n    if (_427 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _441 = ((_414 / vec2(_427)) * _372) * 2.0;\n        _441.x = _441.x / _419;\n        float _449 = clip.w;\n        vec4 _451 = clip;\n        vec2 _453 = _451.xy + (_441 * _449);\n        clip.x = _453.x;\n        clip.y = _453.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _149 = fa_mesh_vs_params[11].x > 0.0;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        vec2 _170 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        vec2 _186 = (floor(((_171.xy / vec2(_174)) * _170) + vec2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _198;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _748 = int(fa_skin[1].x);\n    if (_748 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _765 = uintBitsToFloat(weights[i]);\n            int _777 = base + ((int(joints[i]) + ((_765 < 0.0) ? 256 : 0)) * 3);\n            float _780 = abs(_765);\n            int param = _777;\n            r0 += (fa_prev_pal_texel(param) * _780);\n            int param_1 = _777 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _780);\n            int param_2 = _777 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _780);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _748)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _831 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_831 == 0.0)\n            {\n                break;\n            }\n            int _842 = base + (param_6 * 3);\n            total += _831;\n            int param_7 = _842;\n            r0 += (fa_prev_pal_texel(param_7) * _831);\n            int param_8 = _842 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _831);\n            int param_9 = _842 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _831);\n        }\n        if ((_748 < 8) && (total > 0.0))\n        {\n            vec4 _880 = vec4(total);\n            r0 /= _880;\n            r1 /= _880;\n            r2 /= _880;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1190 = fa_pal_texel(param);\n    int _1195 = min(int(_1190.x), 64);\n    int _1199 = int(_1190.y);\n    int _1204 = max(int(_1190.z), 1);\n    int _1208 = int(_1190.w);\n    int _1216 = (1 + (_1208 & 1)) + ((_1208 >> 1) & 1);\n    if (gl_VertexID >= _1199)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1247;\n    for (int i = 0; i < _1195; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1242 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1247 = _1242.xy;\n        }\n        else\n        {\n            _1247 = _1242.zw;\n        }\n        int param_2 = ((int(_1247.x) * _1199) + gl_VertexID) * _1216;\n        int param_3 = _1204;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1247.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1283 = int(fa_skin[0].z);\n    int hp = _1283;\n    if (_1283 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1590 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1590) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1391;\n    if (has_prev)\n    {\n        _1391 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1391 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1406 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1713 = _1406.world_pos;\n    mat4 _1409 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1416 = vec4(_1713, 1.0);\n    fa_world_pos = _1713;\n    fa_world_normal = _1406.world_normal;\n    fa_world_tangent = _1406.world_tangent;\n    fa_vertex_color = _1406.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1416;\n    vec3 seen = _1713;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _1406;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _1451 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1451;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _1456 = fa_retro_snap(param_9);\n    clip = _1456;\n    vec2 param_10 = _1406.uv;\n    vec4 param_11 = _1456;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_1409 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_1409[0].x, _1409[1].x, _1409[2].x);\n    fa_pre_r1 = vec3(_1409[0].y, _1409[1].y, _1409[2].y);\n    fa_pre_r2 = vec3(_1409[0].z, _1409[1].z, _1409[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1391)\n    {\n        vec4 _1519 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1416).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1713 + (fa_prev_model() * _1519).xyz) - (model * _1519).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1672 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1672;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_143",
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
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_353",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_518",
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
            "inst_name": "_1387",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
          },
          {
            "slot": 3,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_pal_smp"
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
  },
  "outline": true
}
