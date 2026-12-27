{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6209[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8101;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _8101 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8101 = uv;\n    }\n    return _8101;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1681 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1688;\n    if (!_1681)\n    {\n        _1688 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1688 = _1681;\n    }\n    bool _1696;\n    if (!_1688)\n    {\n        _1696 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1696 = _1688;\n    }\n    bool _1703;\n    if (!_1696)\n    {\n        _1703 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1703 = _1696;\n    }\n    bool _1710;\n    if (!_1703)\n    {\n        _1710 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1710 = _1703;\n    }\n    if (_1710)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1720 = vec4(world_pos, 1.0);\n    float _1726 = dot(fa_mesh_fs_params[16], _1720);\n    if (!(_1726 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1748 = vec2(dot(fa_mesh_fs_params[14], _1720), dot(fa_mesh_fs_params[15], _1720)) / vec2(_1726);\n    int _1752 = int(fa_mesh_fs_params[18].x);\n    int _1756 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1756) + clamp(int(floor(((_1748.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1756 - 1)) * _1752)) + clamp(int(floor(((_1748.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1752 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1832 = fa_cluster_texel(param);\n    return ivec2(int(_1832.x), int(_1832.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7240 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7243 = fwidth(_7240);\n    bool _7246 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7253;\n    if (!_7246)\n    {\n        _7253 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7253 = _7246;\n    }\n    if (_7253)\n    {\n        fa_rt_slope = min(1.5 * _7243, 0.100000001490116119384765625 * _7240);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7268 = fa_cluster_lookup(param);\n    fa_cl_slot = _7268.x;\n    fa_cl_local = _7268.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _7679;\n    if (info.x < 0.0)\n    {\n        _7679 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7679 = info.x;\n    }\n    int _7690 = int(_7679);\n    int param = _7690 + (level >> 1);\n    vec4 _7697 = fa_vt_texel(param);\n    vec2 _7702;\n    if ((level & 1) == 0)\n    {\n        _7702 = _7697.xy;\n    }\n    else\n    {\n        _7702 = _7697.zw;\n    }\n    vec2 _7720 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _7723 = fract(uv);\n    vec2 _7737 = min(floor((_7723 * _7720) * vec2(0.0078125)), ceil(_7720 * vec2(0.0078125)) - vec2(1.0));\n    int _7753 = (int(_7702.x) + (int(_7737.y) * int(_7702.y))) + int(_7737.x);\n    int param_1 = (_7690 + 8) + (_7753 >> 2);\n    vec4 _7761 = fa_vt_texel(param_1);\n    int _7764 = _7753 & 3;\n    float _7768;\n    if (_7764 == 0)\n    {\n        _7768 = _7761.x;\n    }\n    else\n    {\n        float _7776;\n        if (_7764 == 1)\n        {\n            _7776 = _7761.y;\n        }\n        else\n        {\n            float _7784;\n            if (_7764 == 2)\n            {\n                _7784 = _7761.z;\n            }\n            else\n            {\n                _7784 = _7761.w;\n            }\n            _7776 = _7784;\n        }\n        _7768 = _7776;\n    }\n    float _7798 = max(_7768 - 1.0, 0.0);\n    float _7803 = floor(_7798 * 0.000244140625);\n    float _7808 = _7798 - (_7803 * 4096.0);\n    float _7812 = floor(_7808 * 0.015625);\n    vec2 _7828 = max(floor(info.yz * exp2(-_7803)), vec2(1.0));\n    return vec4((((vec2(_7808 - (_7812 * 64.0), _7812) * 136.0) + vec2(4.0)) + clamp((_7723 * _7828) - (min(floor(_7737 * exp2(float(level) - _7803)), ceil(_7828 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _7828 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _7881 = dx * info.yz;\n    vec2 _7886 = dy * info.yz;\n    float _7890 = dot(_7881, _7881);\n    float _7894 = dot(_7886, _7886);\n    float _7915 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7924 = clamp((0.5 * log2(max(max(min(_7890, _7894), max(_7890, _7894) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _7915);\n    float _7927 = floor(_7924);\n    weight = _7924 - _7927;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_7927);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_7927 + 1.0, _7915));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _7954 = dx * tap.zw;\n    vec2 _7959 = dy * tap.zw;\n    float _7967 = max(length(_7954), length(_7959)) * side;\n    float _7971;\n    if (_7967 > 4.0)\n    {\n        _7971 = 4.0 / _7967;\n    }\n    else\n    {\n        _7971 = 1.0;\n    }\n    return vec4(_7954 * _7971, _7959 * _7971);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _8013 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _8019 = min(_8013, vec2(128.0) - _8013);\n    vec3 _8032 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _8040 = bvec3(min(_8019.x, _8019.y) < 2.0);\n    return vec4(vec3(_8040.x ? vec3(0.0).x : _8032.x, _8040.y ? vec3(0.0).y : _8032.y, _8040.z ? vec3(0.0).z : _8032.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8085 = fa_linear_to_srgb(param);\n        c = _8085;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8093 = fa_srgb_to_linear(param_1);\n            c = _8093;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _548;\n    if (i.front_facing)\n    {\n        _548 = i.world_normal;\n    }\n    else\n    {\n        _548 = -i.world_normal;\n    }\n    vec3 _572 = normalize(i.world_tangent.xyz - (_548 * dot(_548, i.world_tangent.xyz)));\n    vec3 _600 = normalize(((_572 * m.x) + ((cross(_548, _572) * i.world_tangent.w) * m.y)) + (_548 * m.z));\n    vec3 _603;\n    if (i.front_facing)\n    {\n        _603 = _600;\n    }\n    else\n    {\n        _603 = -_600;\n    }\n    return _603;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8230 = dFdx(i.uv);\n    vec2 _8234 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8230;\n        vec2 param_3 = _8234;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8230;\n        vec2 param_9 = _8234;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _8274 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8230;\n        vec2 param_13 = _8234;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _8285 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8274.xy, _8274.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8285.xy, _8285.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8344 = fa_tex_fix(param_21, param_22);\n    vec4 _12223 = base_t;\n    _12223.x = _8344.x;\n    _12223.y = _8344.y;\n    _12223.z = _8344.z;\n    base_t = _12223;\n    vec4 _8358 = (_12223 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11914 = i.world_normal;\n    vec2 _11937 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8378 = dFdx(i.uv);\n        vec2 _8382 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8378;\n            vec2 param_26 = _8382;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8378;\n            vec2 param_32 = _8382;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _8421 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8378;\n            vec2 param_36 = _8382;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _8432 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8421.xy, _8421.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8432.xy, _8432.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _8491 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_8491 * 2.0) - vec3(1.0);\n        bool _8498 = fa_mesh_fs_params[58].w > 0.5;\n        bool _8505;\n        if (_8498)\n        {\n            _8505 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _8505 = _8498;\n        }\n        if (_8505)\n        {\n            _11937 = m.xy;\n        }\n        else\n        {\n            vec3 _8514 = m;\n            vec2 _8516 = _8514.xy * fa_mesh_fs_params[6].x;\n            vec3 _12232 = _8514;\n            _12232.x = _8516.x;\n            _12232.y = _8516.y;\n            m = _12232;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12232;\n            _11914 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _8530 = dFdx(i.uv);\n    vec2 _8534 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _8530;\n        vec2 param_51 = _8534;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _8530;\n        vec2 param_57 = _8534;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _8573 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _8530;\n        vec2 param_61 = _8534;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _8584 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _8573.xy, _8573.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _8584.xy, _8584.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _8642 = fa_tex_fix(param_69, param_70);\n    vec4 _12236 = mrt;\n    _12236.x = _8642.x;\n    _12236.y = _8642.y;\n    _12236.z = _8642.z;\n    mrt = _12236;\n    vec2 _8666 = dFdx(i.uv);\n    vec2 _8670 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _8666;\n        vec2 param_74 = _8670;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _8666;\n        vec2 param_80 = _8670;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _8709 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _8666;\n        vec2 param_84 = _8670;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _8720 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _8709.xy, _8709.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _8720.xy, _8720.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _8779 = fa_tex_fix(param_92, param_93);\n    vec2 _8791 = dFdx(i.uv);\n    vec2 _8795 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _8791;\n        vec2 param_97 = _8795;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _8791;\n        vec2 param_103 = _8795;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _8834 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _8791;\n        vec2 param_107 = _8795;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _8845 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8834.xy, _8834.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8845.xy, _8845.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _8909 = fa_tex_fix(param_115, param_116);\n    float _11919 = fa_mesh_fs_params[20].x;\n    float _11920 = fa_mesh_fs_params[20].y;\n    float _11923 = fa_mesh_fs_params[20].z;\n    float _11922 = fa_mesh_fs_params[21].w;\n    float _11925 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11919 *= _8779.y;\n            _11920 *= _8779.z;\n            _11922 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11923 *= mrt.x;\n            _11925 *= mrt.w;\n        }\n    }\n    return Surface(_8358.xyz, _8358.w, _11914, clamp(fa_mesh_fs_params[5].x * _8642.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8642.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8779.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8909), _11919, _11920, fa_mesh_fs_params[21].xyz, _11922, _11923, fa_mesh_fs_params[20].w, _11925, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _11937);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1912 = rect.zw - rect.xy;\n    vec2 _1916 = _1912 * atlas;\n    vec2 _1920 = ddx * _1916;\n    vec2 _1924 = ddy * _1916;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1912), clamp(0.5 * log2(max(max(dot(_1920, _1920), dot(_1924, _1924)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1957 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1964;\n    if (!_1957)\n    {\n        _1964 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1964 = _1957;\n    }\n    if (_1964)\n    {\n        return;\n    }\n    vec3 _1970 = dFdx(world_pos);\n    vec3 _1973 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1977 = fa_cluster_texel(param);\n    int _1981 = int(_1977.w);\n    if (_1981 < 1)\n    {\n        return;\n    }\n    int _1991 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1991;\n    vec4 _1995 = fa_light_texel(param_1);\n    vec2 _1998 = _1995.yz;\n    int _2002 = int(_1995.w);\n    int param_2 = _1991 + 1;\n    vec4 _2007 = fa_light_texel(param_2);\n    float _2008 = _2007.x;\n    int _2014 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2018 = int(_1977.z);\n    vec3 _2283;\n    for (int k = 0; k < _1981; k++)\n    {\n        int _2031 = _2018 + k;\n        int param_3 = _2002 + (_2031 >> 2);\n        int _2048 = (_1991 + 2) + (int(fa_light_texel(param_3)[_2031 & 3]) * 7);\n        int param_4 = _2048 + 6;\n        vec4 _2053 = fa_light_texel(param_4);\n        if (((int(_2053.w + 0.5) >> _2014) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2048;\n        vec4 _2068 = fa_light_texel(param_5);\n        int param_6 = _2048 + 1;\n        vec4 _2073 = fa_light_texel(param_6);\n        int param_7 = _2048 + 2;\n        vec4 _2078 = fa_light_texel(param_7);\n        vec3 _2081 = _2068.xyz;\n        float _2086 = dot(_2081, world_pos) + _2068.w;\n        vec3 _2088 = _2073.xyz;\n        float _2093 = dot(_2088, world_pos) + _2073.w;\n        vec3 _2095 = _2078.xyz;\n        float _2100 = dot(_2095, world_pos) + _2078.w;\n        bool _2105 = abs(_2086) > 0.5;\n        bool _2113;\n        if (!_2105)\n        {\n            _2113 = abs(_2093) > 0.5;\n        }\n        else\n        {\n            _2113 = _2105;\n        }\n        bool _2121;\n        if (!_2113)\n        {\n            _2121 = abs(_2100) > 0.5;\n        }\n        else\n        {\n            _2121 = _2113;\n        }\n        if (_2121)\n        {\n            continue;\n        }\n        float _2136 = clamp(dot(geo_normal, normalize(_2095)) * _2053.z, 0.0, 1.0);\n        if (_2136 <= 0.0)\n        {\n            continue;\n        }\n        float _2156 = (clamp((0.5 - abs(_2100)) * 10.0, 0.0, 1.0) * _2136) * _2053.x;\n        vec2 _2164 = vec2(_2086 + 0.5, 0.5 - _2093);\n        vec2 _2174 = vec2(dot(_2081, _1970), dot(_2088, _1970));\n        vec2 _2184 = vec2(dot(_2081, _1973), dot(_2088, _1973));\n        int param_8 = _2048 + 5;\n        vec4 _2189 = fa_light_texel(param_8);\n        int param_9 = _2048 + 3;\n        vec4 _2194 = fa_light_texel(param_9);\n        int param_10 = _2048 + 4;\n        vec4 _2199 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2189.xyz;\n        bool _2209 = _2194.z > _2194.x;\n        if (_2209)\n        {\n            vec4 param_11 = _2194;\n            vec2 param_12 = _2164;\n            vec2 param_13 = _1998;\n            vec2 param_14 = _2174;\n            vec2 param_15 = _2184;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2008 > 0.5) && (_2008 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2235 = fa_dc_to_linear(param_16);\n                vec4 _12015 = tx;\n                _12015.x = _2235.x;\n                _12015.y = _2235.y;\n                _12015.z = _2235.z;\n                tx = _12015;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2156 * tex_a) * _2189.w, 0.0, 1.0)));\n        if (_2199.z > _2199.x)\n        {\n            vec4 param_17 = _2199;\n            vec2 param_18 = _2164;\n            vec2 param_19 = _1998;\n            vec2 param_20 = _2174;\n            vec2 param_21 = _2184;\n            vec4 _2279 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2008 > 1.5)\n            {\n                vec3 param_22 = _2279.xyz;\n                vec3 _2289 = fa_dc_to_srgb(param_22);\n                _2283 = _2289;\n            }\n            else\n            {\n                _2283 = _2279.xyz;\n            }\n            vec3 _2298 = (_2283 * 2.0) - vec3(1.0);\n            vec2 _2303 = _2298.xy * _2053.y;\n            vec3 _2325 = (normalize(_2081) * _2303.x) + (normalize(_2088) * _2303.y);\n            vec3 _2328 = normalize(normal);\n            normal = normalize(mix(_2328, normalize((_2328 * max(_2298.z, 0.0500000007450580596923828125)) + (_2325 - (_2328 * dot(_2328, _2325)))), vec3(clamp(_2156 * (_2209 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9240 = ix < org.x;\n    bool _9249;\n    if (!_9240)\n    {\n        _9249 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9249 = _9240;\n    }\n    bool _9257;\n    if (!_9249)\n    {\n        _9257 = iz < org.y;\n    }\n    else\n    {\n        _9257 = _9249;\n    }\n    bool _9266;\n    if (!_9257)\n    {\n        _9266 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9266 = _9257;\n    }\n    if (_9266)\n    {\n        return 0.0;\n    }\n    int _9276 = ((ix & 31) * 32) + (iz & 31);\n    int _9281 = base + (_9276 >> 2);\n    vec4 _9292 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9281 & 1023, _9281 >> 10), 0);\n    int _9295 = _9276 & 3;\n    float _9299;\n    if (_9295 == 0)\n    {\n        _9299 = _9292.x;\n    }\n    else\n    {\n        float _9307;\n        if (_9295 == 1)\n        {\n            _9307 = _9292.y;\n        }\n        else\n        {\n            float _9315;\n            if (_9295 == 2)\n            {\n                _9315 = _9292.z;\n            }\n            else\n            {\n                _9315 = _9292.w;\n            }\n            _9307 = _9315;\n        }\n        _9299 = _9307;\n    }\n    return float(y < (_9299 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9345 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9350 = _9345.xz - vec2(0.5);\n    vec2 _9353 = floor(_9350);\n    vec2 _9357 = _9350 - _9353;\n    int _9361 = int(_9353.x);\n    int _9365 = int(_9353.y);\n    int _9369 = int(fa_mesh_fs_params[68].x);\n    ivec2 _9377 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _9361;\n    int param_1 = _9365;\n    float _9385 = _9345.y;\n    float param_2 = _9385;\n    int param_3 = _9369;\n    ivec2 param_4 = _9377;\n    int _9393 = _9361 + 1;\n    int param_5 = _9393;\n    int param_6 = _9365;\n    float param_7 = _9385;\n    int param_8 = _9369;\n    ivec2 param_9 = _9377;\n    int _9407 = _9365 + 1;\n    int param_10 = _9361;\n    int param_11 = _9407;\n    float param_12 = _9385;\n    int param_13 = _9369;\n    ivec2 param_14 = _9377;\n    int param_15 = _9393;\n    int param_16 = _9407;\n    float param_17 = _9385;\n    int param_18 = _9369;\n    ivec2 param_19 = _9377;\n    float _9437 = _9357.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9437), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9437), _9357.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9027 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9037 = _9027 + vec3(dot(_9027, _9027.yzx + vec3(33.3300018310546875)));\n    return fract((_9037.x + _9037.y) * _9037.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9051 = floor(p);\n    vec2 _9054 = fract(p);\n    vec2 _9062 = (_9054 * _9054) * (vec2(3.0) - (_9054 * 2.0));\n    vec2 _9067 = mod(_9051, vec2(period));\n    vec2 _9074 = mod(_9051 + vec2(1.0), vec2(period));\n    vec2 param = _9067;\n    vec2 param_1 = vec2(_9074.x, _9067.y);\n    float _9086 = _9062.x;\n    vec2 param_2 = vec2(_9067.x, _9074.y);\n    vec2 param_3 = _9074;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9086), mix(fa_hash21(param_2), fa_hash21(param_3), _9086), _9062.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9129 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9129 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9137 = xz * 3.0;\n    vec2 _9143 = mod(floor(_9137), vec2(3840.0));\n    vec2 param = _9143 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9161 = fract(_9137) - vec2(0.5);\n    vec2 param_1 = _9143 + vec2(3.0);\n    vec2 param_2 = _9143 + vec2(29.0);\n    vec2 _9179 = _9161 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9143 + vec2(17.0);\n    float _9191 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9194 = length(_9179);\n    float _9199 = _9194 - (_9191 * 0.3499999940395355224609375);\n    return (_9179 / vec2(max(_9194, 9.9999997473787516355514526367188e-05))) * ((sin(_9199 * 70.0) * (((1.0 - _9191) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9199)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9161.x), abs(_9161.y))))) * _9129);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9453 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _9453;\n    float _9457 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _9457;\n    float _9461 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _9461;\n    if (((_9453 <= 0.0) && (_9457 <= 0.0)) && (_9461 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9479 = 1.0 - fa_shelter(param);\n    float _9481 = wet;\n    float _9482 = _9481 * _9479;\n    wet = _9482;\n    float _9484 = snow;\n    float _9485 = _9484 * _9479;\n    snow = _9485;\n    float _9487 = pud;\n    float _9488 = _9487 * _9479;\n    pud = _9488;\n    if (((_9482 <= 0.0) && (_9485 <= 0.0)) && (_9488 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9503 = s.normal;\n    float _9507 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9503).y);\n    float _9510 = s.metallic;\n    float _9512 = 1.0 - clamp(_9510, 0.0, 1.0);\n    float _9516 = 1.0 - _9507;\n    float _9517 = wet * _9516;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9517) * _9512));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9517);\n    float _9540 = (0.300000011920928955078125 * _9517) * _9512;\n    if (_9540 > s.clearcoat)\n    {\n        s.clearcoat = _9540;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9553;\n    if (pud > 0.0)\n    {\n        _9553 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9553 = 0.0;\n    }\n    if (_9553 > 0.0)\n    {\n        vec2 _9571 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9571 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9571 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9605 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9553) * _9516;\n        if (_9605 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9605));\n            float _9620 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_9620 > 0.0)\n            {\n                vec2 param_5 = _9571;\n                float param_6 = _9620;\n                float param_7 = fa_footprint;\n                vec2 _9632 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9632.x, 0.0, _9632.y) * _9605);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9605));\n            s.metallic *= (1.0 - _9605);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9605);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9605);\n            s.clearcoat = max(s.clearcoat, _9605);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9507 * 0.949999988079071044921875));\n    s.metallic *= _9516;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9507);\n    s.clearcoat *= _9516;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9721 = float(3 << rootLevel);\n    float span = _9721;\n    vec3 _9727 = floor(rel / vec3(_9721));\n    bool _9730 = any(lessThan(_9727, vec3(0.0)));\n    bool _9738;\n    if (!_9730)\n    {\n        _9738 = any(greaterThanEqual(_9727, dims));\n    }\n    else\n    {\n        _9738 = _9730;\n    }\n    if (_9738)\n    {\n        return 0;\n    }\n    int _9758 = int((_9727.x + (dims.x * (_9727.y + (dims.y * _9727.z)))) + 0.5);\n    int param = base + (_9758 / 4);\n    int code = int(fa_light_texel(param)[_9758 & 3]);\n    vec3 org = _9727 * span;\n    int _9776 = rootLevel + 2;\n    for (int k = 0; (k < _9776) && (code > 0); k++)\n    {\n        float _9789 = span;\n        float _9790 = _9789 * 0.5;\n        span = _9790;\n        vec3 _9792 = org;\n        vec3 _9797 = step(_9792 + vec3(_9790), rel);\n        org = _9792 + (_9797 * _9790);\n        int _9815 = int(((_9797.x + (2.0 * _9797.y)) + (4.0 * _9797.z)) + 0.5);\n        int param_1 = (base + code) + (_9815 / 4);\n        code = int(fa_light_texel(param_1)[_9815 & 3]);\n    }\n    int _9832;\n    if (code < 0)\n    {\n        _9832 = -code;\n    }\n    else\n    {\n        _9832 = 0;\n    }\n    return _9832;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5493 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5496 = _5493.x;\n    float _5498 = _5493.z;\n    vec2 e = vec2(_5496, _5498);\n    if (_5493.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5498)) * ((_5496 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5496)) * ((_5498 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9847 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9855 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9863 = fa_light_texel(param_2);\n    float _9867 = max(_9847.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9875 = (fa_world_pos - _9847.xyz) / vec3(_9867);\n    int _9882 = region + int(_9863.x + 0.5);\n    int param_3 = _9882;\n    vec3 param_4 = _9875;\n    vec3 param_5 = _9855.xyz;\n    int param_6 = int(_9855.w + 0.5);\n    int _9896 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9896 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9910 = _9875 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9914 = _9882 + _9896;\n    int param_7 = _9914;\n    vec4 _9916 = fa_light_texel(param_7);\n    bool _9920 = _9916.x < 0.0;\n    int _9923;\n    if (_9920)\n    {\n        _9923 = min(int(_9916.y + 0.5), 8);\n    }\n    else\n    {\n        _9923 = 1;\n    }\n    float _9939 = 0.3257350027561187744140625 * n.y;\n    float _9943 = 0.3257350027561187744140625 * n.z;\n    float _9947 = 0.3257350027561187744140625 * n.x;\n    float _9955 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9962 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9972 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9979 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9993 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _10003 = 8 + int(_9863.w);\n    int _10015;\n    float _10172;\n    float _10185;\n    float _10199;\n    for (int i = 0; i < _9923; i++)\n    {\n        if (_9920)\n        {\n            int param_8 = (_9914 + 1) + (i / 4);\n            _10015 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10015 = _9896;\n        }\n        vec4 brick = _9916;\n        if (_9920)\n        {\n            int param_9 = _9882 + _10015;\n            brick = fa_light_texel(param_9);\n        }\n        int _10048 = int(brick.x + 0.5);\n        int _10051 = _10048 & 15;\n        float _10055 = float(1 << _10051);\n        bool _10058 = !_9920;\n        bool _10064;\n        if (_10058)\n        {\n            _10064 = (_10048 & 16) != 0;\n        }\n        else\n        {\n            _10064 = _10058;\n        }\n        bool _10068 = (_10048 & 32) != 0;\n        vec3 spot = _9875;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9920)\n        {\n            vec3 _10077 = spot;\n            vec3 _10086 = clamp(_10077, brick.yzw, brick.yzw + vec3(3.0 * _10055));\n            float _10093 = 1.0 - (length(_10077 - _10086) / _10055);\n            within = _10093;\n            spot = _10086;\n            if (!(_10093 > 0.0))\n            {\n                continue;\n            }\n            float _10103 = 1.0 - within;\n            pull = within / max(_10103 * _10103, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9867 * _10055;\n            info.x = float(_10051);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _10130 = (spot - brick.yzw) / vec3(_10055);\n        vec3 _10133 = floor(_10130);\n        vec3 _10135 = clamp(_10133, vec3(0.0), vec3(2.0));\n        vec3 _10140 = clamp(_10130 - _10135, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _10003; k++)\n        {\n            float _10158 = float(k & 1);\n            float _10162 = float((k >> 1) & 1);\n            float _10166 = float((k >> 2) & 1);\n            if (_10158 > 0.5)\n            {\n                _10172 = _10140.x;\n            }\n            else\n            {\n                _10172 = 1.0 - _10140.x;\n            }\n            if (_10162 > 0.5)\n            {\n                _10185 = _10140.y;\n            }\n            else\n            {\n                _10185 = 1.0 - _10140.y;\n            }\n            if (_10166 > 0.5)\n            {\n                _10199 = _10140.z;\n            }\n            else\n            {\n                _10199 = 1.0 - _10140.z;\n            }\n            float w = (_10172 * _10185) * _10199;\n            vec3 _10213 = _10135 + vec3(_10158, _10162, _10166);\n            int _10226 = int(((_10213.x + (4.0 * _10213.y)) + (16.0 * _10213.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9882 + _10015) + 1) + (_10226 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10246 = int(blocks[_10226 & 3]);\n            if (_10246 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10246 < 0))\n            {\n                continue;\n            }\n            vec2 _10274 = vec2(float(_10246 % 102) * 10.0, 1024.0 + (float(_10246 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_10068)\n            {\n                vec2 param_11 = _10274 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _10300 = ((_9910 - (brick.yzw + (_10213 * _10055))) * _9867) - moved;\n            float _10303 = length(_10300);\n            if (_10303 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _10312 = _10300 / vec3(_10303);\n                float _10319 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10312, n)) * 0.5);\n                w *= (_10319 * _10319);\n                if (!_10064)\n                {\n                    vec3 param_12 = _10312;\n                    vec2 param_13 = (_10274 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _10340 = fa_gi_fetch(param_13);\n                    float _10347 = min(_10303 / _9863.y, 1.0);\n                    float _10350 = _10340.x;\n                    if (_10347 > _10350)\n                    {\n                        float _10363 = max(_10340.y - (_10350 * _10350), 0.0);\n                        float _10368 = _10347 - _10350;\n                        float _10377 = _10363 / max(_10363 + (_10368 * _10368), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10377 * _10377) * _10377);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _10274 + vec2(0.5, 10.5);\n            vec4 _10398 = fa_gi_fetch(param_14);\n            vec2 param_15 = _10274 + vec2(1.5, 10.5);\n            vec4 _10404 = fa_gi_fetch(param_15);\n            vec2 param_16 = _10274 + vec2(2.5, 10.5);\n            vec4 _10410 = fa_gi_fetch(param_16);\n            vec2 param_17 = _10274 + vec2(3.5, 10.5);\n            vec4 _10416 = fa_gi_fetch(param_17);\n            vec2 param_18 = _10274 + vec2(4.5, 10.5);\n            vec4 _10422 = fa_gi_fetch(param_18);\n            vec2 param_19 = _10274 + vec2(5.5, 10.5);\n            vec4 _10428 = fa_gi_fetch(param_19);\n            vec2 param_20 = _10274 + vec2(6.5, 10.5);\n            here += ((((((((((_10398.xyz * 0.2820948064327239990234375) + (vec3(_10398.w, _10404.xy) * _9939)) + (vec3(_10404.zw, _10410.x) * _9943)) + (_10410.yzw * _9947)) + (_10416.xyz * _9955)) + (vec3(_10416.w, _10422.xy) * _9962)) + (vec3(_10422.zw, _10428.x) * _9972)) + (_10428.yzw * _9979)) + (fa_gi_fetch(param_20).xyz * _9993)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10520 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10520 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10520 / total));\n        weights += _10520;\n        if (_10058 || (_10520 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10133, vec3(1.0)), 2.0);\n        }\n        if (_9920 && (_10520 > strongest))\n        {\n            strongest = _10520;\n            spacing = _9867 * _10055;\n            info.x = float(_10051);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9863.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _10594 = !moving;\n    bool _10601;\n    if (_10594)\n    {\n        _10601 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10601 = _10594;\n    }\n    if (_10601)\n    {\n        return;\n    }\n    vec4 _10606 = slot;\n    float _10608 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10606;\n    spacing = _10608;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _10617 = left * layer.w;\n    bool _10620 = !(left > 0.001000000047497451305389404296875);\n    bool _10627;\n    if (!_10620)\n    {\n        _10627 = !(_10617 > 0.0);\n    }\n    else\n    {\n        _10627 = _10620;\n    }\n    if (_10627)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10617);\n    left -= _10617;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10645 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _10650 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _10650) && (i < 8); i++)\n    {\n        int param = _10645;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10692 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10692;\n        if (!(_10692.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10650 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7170;\n    if (fa_lm.z > 0.5)\n    {\n        _7170 = 0.0;\n    }\n    else\n    {\n        _7170 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7186 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7170 >= 1.0) && (!_7186))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7201 = fa_light_texel(param_1);\n    bool _7216;\n    if (_7186)\n    {\n        _7216 = (int(_7201.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7216 = _7186;\n    }\n    if (_7216)\n    {\n        return 0.0;\n    }\n    bool _7221 = _7170 < 1.0;\n    bool _7227;\n    if (_7221)\n    {\n        _7227 = _7201.w > 0.5;\n    }\n    else\n    {\n        _7227 = _7221;\n    }\n    return _7227 ? _7170 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _910 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _923 = (c - (ru * hx)) - p;\n        vec3 _929 = ru * (2.0 * hx);\n        float _935 = max(dot(_929, _929), 9.9999999392252902907785028219223e-09);\n        float _939 = dot(_923, _929);\n        float t = clamp((-_939) / _935, 0.0, 1.0);\n        if (_910)\n        {\n            float _954 = dot(r, _929);\n            float _960 = _935 - (_954 * _954);\n            if (abs(_960) > (9.9999997473787516355514526367188e-06 * _935))\n            {\n                t = clamp(((dot(r, _923) * _954) - _939) / _960, 0.0, 1.0);\n            }\n        }\n        return (p + _923) + (_929 * t);\n    }\n    vec3 q = p;\n    float _992 = dot(r, axis);\n    bool _1000;\n    if (_910)\n    {\n        _1000 = abs(_992) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1000 = _910;\n    }\n    if (_1000)\n    {\n        float _1010 = dot(c - p, axis) / _992;\n        if (_1010 > 0.0)\n        {\n            q = p + (r * _1010);\n        }\n    }\n    vec3 _1023 = q - c;\n    vec2 xy = vec2(dot(_1023, ru), dot(_1023, uu));\n    if (shape > 0.5)\n    {\n        float _1038 = length(xy);\n        if (_1038 > hx)\n        {\n            xy *= (hx / _1038);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _829 = dot(d, right);\n    float _833 = dot(d, up);\n    float _844;\n    if (((_829 * _829) + (_833 * _833)) > 1.0000000133514319600180897396058e-10)\n    {\n        _844 = atan(_833, _829) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _844 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_844 - floor(_844)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _615 = abs(d);\n    float _617 = _615.x;\n    float _619 = _615.y;\n    bool _620 = _617 >= _619;\n    bool _628;\n    if (_620)\n    {\n        _628 = _617 >= _615.z;\n    }\n    else\n    {\n        _628 = _620;\n    }\n    int _629;\n    if (_628)\n    {\n        _629 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _642;\n        if (_619 >= _615.z)\n        {\n            _642 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _642 = (d.z > 0.0) ? 4 : 5;\n        }\n        _629 = _642;\n    }\n    return _629;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1076 = fa_light_base(param);\n    bool _1080 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1076;\n    vec4 _1084 = fa_light_texel(param_1);\n    int param_2 = _1076 + 1;\n    vec4 _1089 = fa_light_texel(param_2);\n    float _1092 = _1089.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1102 = _1080 && (_1092 > 2.5);\n    fa_light_is_area = _1102;\n    bool _1104 = _1092 < 0.5;\n    vec3 l;\n    if (_1104)\n    {\n        l = normalize(_1084.xyz);\n        if (_1080)\n        {\n            int param_3 = _1076 + 6;\n            vec4 _1118 = fa_light_texel(param_3);\n            if (_1118.z > 0.5)\n            {\n                int param_4 = _1076 + 4;\n                vec4 _1128 = fa_light_texel(param_4);\n                int param_5 = _1076 + 5;\n                vec4 _1133 = fa_light_texel(param_5);\n                vec2 param_6 = _1118.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1128.xyz) * _1128.w, (-dot(world_pos, _1133.xyz)) * _1133.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1163 = _1084.xyz;\n        vec3 _1165 = _1163 - world_pos;\n        vec3 to_light = _1165;\n        float _1168 = length(_1165);\n        float reach = _1168;\n        bool front = true;\n        if (_1102)\n        {\n            int param_8 = _1076 + 7;\n            reach = max(_1168 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1076 + 4;\n            vec4 _1192 = fa_light_texel(param_9);\n            int param_10 = _1076 + 5;\n            vec4 _1197 = fa_light_texel(param_10);\n            int param_11 = _1076 + 6;\n            vec4 _1202 = fa_light_texel(param_11);\n            float _1203 = _1202.w;\n            int param_12 = _1076 + 2;\n            vec3 _1210 = normalize(fa_light_texel(param_12).xyz);\n            bool _1212 = _1203 > 1.5;\n            bool _1220;\n            if (!_1212)\n            {\n                _1220 = dot(_1210, to_light) < 0.0;\n            }\n            else\n            {\n                _1220 = _1212;\n            }\n            front = _1220;\n            vec3 r = vec3(0.0);\n            bool _1226 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1237;\n            if (_1226)\n            {\n                _1237 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1237 = _1226;\n            }\n            vec4 _1238;\n            if (_1237)\n            {\n                _1238 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1238 = fa_mesh_fs_params[0];\n            }\n            vec3 _1251 = _1238.xyz - world_pos;\n            bool _1255 = dot(n, n) > 0.5;\n            bool _1263;\n            if (_1255)\n            {\n                _1263 = dot(_1251, _1251) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1263 = _1255;\n            }\n            if (_1263)\n            {\n                r = reflect(-normalize(_1251), normalize(n));\n            }\n            vec3 param_13 = _1163;\n            vec3 param_14 = _1210;\n            vec3 param_15 = _1192.xyz;\n            vec3 param_16 = _1197.xyz;\n            float param_17 = _1192.w;\n            float param_18 = _1197.w;\n            float param_19 = _1203;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1299 = length(to_light);\n        dist = _1299;\n        l = to_light / vec3(max(_1299, 9.9999997473787516355514526367188e-05));\n        float _1313 = reach / max(_1084.w, 0.001000000047497451305389404296875);\n        float _1319 = clamp(1.0 - (_1313 * _1313), 0.0, 1.0);\n        float _1321;\n        if (front)\n        {\n            _1321 = _1319 * _1319;\n        }\n        else\n        {\n            _1321 = 0.0;\n        }\n        atten = _1321;\n        bool _1332 = _1092 < 2.5;\n        if ((_1092 > 1.5) && _1332)\n        {\n            int param_22 = _1076 + 2;\n            vec4 _1340 = fa_light_texel(param_22);\n            float _1350 = _1340.w;\n            int param_23 = _1076 + 3;\n            vec4 _1355 = fa_light_texel(param_23);\n            float _1356 = _1355.x;\n            float cos_inner = _1356;\n            if (_1356 > 1.5)\n            {\n                cos_inner = mix(_1350, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1350, cos_inner, dot(-l, normalize(_1340.xyz)));\n        }\n        if (_1080 && (_1092 < 1.5))\n        {\n            int param_24 = _1076 + 6;\n            vec4 _1380 = fa_light_texel(param_24);\n            if (_1380.z > 0.5)\n            {\n                vec3 _1388 = -to_light;\n                int param_25 = _1076 + 4;\n                int param_26 = _1076 + 5;\n                vec3 _1402 = fa_light_texel(param_25).xyz;\n                vec3 _1406 = fa_light_texel(param_26).xyz;\n                vec3 _1415 = vec3(dot(_1388, _1402), dot(_1388, _1406), dot(_1388, cross(_1402, _1406)));\n                vec3 param_27 = _1415;\n                int _1419 = fa_cube_face(param_27);\n                int param_28 = _1419;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1446 = vec2(dot(_1415, cross(param_29, param_30)), dot(_1415, param_30)) / vec2(max(dot(_1415, param_29), 9.9999997473787516355514526367188e-05));\n                int _1450 = _1419 / 3;\n                vec2 param_31 = _1380.xy + (vec2(float(_1419 - (_1450 * 3)), float(_1450)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1446.x), 0.5 - (0.5 * _1446.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1076 + 7;\n            vec4 _1480 = fa_light_texel(param_33);\n            if (_1480.z > 0.5)\n            {\n                int param_34 = _1076 + 2;\n                int param_35 = _1076 + 4;\n                int param_36 = _1076 + 5;\n                vec2 param_37 = _1480.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1080 && _1332)\n            {\n                int param_42 = _1076 + 6;\n                vec4 _1527 = fa_light_texel(param_42);\n                int param_43 = _1076 + 7;\n                vec4 _1532 = fa_light_texel(param_43);\n                bool _1535 = _1527.z > 0.5;\n                bool _1542;\n                if (!_1535)\n                {\n                    _1542 = _1532.z > 0.5;\n                }\n                else\n                {\n                    _1542 = _1535;\n                }\n                if (_1542)\n                {\n                    int param_44 = _1076 + 2;\n                    vec4 _1549 = fa_light_texel(param_44);\n                    vec3 _1553 = normalize(_1549.xyz);\n                    int param_45 = _1076 + 4;\n                    vec4 _1558 = fa_light_texel(param_45);\n                    int param_46 = _1076 + 5;\n                    vec4 _1563 = fa_light_texel(param_46);\n                    if (_1535)\n                    {\n                        vec3 _1571 = -to_light;\n                        float _1578 = _1549.w;\n                        float _1594 = 0.5 / max(dot(_1571, _1553) * (sqrt(max(1.0 - (_1578 * _1578), 0.0)) / max(_1578, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1527.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1571, _1558.xyz) * _1594), 0.5 - (dot(_1571, _1563.xyz) * _1594));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1532.z > 0.5)\n                    {\n                        vec2 param_49 = _1532.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1553;\n                        vec3 param_52 = _1558.xyz;\n                        vec3 param_53 = _1563.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11685 = _1089.xyz * atten;\n    if (_1080)\n    {\n        _11685 *= fa_light_tint;\n    }\n    int _1663;\n    if (_1104)\n    {\n        _1663 = 0;\n    }\n    else\n    {\n        _1663 = ((_1092 > 1.5) && (_1092 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11685, atten, 1.0, dist, _1663);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7522 = n < 0;\n    bool _7529;\n    if (!_7522)\n    {\n        _7529 = n >= fa_light_count();\n    }\n    else\n    {\n        _7529 = _7522;\n    }\n    if (_7529)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7537 = fa_cl_light(param);\n    int param_1 = _7537;\n    float _7541 = fa_baked_keep(param_1);\n    if (_7541 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7537;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _7557 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_7557.direction, _7557.color * _7541, _7557.attenuation * _7541, _7557.shadow, _7557._distance, _7557.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5058 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5065 = texelFetch(fa_screen_tex_fa_shadow_smp, _5058, 0);\n    bool _5068 = _5065.w > 0.5;\n    bool _5078;\n    if (_5068)\n    {\n        _5078 = abs(d - _5065.x) <= tol;\n    }\n    else\n    {\n        _5078 = _5068;\n    }\n    if (_5078)\n    {\n        best = min(best, mod(floor(_5065.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5058;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3254 = int(face.y + 0.5);\n    int _3265 = 32 >> _3254;\n    int _3268 = 32 >> ((want < _3254) ? _3254 : want);\n    int n = _3268;\n    vec2 _3280 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3292 = ivec2(clamp(floor(_3280 * float(_3268)), vec2(0.0), vec2(float(_3268 - 1))));\n    ivec2 page = _3292;\n    int _3310 = (((((_3265 * _3265) - (_3268 * _3268)) * 4) / 3) + (_3292.y * _3268)) + _3292.x;\n    int param = int(face.x + 0.5) + (_3310 >> 2);\n    vec4 _3320 = fa_light_texel(param);\n    int _3323 = _3310 & 3;\n    float _3327;\n    if (_3323 == 0)\n    {\n        _3327 = _3320.x;\n    }\n    else\n    {\n        float _3335;\n        if (_3323 == 1)\n        {\n            _3335 = _3320.y;\n        }\n        else\n        {\n            float _3343;\n            if (_3323 == 2)\n            {\n                _3343 = _3320.z;\n            }\n            else\n            {\n                _3343 = _3320.w;\n            }\n            _3335 = _3343;\n        }\n        _3327 = _3335;\n    }\n    if (_3327 < 0.5)\n    {\n        return -1;\n    }\n    int _3362 = int(_3327 + 0.5);\n    int _3366 = (_3362 >> 14) & 15;\n    int _3368 = 32 >> _3366;\n    n = _3368;\n    float _3371 = float(_3368);\n    page = ivec2(clamp(floor(_3280 * _3371), vec2(0.0), vec2(float(_3368 - 1))));\n    int _3383 = (_3362 & 16383) - 1;\n    int _3388 = int(fa_shadows[44].w + 0.5);\n    float _3399 = ((2.0 * face.z) * q.z) / (_3371 * 128.0);\n    float _3404;\n    if (biases.y > 0.0)\n    {\n        _3404 = biases.y;\n    }\n    else\n    {\n        _3404 = 1.5 * _3399;\n    }\n    vec3 _3418 = q + (dq * _3404);\n    float _3426 = _3418.z;\n    int _3446 = _3383 / _3388;\n    vec2 _3456 = vec2(float(_3383 - (_3446 * _3388)), float(_3446)) * 136.0;\n    uv = ((_3456 + vec2(4.0)) + clamp(((((_3418.xy / vec2((2.0 * face.z) * max(_3426, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3456 + vec2(0.5)) / fa_shadows[46].xy, (_3456 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3486;\n    if (biases.x > 0.0)\n    {\n        _3486 = biases.x;\n    }\n    else\n    {\n        _3486 = 1.5 * _3399;\n    }\n    z = vec4(_3426 - (_3486 * (1.0 + (0.5 * biases.z))), _3399, (_3399 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3362 >> 18);\n    return _3366;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2466 = fa_shadow_depth(param, param_1);\n    float _2470;\n    if (conv.x < 0.5)\n    {\n        _2470 = _2466;\n    }\n    else\n    {\n        _2470 = (conv.y * conv.z) / (conv.z - (_2466 * (conv.z - conv.y)));\n    }\n    return _2470;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2368;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2368 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2368 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2368, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2516 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2522 = vec2(cos(_2516), sin(_2516));\n    vec2 dir = _2522;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2531;\n        if (k < 0.0)\n        {\n            _2531 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2531 = k;\n        }\n        float _2554 = clamp((_2531 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2572 = sqrt((float(i) + 0.5) * 0.0625) * _2554;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2572));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2586 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2586 < (zr - (_2572 * plane)))\n            {\n                sum += _2586;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2614 = sum / cnt;\n        float _2624;\n        if (k < 0.0)\n        {\n            _2624 = (-k) / max(_2614, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2624 = k;\n        }\n        fa_shadow_want = ((max(zr - _2614, 0.0) * unit) * _2624) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2522;\n    }\n    float lit = 0.0;\n    int _2658 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2658; i_1++)\n    {\n        float _2677 = sqrt((float(i_1) + 0.5) / float(_2658)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2677));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2677 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2658);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3520 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3527;\n    if (!_3520)\n    {\n        _3527 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3527 = _3520;\n    }\n    if (_3527)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3540 = fa_light_texel(param);\n    float _3541 = _3540.x;\n    if (_3541 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3550 = int(_3541 + 0.5);\n    int param_1 = _3550;\n    vec4 _3554 = fa_light_texel(param_1);\n    int param_2 = _3550 + 1;\n    vec4 _3559 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3562 = _3554.y;\n    if (_3562 > 0.0)\n    {\n        float _3579 = 1.0 - smoothstep(0.75 * _3562, _3562, length(world - fa_shadows[27].xyz));\n        fade = _3579;\n        if (_3579 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3587 = _3554.x;\n    bool _3588 = _3587 > 2.5;\n    int face = 0;\n    bool _3592 = _3587 > 3.5;\n    bool _3604;\n    if (!_3592)\n    {\n        bool _3597 = !_3588;\n        bool _3603;\n        if (_3597)\n        {\n            _3603 = _3587 > 1.5;\n        }\n        else\n        {\n            _3603 = _3597;\n        }\n        _3604 = _3603;\n    }\n    else\n    {\n        _3604 = _3592;\n    }\n    if (_3604)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3618 = clamp(dot(n, l), 0.0, 1.0);\n    float _3624 = sqrt(1.0 - (_3618 * _3618));\n    int _3629 = int(_3554.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3588)\n    {\n        int param_4 = _3550 + 2;\n        vec4 _3648 = fa_light_texel(param_4);\n        int param_5 = (_3550 + 3) + face;\n        vec4 _3655 = fa_light_texel(param_5);\n        if (_3655.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3666 = world - lpos;\n        vec3 axis;\n        if (_3592)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3666;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3624;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3550 + 4;\n            vec3 _3696 = fa_light_texel(param_12).xyz;\n            int param_13 = _3550 + 5;\n            vec3 _3702 = fa_light_texel(param_13).xyz;\n            int param_14 = _3550 + 6;\n            vec3 _3708 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3666, _3696), dot(_3666, _3702), dot(_3666, _3708));\n            vec3 _3728 = vec3(dot(n, _3696), dot(n, _3702), dot(n, _3708));\n            axis = _3728;\n            dq = _3728 * _3624;\n        }\n        planes = _3648.xy;\n        bool _3738 = q.z < _3648.x;\n        bool _3747;\n        if (!_3738)\n        {\n            _3747 = q.z > planes.y;\n        }\n        else\n        {\n            _3747 = _3738;\n        }\n        bool _3760;\n        if (!_3747)\n        {\n            _3760 = abs(q.x) > (_3648.w * q.z);\n        }\n        else\n        {\n            _3760 = _3747;\n        }\n        bool _3773;\n        if (!_3760)\n        {\n            _3773 = abs(q.y) > (_3648.w * q.z);\n        }\n        else\n        {\n            _3773 = _3760;\n        }\n        if (_3773)\n        {\n            return 1.0;\n        }\n        float _3780 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3559.xy, min(sqrt(1.0 - (_3780 * _3780)) / max(abs(dot(n, _3666)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3655.xy, _3648.w, 0.0);\n        int _3853 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3648.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3559.z)), int(_3655.z + 0.5), 5);\n        own = _3853;\n        bool _3858 = (_3629 == 2) && (_3853 < 5);\n        wide = _3858;\n        tries = _3858 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3867 = (_3550 + 2) + (face * 6);\n        int param_15 = _3867;\n        int param_16 = _3867 + 1;\n        int param_17 = _3867 + 3;\n        vec4 _3881 = fa_light_texel(param_17);\n        int param_18 = _3867 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3867 + 5;\n        vec4 _3890 = fa_light_texel(param_19);\n        float _3902 = _3890.x * max(dot(_3881, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3919 = clamp(dot(n, _3881.xyz), -1.0, 1.0);\n        float _3938 = min(sqrt(1.0 - (_3919 * _3919)) / max(abs(dot(n, world - lpos)) / max(dot(_3881, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3941 = _3559.y;\n        float _3943;\n        if (_3941 > 0.0)\n        {\n            _3943 = _3941;\n        }\n        else\n        {\n            _3943 = 1.5 * _3902;\n        }\n        vec4 _3963 = vec4(world + (n * (_3943 * _3624)), 1.0);\n        float _3967 = dot(_3881, _3963);\n        if (_3967 < _3890.y)\n        {\n            return 1.0;\n        }\n        vec2 _3984 = vec2(dot(fa_light_texel(param_15), _3963), dot(fa_light_texel(param_16), _3963)) / vec2(_3967);\n        uv = _3984;\n        bool _3989 = _3984.x < rect.x;\n        bool _3998;\n        if (!_3989)\n        {\n            _3998 = uv.x > rect.z;\n        }\n        else\n        {\n            _3998 = _3989;\n        }\n        bool _4007;\n        if (!_3998)\n        {\n            _4007 = uv.y < rect.y;\n        }\n        else\n        {\n            _4007 = _3998;\n        }\n        bool _4016;\n        if (!_4007)\n        {\n            _4016 = uv.y > rect.w;\n        }\n        else\n        {\n            _4016 = _4007;\n        }\n        if (_4016)\n        {\n            return 1.0;\n        }\n        float _4022 = _3559.x;\n        float _4024;\n        if (_4022 > 0.0)\n        {\n            _4024 = _4022;\n        }\n        else\n        {\n            _4024 = 1.5 * _3902;\n        }\n        z = vec4(_3967 - (_4024 * (1.0 + (0.5 * _3938))), _3902, (_3902 * min(_3938, 3.0)) * 0.5, 0.0);\n        planes = _3890.yz;\n    }\n    float s = -1.0;\n    int _4064;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4096;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3588)\n        {\n            if (wide)\n            {\n                _4064 = min((own + 2), 5);\n            }\n            else\n            {\n                _4064 = own;\n            }\n            int param_20 = _4064;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4085 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4085;\n            if (_4085 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4096 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4096 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3629;\n        float param_37 = _3554.w;\n        float param_38 = _4096;\n        float _4139 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4139 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4139;\n        if (_3588)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4159;\n    if (s < 0.0)\n    {\n        _4159 = 1.0;\n    }\n    else\n    {\n        _4159 = mix(1.0, s, fade);\n    }\n    return _4159;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5098 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5104;\n    if (_5098)\n    {\n        _5104 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5104 = _5098;\n    }\n    bool _5110;\n    if (_5104)\n    {\n        _5110 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5110 = _5104;\n    }\n    if (_5110)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5122 = fa_light_texel(param);\n        float _5123 = _5122.z;\n        if (_5123 > 0.5)\n        {\n            traced = true;\n            float _5136 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5141 = fa_rt_slope;\n            float _5142 = ((0.00200000009499490261077880859375 * _5136) + 0.00999999977648258209228515625) + _5141;\n            vec4 _5148 = vec4(world, 1.0);\n            float _5153 = dot(fa_mesh_fs_params[28], _5148);\n            if (_5153 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5170 = vec2(dot(fa_mesh_fs_params[26], _5148), dot(fa_mesh_fs_params[27], _5148)) / vec2(_5153);\n                float _5175 = (_5170.x * 0.5) + 0.5;\n                float _5179;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5179 = (_5170.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5179 = 0.5 - (_5170.y * 0.5);\n                }\n                bool _5195 = _5175 >= 0.0;\n                bool _5201;\n                if (_5195)\n                {\n                    _5201 = _5175 < 1.0;\n                }\n                else\n                {\n                    _5201 = _5195;\n                }\n                bool _5207;\n                if (_5201)\n                {\n                    _5207 = _5179 >= 0.0;\n                }\n                else\n                {\n                    _5207 = _5201;\n                }\n                bool _5213;\n                if (_5207)\n                {\n                    _5213 = _5179 < 1.0;\n                }\n                else\n                {\n                    _5213 = _5207;\n                }\n                if (_5213)\n                {\n                    ivec2 _5220 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5231 = clamp(ivec2(vec2(_5175, _5179) * fa_mesh_fs_params[24].zw), ivec2(0), _5220 - ivec2(1));\n                    bool _5234 = _5123 < 1.5;\n                    float _5235;\n                    if (_5234)\n                    {\n                        _5235 = 1.0;\n                    }\n                    else\n                    {\n                        _5235 = (_5123 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5249 = texelFetch(fa_screen_tex_fa_shadow_smp, _5231, 0);\n                    bool _5252 = _5249.w > 0.5;\n                    bool _5262;\n                    if (_5252)\n                    {\n                        _5262 = abs(_5136 - _5249.x) <= _5142;\n                    }\n                    else\n                    {\n                        _5262 = _5252;\n                    }\n                    if (_5262)\n                    {\n                        best = mod(floor(_5249.z / _5235), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5231;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5231 + ivec2(-1);\n                        ivec2 param_2 = _5220;\n                        float param_3 = _5136;\n                        float param_4 = _5142;\n                        float param_5 = _5235;\n                        float param_6 = best;\n                        float _5287 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5287;\n                        ivec2 param_7 = _5231 + ivec2(0, -1);\n                        ivec2 param_8 = _5220;\n                        float param_9 = _5136;\n                        float param_10 = _5142;\n                        float param_11 = _5235;\n                        float param_12 = _5287;\n                        float _5302 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5302;\n                        ivec2 param_13 = _5231 + ivec2(1, -1);\n                        ivec2 param_14 = _5220;\n                        float param_15 = _5136;\n                        float param_16 = _5142;\n                        float param_17 = _5235;\n                        float param_18 = _5302;\n                        float _5317 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5317;\n                        ivec2 param_19 = _5231 + ivec2(-1, 0);\n                        ivec2 param_20 = _5220;\n                        float param_21 = _5136;\n                        float param_22 = _5142;\n                        float param_23 = _5235;\n                        float param_24 = _5317;\n                        float _5332 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5332;\n                        ivec2 param_25 = _5231 + ivec2(1, 0);\n                        ivec2 param_26 = _5220;\n                        float param_27 = _5136;\n                        float param_28 = _5142;\n                        float param_29 = _5235;\n                        float param_30 = _5332;\n                        float _5347 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5347;\n                        ivec2 param_31 = _5231 + ivec2(-1, 1);\n                        ivec2 param_32 = _5220;\n                        float param_33 = _5136;\n                        float param_34 = _5142;\n                        float param_35 = _5235;\n                        float param_36 = _5347;\n                        float _5362 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5362;\n                        ivec2 param_37 = _5231 + ivec2(0, 1);\n                        ivec2 param_38 = _5220;\n                        float param_39 = _5136;\n                        float param_40 = _5142;\n                        float param_41 = _5235;\n                        float param_42 = _5362;\n                        float _5377 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5377;\n                        ivec2 param_43 = _5231 + ivec2(1);\n                        ivec2 param_44 = _5220;\n                        float param_45 = _5136;\n                        float param_46 = _5142;\n                        float param_47 = _5235;\n                        float param_48 = _5377;\n                        float _5392 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5392;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5411 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5220.x, 0), 0);\n                        float _5415;\n                        if (_5234)\n                        {\n                            _5415 = _5411.y;\n                        }\n                        else\n                        {\n                            float _5423;\n                            if (_5123 < 2.5)\n                            {\n                                _5423 = _5411.z;\n                            }\n                            else\n                            {\n                                _5423 = _5411.w;\n                            }\n                            _5415 = _5423;\n                        }\n                        if (_5415 < 16777214.0)\n                        {\n                            float param_49 = _5415;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5442 = !traced;\n    bool _5449;\n    if (!_5442)\n    {\n        _5449 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5449 = _5442;\n    }\n    if (_5449)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5462 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5462;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2407;\n    if (i == 0)\n    {\n        _2407 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2425;\n        if (i == 1)\n        {\n            _2425 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2433;\n            if (i == 2)\n            {\n                _2433 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2433 = fa_shadows[24].w;\n            }\n            _2425 = _2433;\n        }\n        _2407 = _2425;\n    }\n    return _2407;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2723 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2728 = clamp(dot(n, l), 0.0, 1.0);\n    float _2734 = sqrt(1.0 - (_2728 * _2728));\n    float _2742 = min(_2734 / max(_2728, 0.20000000298023223876953125), 4.0);\n    float _2747;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2747 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2747 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2772 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2747 * _2734)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2772.xy;\n    z = vec4(0.0);\n    float _2780 = _2772.x;\n    bool _2783 = _2780 < rect.x;\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2780 > rect.z;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    bool _2801;\n    if (!_2792)\n    {\n        _2801 = _2772.y < rect.y;\n    }\n    else\n    {\n        _2801 = _2792;\n    }\n    bool _2810;\n    if (!_2801)\n    {\n        _2810 = _2772.y > rect.w;\n    }\n    else\n    {\n        _2810 = _2801;\n    }\n    bool _2817;\n    if (!_2810)\n    {\n        _2817 = _2772.z > 1.0;\n    }\n    else\n    {\n        _2817 = _2810;\n    }\n    if (_2817)\n    {\n        return false;\n    }\n    float _2826;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2826 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2826 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2772.z - ((_2826 * (1.0 + (0.5 * _2742))) / _2723), fa_shadows[ci * 1 + 20].x, _2723, ((fa_shadows[ci * 1 + 20].x * min(_2742, 3.0)) * 0.5) / _2723);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2876 = fa_vsm_texel(param);\n    int _2879 = entry & 3;\n    float _2882;\n    if (_2879 == 0)\n    {\n        _2882 = _2876.x;\n    }\n    else\n    {\n        float _2890;\n        if (_2879 == 1)\n        {\n            _2890 = _2876.y;\n        }\n        else\n        {\n            float _2898;\n            if (_2879 == 2)\n            {\n                _2898 = _2876.z;\n            }\n            else\n            {\n                _2898 = _2876.w;\n            }\n            _2890 = _2898;\n        }\n        _2882 = _2890;\n    }\n    return _2882;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2925 = 0.125 * exp2(float(level));\n    float _2931 = exp2(float(got - level));\n    float _2954 = _2925 * _2931;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2925)) + vec2(0.5))) / vec2(_2931)) * _2954), _2954, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2973 = 0.125 * exp2(float(level));\n    vec2 _2982 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2973));\n    float _2984 = _2982.x;\n    bool _2985 = _2984 < 0.0;\n    bool _2992;\n    if (!_2985)\n    {\n        _2992 = _2982.y < 0.0;\n    }\n    else\n    {\n        _2992 = _2985;\n    }\n    bool _2999;\n    if (!_2992)\n    {\n        _2999 = _2984 >= 64.0;\n    }\n    else\n    {\n        _2999 = _2992;\n    }\n    bool _3006;\n    if (!_2999)\n    {\n        _3006 = _2982.y >= 64.0;\n    }\n    else\n    {\n        _3006 = _2999;\n    }\n    if (_3006)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3022 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2982)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3022.y * 64) + _3022.x;\n    float _3034 = fa_vsm_entry(param, param_1);\n    if (_3034 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3046 = (int(_3034 + 0.5) >> 14) & 15;\n    if (_3046 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3046;\n        vec2 param_4 = _2982;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3034);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2982 * _2973), _2973, _3034);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3083 = int(found.w + 0.5);\n    int _3091 = (_3083 & 16383) - 1;\n    int _3097 = int(fa_shadows[44].w + 0.5);\n    float _3101 = found.z * 0.0078125;\n    float _3106;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3106 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3106 = found.z * 0.01171875;\n    }\n    float _3119 = _3106 * b.z;\n    int _3145 = _3091 / _3097;\n    vec2 _3156 = vec2(float(_3091 - (_3145 * _3097)), float(_3145)) * 136.0;\n    uv = ((_3156 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3119)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3156 + vec2(0.5)) / fa_shadows[46].xy, (_3156 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3190 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3195;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3195 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3195 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3119)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3195 * (1.0 + (0.5 * b.w))) / _3190), _3101, _3190, ((_3101 * min(b.w, 3.0)) * 0.5) / _3190);\n    fa_vsm_fresh = float(_3083 >> 18);\n    return (_3083 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4179 = int(fa_shadows[25].x + 0.5);\n    if (_4179 < 1)\n    {\n        return 1.0;\n    }\n    bool _4188 = fa_shadows[29].y > 0.5;\n    float _4198 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4201;\n    if (_4188)\n    {\n        _4201 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4179 - 1;\n        _4201 = fa_shadow_split_at(param);\n    }\n    if (_4198 > _4201)\n    {\n        return 1.0;\n    }\n    int _4223 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4188)\n    {\n        int _4240 = int(fa_shadows[45].w + 0.5);\n        float _4255 = log2(max(((fa_shadows[45].x * _4198) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4260 = clamp(int(floor(_4255)), 0, _4240);\n        own = _4260;\n        if (((fa_shadows[25].y > 0.0) && (_4255 > 0.0)) && (_4260 < _4240))\n        {\n            t = clamp((fract(_4255) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4285 = (_4223 == 2) && (own < _4240);\n        wide = _4285;\n        int _4287;\n        if (_4285)\n        {\n            _4287 = min((own + 2), _4240);\n        }\n        else\n        {\n            _4287 = own;\n        }\n        m = _4287;\n        end = _4240 + 1;\n        tries = _4240 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4303 = _4179 > 1;\n        bool _4310;\n        if (_4303)\n        {\n            _4310 = _4198 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4310 = _4303;\n        }\n        if (_4310)\n        {\n            m = 1;\n        }\n        bool _4314 = _4179 > 2;\n        bool _4321;\n        if (_4314)\n        {\n            _4321 = _4198 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4321 = _4314;\n        }\n        if (_4321)\n        {\n            m = 2;\n        }\n        bool _4325 = _4179 > 3;\n        bool _4332;\n        if (_4325)\n        {\n            _4332 = _4198 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4332 = _4325;\n        }\n        if (_4332)\n        {\n            m = 3;\n        }\n        int _4336 = min(_4179, 4);\n        end = _4336;\n        tries = _4336;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4188)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4372 = clamp(dot(n, l), 0.0, 1.0);\n        float _4378 = sqrt(1.0 - (_4372 * _4372));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4378, min(_4378 / max(_4372, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4471;\n    int _4542;\n    float _4570;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4188)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4425 = fa_vsm_page_at(param_1, param_2);\n            float _4427 = _4425.w;\n            bool _4428 = _4427 >= 0.0;\n            has = _4428;\n            none = (_4427 > (-1.5)) && (!_4428);\n            if (_4428)\n            {\n                vec4 param_3 = _4425;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4448 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4448;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4464 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4464;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4471 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4471 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4223;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4471;\n            float _4513 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4513;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4542 = end;\n            }\n            else\n            {\n                _4542 = m + 1;\n            }\n            m = _4542;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4188)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4570 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4570 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4589 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4570, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4198 - (fa_shadow_split_at(param_29) - _4589)) / _4589, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4188)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4188)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4638 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4198 - (fa_shadows[24].x - _4638)) / _4638, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4659;\n        if ((found + 1) < _4179)\n        {\n            _4659 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4659 = 1.0;\n        }\n        s = mix(s, _4659, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4849 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4855;\n    if (_4849)\n    {\n        _4855 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4855 = _4849;\n    }\n    if (_4855)\n    {\n        float _4869 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4877 = vec4(fa_world_pos, 1.0);\n        float _4883 = dot(fa_mesh_fs_params[28], _4877);\n        if (_4883 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4902 = vec2(dot(fa_mesh_fs_params[26], _4877), dot(fa_mesh_fs_params[27], _4877)) / vec2(_4883);\n            float _4907 = (_4902.x * 0.5) + 0.5;\n            float _4911;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4911 = (_4902.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4911 = 0.5 - (_4902.y * 0.5);\n            }\n            bool _4927 = _4907 >= 0.0;\n            bool _4933;\n            if (_4927)\n            {\n                _4933 = _4907 < 1.0;\n            }\n            else\n            {\n                _4933 = _4927;\n            }\n            bool _4939;\n            if (_4933)\n            {\n                _4939 = _4911 >= 0.0;\n            }\n            else\n            {\n                _4939 = _4933;\n            }\n            bool _4945;\n            if (_4939)\n            {\n                _4945 = _4911 < 1.0;\n            }\n            else\n            {\n                _4945 = _4939;\n            }\n            if (_4945)\n            {\n                ivec2 _4961 = clamp(ivec2(vec2(_4907, _4911) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4969 = texelFetch(fa_screen_tex_fa_shadow_smp, _4961, 0);\n                bool _4972 = _4969.w > 0.5;\n                bool _4988;\n                if (_4972)\n                {\n                    _4988 = abs(_4869 - _4969.x) <= (((0.00200000009499490261077880859375 * _4869) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4988 = _4972;\n                }\n                if (_4988)\n                {\n                    rt_hit = true;\n                    rt_vis = _4969.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5008 = texelFetch(fa_screen_tex_fa_shadow_smp, _4961 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5009 = _5008.x;\n                        if (_5009 < 16777214.0)\n                        {\n                            float param = _5009;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5022 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5022)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5035 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5035;\n    }\n    if (rt_hit)\n    {\n        float _5040;\n        if (_5022)\n        {\n            _5040 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5040 = rt_vis;\n        }\n        return _5040;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6897 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6904;\n    if (!_6897)\n    {\n        _6904 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6904 = _6897;\n    }\n    if (_6904)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6917 = fa_light_texel(param);\n    float _6918 = _6917.y;\n    float len = _6918;\n    if (_6918 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6928 = fa_mesh_fs_params[71].x > 0.0;\n    bool _6936;\n    if (_6928)\n    {\n        _6936 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _6936 = _6928;\n    }\n    vec4 _6937;\n    if (_6936)\n    {\n        _6937 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _6937 = fa_mesh_fs_params[0];\n    }\n    float _6948 = length(world - _6937.xyz);\n    float _6957 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6948);\n    if (_6957 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6963 = len;\n    float _6966 = min(_6963, 0.89999997615814208984375 * dist);\n    len = _6966;\n    float _6971 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6948);\n    float _6976 = _6971 + (0.5 * _6966);\n    vec3 _6982 = world + (gn * _6971);\n    float _6984 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7045;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6999 = (float(k) + _6984) * 0.083333335816860198974609375;\n        vec3 _7007 = _6982 + (l * (_6999 * len));\n        vec4 _7013 = vec4(_7007, 1.0);\n        float _7018 = dot(fa_mesh_fs_params[28], _7013);\n        if (_7018 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7036 = vec2(dot(fa_mesh_fs_params[26], _7013), dot(fa_mesh_fs_params[27], _7013)) / vec2(_7018);\n        float _7040 = _7036.x * 0.5;\n        float _7041 = _7040 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7045 = (_7036.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7045 = 0.5 - (_7036.y * 0.5);\n        }\n        bool _7061 = _7041 < 0.0;\n        bool _7068;\n        if (!_7061)\n        {\n            _7068 = _7041 >= 1.0;\n        }\n        else\n        {\n            _7068 = _7061;\n        }\n        bool _7075;\n        if (!_7068)\n        {\n            _7075 = _7045 < 0.0;\n        }\n        else\n        {\n            _7075 = _7068;\n        }\n        bool _7082;\n        if (!_7075)\n        {\n            _7082 = _7045 >= 1.0;\n        }\n        else\n        {\n            _7082 = _7075;\n        }\n        if (_7082)\n        {\n            break;\n        }\n        vec4 _7106 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7041, _7045) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7106.w < 0.5)\n        {\n            continue;\n        }\n        float _7124 = (dot(fa_mesh_fs_params[29].xyz, _7007) + fa_mesh_fs_params[29].w) - _7106.x;\n        if ((_7124 > _6971) && (_7124 < _6976))\n        {\n            occ = max(occ, (1.0 - (_6999 * _6999)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7041, 0.5 - _7040), min(_7045, 1.0 - _7045))));\n        }\n    }\n    return 1.0 - (occ * _6957);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7294 = fa_baked_keep(param);\n    if (_7294 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7320 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11866 = _7320.color;\n    float _11867 = _7320.attenuation;\n    float _11868 = _7320.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7324 = shadow_always || fa_light_is_area;\n    bool _7331;\n    if (!_7324)\n    {\n        _7331 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7331 = _7324;\n    }\n    bool _7340;\n    if (!_7331)\n    {\n        _7340 = dot(seen, _7320.direction) > 0.0;\n    }\n    else\n    {\n        _7340 = _7331;\n    }\n    bool _7349;\n    if (!_7340)\n    {\n        _7349 = dot(coat, _7320.direction) > 0.0;\n    }\n    else\n    {\n        _7349 = _7340;\n    }\n    bool _7356;\n    if (_7349)\n    {\n        _7356 = _7320.type == 0;\n    }\n    else\n    {\n        _7356 = _7349;\n    }\n    if (_7356 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7320.direction;\n        float _7367 = fa_shadow_factor(param_5, param_6);\n        _11868 = _7367;\n        _11866 = (_11866 * _7367) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7384;\n        if (_7349)\n        {\n            _7384 = _7320.type != 0;\n        }\n        else\n        {\n            _7384 = _7349;\n        }\n        bool _7390;\n        if (_7384)\n        {\n            _7390 = _11867 > 0.0;\n        }\n        else\n        {\n            _7390 = _7384;\n        }\n        if (_7390)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7320.direction;\n            float _7409 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11868 = _7409;\n            _11866 = (_11866 * _7409) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7428;\n    if (_7349)\n    {\n        _7428 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7428 = _7349;\n    }\n    bool _7434;\n    if (_7428)\n    {\n        _7434 = _11867 > 0.0;\n    }\n    else\n    {\n        _7434 = _7428;\n    }\n    if (_7434)\n    {\n        float _7441;\n        if (_7320.type == 0)\n        {\n            _7441 = 1000000000.0;\n        }\n        else\n        {\n            _7441 = _7320._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7320.direction;\n        float param_18 = _7441;\n        float _7459 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11868 *= _7459;\n        _11866 *= _7459;\n    }\n    float _7472 = _11867;\n    float _7473 = _7472 * _7294;\n    _11867 = _7473;\n    vec3 _7477 = _11866;\n    vec3 _7478 = _7477 * _7294;\n    _11866 = _7478;\n    return LightSample(_7320.direction, _7478, _7473, _11868, _7320._distance, _7320.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7489 = n < 0;\n    bool _7496;\n    if (!_7489)\n    {\n        _7496 = n >= fa_light_count();\n    }\n    else\n    {\n        _7496 = _7489;\n    }\n    if (_7496)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    vec3 param_4 = i.world_normal;\n    vec3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7518 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7518;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6134 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6142 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6145 = int(_6134);\n    int _6148 = int(_6142);\n    float _6158 = _6142 - float(_6148);\n    int _6213 = (_6145 * 9) + _6148;\n    int _6233 = ((_6145 + 1) * 9) + _6148;\n    return mix(mix(_6209[_6213], _6209[_6213 + 1], _6158), mix(_6209[_6233], _6209[_6233 + 1], _6158), _6134 - float(_6145));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11697 = false;\n    float _11698 = 1.0;\n    float _11699 = 1.0;\n    float _11700 = 1.0;\n    float _11701 = 0.0;\n    float _11702 = 0.0;\n    float _11703 = 0.0;\n    float _11704 = 0.0;\n    float _11706 = 1.0;\n    bool _11707 = false;\n    vec3 _11708 = vec3(0.0);\n    float _11709 = 1.0;\n    float _11710 = 1.0;\n    float _11711 = 1.0;\n    float _11712 = 0.0;\n    float _11713 = 0.0;\n    vec3 _11714 = vec3(1.0, 0.0, 0.0);\n    vec3 _11715 = vec3(0.0, 0.0, 1.0);\n    float _11716 = 1.0;\n    float _11717 = 1.0;\n    bool _11718 = false;\n    float _11719 = 0.0;\n    vec3 _11720 = vec3(1.0, 0.0, 0.0);\n    float _11721 = 0.0;\n    float _11722 = 0.0;\n    vec3 _11723 = vec3(1.0);\n    float _11724 = 0.0;\n    float _6292 = clamp(s.specular, 0.0, 1.0);\n    float _6296 = clamp(s.ior, 1.0, 3.0);\n    bool _6301 = (_6292 != 1.0) || (_6296 != 1.5);\n    bool _6309;\n    if (!_6301)\n    {\n        _6309 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6309 = _6301;\n    }\n    if (_6309)\n    {\n        float _6317 = (_6296 - 1.0) / (_6296 + 1.0);\n        f0 = mix(min(vec3(_6317 * _6317) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6292, s.albedo, vec3(metallic));\n        _11698 = mix(_6292, 1.0, metallic);\n        _11697 = true;\n    }\n    float _6344 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6344 > 0.0)\n    {\n        float _6352 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11701 = _6344;\n        _11702 = _6352;\n        float _6359 = _6352 * _6352;\n        _11703 = _6359;\n        _11704 = _6359 * _6359;\n        float _6371 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11706 = _6371;\n        _11699 = 1.0 - (_6344 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6371, 0.0, 1.0), 5.0))));\n        _11697 = true;\n    }\n    vec3 _6390 = max(s.sheen_color, vec3(0.0));\n    float _6399 = max(_6390.x, max(_6390.y, _6390.z));\n    if (_6399 > 0.0)\n    {\n        float _6407 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11707 = true;\n        _11708 = _6390;\n        _11709 = _6407;\n        _11710 = _6407 * _6407;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6407;\n        float _6424 = fa_sheen_albedo(param, param_1);\n        _11712 = _6424;\n        _11711 = 1.0 - min(_6399 * _6424, 1.0);\n        _11697 = true;\n    }\n    _11700 = _11699 * _11711;\n    float _6443 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6443 != 0.0)\n    {\n        vec3 _6458 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6458;\n        if (dot(_6458, _6458) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6470 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6470.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6470.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6470.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6474 = t;\n        vec3 _6475 = normalize(_6474);\n        t = _6475;\n        vec3 _6500 = normalize((_6475 * cos(s.anisotropy_rotation)) + ((cross(n, _6475) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11714 = _6500;\n        _11715 = cross(n, _6500);\n        float _6510 = roughness * roughness;\n        float _6516 = mix(_6510, 1.0, _6443 * _6443);\n        bool _6518 = _6443 > 0.0;\n        _11716 = _6518 ? _6516 : _6510;\n        _11717 = _6518 ? _6510 : _6516;\n        _11713 = _6443;\n        _11697 = true;\n    }\n    float _6535 = clamp(s.hair, 0.0, 1.0);\n    if (_6535 > 0.0)\n    {\n        vec3 _6550 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6550;\n        if (dot(_6550, _6550) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6561 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6561.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6561.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6561.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6565 = t_1;\n        vec3 _6566 = normalize(_6565);\n        t_1 = _6566;\n        vec3 _6575 = cross(n, _6566) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11720 = normalize((t_1 * s.hair_flow.x) + (_6575 * s.hair_flow.y));\n        }\n        else\n        {\n            _11720 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6575 * sin(s.anisotropy_rotation)));\n        }\n        _11718 = true;\n        _11719 = _6535;\n        _11721 = clamp(s.hair_shift, -1.0, 1.0);\n        _11722 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11723 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11724 = clamp(s.hair_wrap, 0.0, 1.0) * _6535;\n        _11697 = true;\n    }\n    return FaLayers(_11697, _11698, _11699, _11700, _11701, _11702, _11703, _11704, i.world_normal, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6098 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6101 = _6098.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6101 * _6101, exp2((-9.27999973297119140625) * ndv)) * _6101) + _6098.y)) + _6098.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5679 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5686 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5693 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5699 = dot(bx.xyz, d);\n    float _5703 = dot(by.xyz, d);\n    float _5707 = dot(bz.xyz, d);\n    float _5713;\n    if (_5699 > 9.9999999747524270787835121154785e-07)\n    {\n        _5713 = (1.0 - _5679) / _5699;\n    }\n    else\n    {\n        float _5727;\n        if (_5699 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5727 = ((-1.0) - _5679) / _5699;\n        }\n        else\n        {\n            _5727 = 1000000015047466219876688855040.0;\n        }\n        _5713 = _5727;\n    }\n    float tx = _5713;\n    float _5744;\n    if (_5703 > 9.9999999747524270787835121154785e-07)\n    {\n        _5744 = (1.0 - _5686) / _5703;\n    }\n    else\n    {\n        float _5757;\n        if (_5703 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5757 = ((-1.0) - _5686) / _5703;\n        }\n        else\n        {\n            _5757 = 1000000015047466219876688855040.0;\n        }\n        _5744 = _5757;\n    }\n    float ty = _5744;\n    float _5773;\n    if (_5707 > 9.9999999747524270787835121154785e-07)\n    {\n        _5773 = (1.0 - _5693) / _5707;\n    }\n    else\n    {\n        float _5786;\n        if (_5707 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5786 = ((-1.0) - _5693) / _5707;\n        }\n        else\n        {\n            _5786 = 1000000015047466219876688855040.0;\n        }\n        _5773 = _5786;\n    }\n    float _5798 = tx;\n    float _5801 = (_5798 > 0.0) ? _5798 : 1000000015047466219876688855040.0;\n    tx = _5801;\n    float _5802 = ty;\n    float _5805 = (_5802 > 0.0) ? _5802 : 1000000015047466219876688855040.0;\n    ty = _5805;\n    float _5815 = min(_5801, min(_5805, (_5773 > 0.0) ? _5773 : 1000000015047466219876688855040.0));\n    if (_5815 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5831 = (fa_world_pos + (d * _5815)) - posw.xyz;\n    vec3 _5836;\n    if (dot(_5831, _5831) > 1.0000000133514319600180897396058e-10)\n    {\n        _5836 = normalize(_5831);\n    }\n    else\n    {\n        _5836 = d;\n    }\n    return _5836;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5545;\n    if (lv == 0)\n    {\n        _5545 = 0.0;\n    }\n    else\n    {\n        _5545 = res + 2.0;\n    }\n    float _5555;\n    if (lv == 0)\n    {\n        _5555 = 0.0;\n    }\n    else\n    {\n        _5555 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5545, _5555)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5601;\n    if (res > 64.5)\n    {\n        _5601 = 5.0;\n    }\n    else\n    {\n        _5601 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5616 = clamp(rough, 0.0, 1.0) * (_5601 - 1.0);\n    int _5623 = int(min(floor(_5616), _5601 - 2.0));\n    float _5628 = _5616 - float(_5623);\n    vec3 param = d;\n    vec2 _5632 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5623;\n    vec2 param_4 = _5632;\n    vec3 _5642 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5628 < 0.00200000009499490261077880859375)\n    {\n        return _5642;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5623 + 1;\n    vec2 param_8 = _5632;\n    return mix(_5642, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5628));\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5862 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5866 = _5862 > 0.0005000000237487256526947021484375;\n    bool _5872;\n    if (_5866)\n    {\n        _5872 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5872 = _5866;\n    }\n    if (_5872)\n    {\n        float _5878 = rough * rough;\n        float _5907 = 0.60000002384185791015625 * _5878;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5878)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5907, 0.0500000007450580596923828125 + _5907, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5878 * 0.60000002384185791015625)) * _5862;\n    }\n    vec4 _5972;\n    vec4 _5993;\n    vec4 _6007;\n    vec4 _6021;\n    vec4 _6035;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5862;\n        bool _5962;\n        if (_5866)\n        {\n            _5962 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5962 = _5866;\n        }\n        bool run = _5962;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5972 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5972 = fa_mesh_fs_params[47];\n            }\n            origin = _5972.xy;\n            res = _5972.z;\n            wgt = _5972.w;\n            run = _5972.w > 0.0;\n            if (t == 1)\n            {\n                _5993 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5993 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6007 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6007 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6021 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6021 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6035 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6035 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5993;\n                vec4 param_2 = _6007;\n                vec4 param_3 = _6021;\n                vec4 param_4 = _6035;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6654 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6654, _6654) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6654), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6682;\n            if (L.aniso >= 0.0)\n            {\n                _6682 = L.b;\n            }\n            else\n            {\n                _6682 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6682, v), _6682), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6713 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6713.x) + (vec3(L.f90) * _6713.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6783 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6783.x) + _6783.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6844 = clamp(s.metallic, 0.0, 1.0);\n    float _6848 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _6859 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _6859;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _6844;\n    float param_5 = _6848;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_6844));\n    FaLayers _6876 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6876;\n    vec3 param_8 = _6859;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _6848;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7587 = fa_light_unshadowed(param, param_1);\n        float _7595 = dot(_7587.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_7595 > bestPower)\n        {\n            bestPower = _7595;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7624 = fa_light(param_2, param_3);\n        float _7632;\n        if (dot(s.normal, _7624.direction) > 0.5)\n        {\n            _7632 = 1.0;\n        }\n        else\n        {\n            _7632 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _7624.color) * _7632);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4703 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4706;\n            if (_4703 == 0)\n            {\n                _4706 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4714;\n                if (_4703 == 1)\n                {\n                    _4714 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4722;\n                    if (_4703 == 2)\n                    {\n                        _4722 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4730;\n                        if (_4703 == 3)\n                        {\n                            _4730 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4740 = bvec3(_4703 == 4);\n                            _4730 = vec3(_4740.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4740.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4740.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4722 = _4730;\n                    }\n                    _4714 = _4722;\n                }\n                _4706 = _4714;\n            }\n            paint = mix(_4706, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4762 = int(fa_shadows[25].x + 0.5);\n    float _4772 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4775 = _4762 > 0;\n    bool _4784;\n    if (_4775)\n    {\n        int param = _4762 - 1;\n        _4784 = _4772 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4784 = _4775;\n    }\n    if (_4784)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4788 = _4762 > 1;\n        bool _4795;\n        if (_4788)\n        {\n            _4795 = _4772 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4795 = _4788;\n        }\n        if (_4795)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4799 = _4762 > 2;\n        bool _4806;\n        if (_4799)\n        {\n            _4806 = _4772 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4806 = _4799;\n        }\n        if (_4806)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4810 = _4762 > 3;\n        bool _4817;\n        if (_4810)\n        {\n            _4817 = _4772 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4817 = _4810;\n        }\n        if (_4817)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10941 = int(fa_pv_info.x + 0.5);\n    vec3 _10945;\n    if (_10941 == 0)\n    {\n        _10945 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10952;\n        if (_10941 == 1)\n        {\n            _10952 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10962 = bvec3(_10941 == 2);\n            _10952 = vec3(_10962.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10962.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10962.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10945 = _10952;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10945 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8117 = ivec2(frag) & ivec2(3);\n    int _8120 = _8117.x;\n    int _8123 = _8117.y;\n    int _8124 = _8123 & 1;\n    int _8137 = _8123 >> 1;\n    return (float((4 * ((2 * ((_8120 & 1) ^ _8124)) + _8124)) + ((2 * ((_8120 >> 1) ^ _8137)) + _8137)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8160 = fa_mesh_fs_params[55].z > 0.5;\n    if (_8160)\n    {\n        vec3 param = c;\n        vec3 _8165 = fa_linear_to_srgb(param);\n        c = _8165;\n    }\n    float _8170 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _8175;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _8185;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _8185 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _8185 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8185, 0.0);\n        _8175 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8175 = 0.5;\n    }\n    c = floor((c * _8170) + vec3(_8175)) / vec3(_8170);\n    if (_8160)\n    {\n        vec3 param_2 = c;\n        vec3 _8215 = fa_srgb_to_linear(param_2);\n        c = _8215;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11468 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11468 = -_11468;\n    }\n    vec2 param = fa_uv;\n    vec2 _11017 = fa_retro_uv(param);\n    bool _11024 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11032;\n    if (_11024)\n    {\n        _11032 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11032 = _11024;\n    }\n    vec4 _11033;\n    if (_11032)\n    {\n        _11033 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11033 = fa_mesh_fs_params[0];\n    }\n    vec3 _11045 = normalize(_11033.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11468, fa_world_tangent, _11017, fa_vertex_color, _11045, gl_FrontFacing);\n    Surface _11053 = fa_standard_surface(param_2);\n    vec3 _11499 = _11053.albedo;\n    float _11500 = _11053.alpha;\n    vec3 _11501 = _11053.normal;\n    float _11502 = _11053.metallic;\n    float _11503 = _11053.roughness;\n    float _11504 = _11053.occlusion;\n    vec3 _11505 = _11053.emission;\n    float _11506 = _11053.clearcoat;\n    float _11507 = _11053.clearcoat_roughness;\n    vec3 _11508 = _11053.sheen_color;\n    float _11509 = _11053.sheen_roughness;\n    float _11510 = _11053.anisotropy;\n    float _11511 = _11053.anisotropy_rotation;\n    float _11512 = _11053.specular;\n    float _11513 = _11053.ior;\n    vec3 _11514 = _11053.specular_color;\n    float _11515 = _11053.transmission;\n    float _11516 = _11053.thickness;\n    vec3 _11517 = _11053.attenuation_color;\n    float _11518 = _11053.attenuation_distance;\n    float _11519 = _11053.hair;\n    float _11520 = _11053.hair_shift;\n    float _11521 = _11053.hair_secondary_shift;\n    vec3 _11522 = _11053.hair_secondary_color;\n    float _11523 = _11053.hair_wrap;\n    vec2 _11524 = _11053.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11468, fa_world_tangent, _11017, fa_vertex_color, _11045, gl_FrontFacing);\n    Surface param_4 = _11053;\n    surface(param_3, param_4);\n    _11499 = param_4.albedo;\n    _11500 = param_4.alpha;\n    _11501 = param_4.normal;\n    _11502 = param_4.metallic;\n    _11503 = param_4.roughness;\n    _11504 = param_4.occlusion;\n    _11505 = param_4.emission;\n    _11506 = param_4.clearcoat;\n    _11507 = param_4.clearcoat_roughness;\n    _11508 = param_4.sheen_color;\n    _11509 = param_4.sheen_roughness;\n    _11510 = param_4.anisotropy;\n    _11511 = param_4.anisotropy_rotation;\n    _11512 = param_4.specular;\n    _11513 = param_4.ior;\n    _11514 = param_4.specular_color;\n    _11515 = param_4.transmission;\n    _11516 = param_4.thickness;\n    _11517 = param_4.attenuation_color;\n    _11518 = param_4.attenuation_distance;\n    _11519 = param_4.hair;\n    _11520 = param_4.hair_shift;\n    _11521 = param_4.hair_secondary_shift;\n    _11522 = param_4.hair_secondary_color;\n    _11523 = param_4.hair_wrap;\n    _11524 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11468;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11499 = param_7;\n    _11501 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11499, _11500, _11501, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509, _11510, _11511, _11512, _11513, _11514, _11515, _11516, _11517, _11518, _11519, _11520, _11521, _11522, _11523, _11524);\n        vec3 param_10 = _11468;\n        fa_apply_weather(param_9, param_10);\n        _11499 = param_9.albedo;\n        _11500 = param_9.alpha;\n        _11501 = param_9.normal;\n        _11502 = param_9.metallic;\n        _11503 = param_9.roughness;\n        _11504 = param_9.occlusion;\n        _11505 = param_9.emission;\n        _11506 = param_9.clearcoat;\n        _11507 = param_9.clearcoat_roughness;\n        _11508 = param_9.sheen_color;\n        _11509 = param_9.sheen_roughness;\n        _11510 = param_9.anisotropy;\n        _11511 = param_9.anisotropy_rotation;\n        _11512 = param_9.specular;\n        _11513 = param_9.ior;\n        _11514 = param_9.specular_color;\n        _11515 = param_9.transmission;\n        _11516 = param_9.thickness;\n        _11517 = param_9.attenuation_color;\n        _11518 = param_9.attenuation_distance;\n        _11519 = param_9.hair;\n        _11520 = param_9.hair_shift;\n        _11521 = param_9.hair_secondary_shift;\n        _11522 = param_9.hair_secondary_color;\n        _11523 = param_9.hair_wrap;\n        _11524 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11499;\n    }\n    else\n    {\n        vec3 _11104 = _11501;\n        vec3 _11105 = normalize(_11104);\n        bool _11111 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11117;\n        if (_11111)\n        {\n            _11117 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11117 = _11111;\n        }\n        if (_11117)\n        {\n            vec3 param_11 = _11105;\n            vec3 param_12 = _11045;\n            fa_pv_apply(param_11, param_12);\n        }\n        _11501 = _11105;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _11468, fa_world_tangent, _11017, fa_vertex_color, _11045, gl_FrontFacing);\n        Surface param_14 = Surface(_11499, _11500, _11105, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509, _11510, _11511, _11512, _11513, _11514, _11515, _11516, _11517, _11518, _11519, _11520, _11521, _11522, _11523, _11524);\n        vec3 _11132 = lighting(param_13, param_14);\n        result = _11132;\n    }\n    vec3 _11136 = result;\n    vec3 _11137 = _11136 + _11505;\n    result = _11137;\n    vec3 param_15 = _11137;\n    vec3 param_16 = fa_world_pos;\n    vec3 _11143 = fa_shadow_debug(param_15, param_16);\n    result = _11143;\n    vec3 param_17 = _11143;\n    result = fa_pv_debug(param_17);\n    bool _11149 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11156;\n    if (!_11149)\n    {\n        _11156 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11156 = _11149;\n    }\n    if (_11156)\n    {\n        bool _11172;\n        if (_11024)\n        {\n            _11172 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11172 = _11024;\n        }\n        vec4 _11173;\n        if (_11172)\n        {\n            _11173 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11173 = fa_mesh_fs_params[0];\n        }\n        vec3 _11183 = fa_world_pos - _11173.xyz;\n        float _11189 = dot(_11183, fa_mesh_fs_params[9].xyz);\n        bool _11193 = fa_mesh_fs_params[9].w > 0.5;\n        float _11194;\n        if (_11193)\n        {\n            _11194 = _11189;\n        }\n        else\n        {\n            _11194 = length(_11183);\n        }\n        float _11206 = _11194 - fa_mesh_fs_params[8].x;\n        if (_11206 > 0.0)\n        {\n            float _11215 = fa_mesh_fs_params[7].w * _11206;\n            float tau = _11215 * _11215;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11231;\n                if (_11193)\n                {\n                    _11231 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11189);\n                }\n                else\n                {\n                    bool _11251;\n                    if (_11024)\n                    {\n                        _11251 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11251 = _11024;\n                    }\n                    vec4 _11252;\n                    if (_11251)\n                    {\n                        _11252 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11252 = fa_mesh_fs_params[0];\n                    }\n                    _11231 = _11252.y;\n                }\n                float _11271 = mix(_11231, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11194, 0.0, 1.0));\n                float _11275 = fa_world_pos.y - _11271;\n                float _11280 = _11271 - fa_mesh_fs_params[8].z;\n                float _11285 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11288 = _11280 <= 0.0;\n                bool _11289 = !_11288;\n                bool _11295;\n                if (_11289)\n                {\n                    _11295 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11295 = _11288;\n                }\n                float _11296;\n                if (_11295)\n                {\n                    _11296 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11296 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11280, 80.0));\n                }\n                bool _11323;\n                if (_11289)\n                {\n                    _11323 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11323 = _11288;\n                }\n                float _11324;\n                if (_11323)\n                {\n                    _11324 = fa_mesh_fs_params[8].y * _11280;\n                }\n                else\n                {\n                    _11324 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11280, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11349 = _11285 <= 0.0;\n                bool _11356;\n                if (!_11349)\n                {\n                    _11356 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11356 = _11349;\n                }\n                float _11357;\n                if (_11356)\n                {\n                    _11357 = fa_mesh_fs_params[8].y * _11285;\n                }\n                else\n                {\n                    _11357 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11285, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11384;\n                if (abs(_11275) < 0.001000000047497451305389404296875)\n                {\n                    _11384 = _11296;\n                }\n                else\n                {\n                    _11384 = (_11357 - _11324) / _11275;\n                }\n                tau += (_11206 * max(_11384, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11194 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_18 = result;\n        vec3 _11454 = fa_retro_depth(param_18);\n        result = _11454;\n    }\n    fa_frag_color = vec4(result, _11500);\n}\n\n",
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
            "inst_name": "_743",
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
            "inst_name": "_2419",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7638",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 10,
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
            "inst_name": "_743",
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
            "inst_name": "_2419",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7638",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_743",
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
            "inst_name": "_2419",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7638",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_743",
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
            "inst_name": "_2419",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7638",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
