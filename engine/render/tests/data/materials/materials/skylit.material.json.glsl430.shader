{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6369[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[71];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8070;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8070 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8070 = uv;\n    }\n    return _8070;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1654 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1661;\n    if (!_1654)\n    {\n        _1661 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1661 = _1654;\n    }\n    bool _1669;\n    if (!_1661)\n    {\n        _1669 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1669 = _1661;\n    }\n    bool _1676;\n    if (!_1669)\n    {\n        _1676 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1676 = _1669;\n    }\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    if (_1683)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1693 = vec4(world_pos, 1.0);\n    float _1699 = dot(fa_mesh_fs_params[16], _1693);\n    if (!(_1699 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1721 = vec2(dot(fa_mesh_fs_params[14], _1693), dot(fa_mesh_fs_params[15], _1693)) / vec2(_1699);\n    int _1725 = int(fa_mesh_fs_params[18].x);\n    int _1729 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1729) + clamp(int(floor(((_1721.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1729 - 1)) * _1725)) + clamp(int(floor(((_1721.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1725 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1805 = fa_cluster_texel(param);\n    return ivec2(int(_1805.x), int(_1805.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7387 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7390 = fwidth(_7387);\n    bool _7393 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7400;\n    if (!_7393)\n    {\n        _7400 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7400 = _7393;\n    }\n    if (_7400)\n    {\n        fa_rt_slope = min(1.5 * _7390, 0.100000001490116119384765625 * _7387);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7415 = fa_cluster_lookup(param);\n    fa_cl_slot = _7415.x;\n    fa_cl_local = _7415.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _7648;\n    if (info.x < 0.0)\n    {\n        _7648 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7648 = info.x;\n    }\n    int _7659 = int(_7648);\n    int param = _7659 + (level >> 1);\n    vec4 _7666 = fa_vt_texel(param);\n    vec2 _7671;\n    if ((level & 1) == 0)\n    {\n        _7671 = _7666.xy;\n    }\n    else\n    {\n        _7671 = _7666.zw;\n    }\n    vec2 _7689 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _7692 = fract(uv);\n    vec2 _7706 = min(floor((_7692 * _7689) * vec2(0.0078125)), ceil(_7689 * vec2(0.0078125)) - vec2(1.0));\n    int _7722 = (int(_7671.x) + (int(_7706.y) * int(_7671.y))) + int(_7706.x);\n    int param_1 = (_7659 + 8) + (_7722 >> 2);\n    vec4 _7730 = fa_vt_texel(param_1);\n    int _7733 = _7722 & 3;\n    float _7737;\n    if (_7733 == 0)\n    {\n        _7737 = _7730.x;\n    }\n    else\n    {\n        float _7745;\n        if (_7733 == 1)\n        {\n            _7745 = _7730.y;\n        }\n        else\n        {\n            float _7753;\n            if (_7733 == 2)\n            {\n                _7753 = _7730.z;\n            }\n            else\n            {\n                _7753 = _7730.w;\n            }\n            _7745 = _7753;\n        }\n        _7737 = _7745;\n    }\n    float _7767 = max(_7737 - 1.0, 0.0);\n    float _7772 = floor(_7767 * 0.000244140625);\n    float _7777 = _7767 - (_7772 * 4096.0);\n    float _7781 = floor(_7777 * 0.015625);\n    vec2 _7797 = max(floor(info.yz * exp2(-_7772)), vec2(1.0));\n    return vec4((((vec2(_7777 - (_7781 * 64.0), _7781) * 136.0) + vec2(4.0)) + clamp((_7692 * _7797) - (min(floor(_7706 * exp2(float(level) - _7772)), ceil(_7797 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _7797 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _7850 = dx * info.yz;\n    vec2 _7855 = dy * info.yz;\n    float _7859 = dot(_7850, _7850);\n    float _7863 = dot(_7855, _7855);\n    float _7884 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7893 = clamp((0.5 * log2(max(max(min(_7859, _7863), max(_7859, _7863) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _7884);\n    float _7896 = floor(_7893);\n    weight = _7893 - _7896;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_7896);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_7896 + 1.0, _7884));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _7923 = dx * tap.zw;\n    vec2 _7928 = dy * tap.zw;\n    float _7936 = max(length(_7923), length(_7928)) * side;\n    float _7940;\n    if (_7936 > 4.0)\n    {\n        _7940 = 4.0 / _7936;\n    }\n    else\n    {\n        _7940 = 1.0;\n    }\n    return vec4(_7923 * _7940, _7928 * _7940);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _7982 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _7988 = min(_7982, vec2(128.0) - _7982);\n    vec3 _8001 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _8009 = bvec3(min(_7988.x, _7988.y) < 2.0);\n    return vec4(vec3(_8009.x ? vec3(0.0).x : _8001.x, _8009.y ? vec3(0.0).y : _8001.y, _8009.z ? vec3(0.0).z : _8001.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8054 = fa_linear_to_srgb(param);\n        c = _8054;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8062 = fa_srgb_to_linear(param_1);\n            c = _8062;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _519;\n    if (i.front_facing)\n    {\n        _519 = i.world_normal;\n    }\n    else\n    {\n        _519 = -i.world_normal;\n    }\n    vec3 _543 = normalize(i.world_tangent.xyz - (_519 * dot(_519, i.world_tangent.xyz)));\n    vec3 _570 = normalize(((_543 * m.x) + ((cross(_519, _543) * i.world_tangent.w) * m.y)) + (_519 * m.z));\n    vec3 _573;\n    if (i.front_facing)\n    {\n        _573 = _570;\n    }\n    else\n    {\n        _573 = -_570;\n    }\n    return _573;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8199 = dFdx(i.uv);\n    vec2 _8203 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8199;\n        vec2 param_3 = _8203;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8199;\n        vec2 param_9 = _8203;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _8243 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8199;\n        vec2 param_13 = _8203;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _8254 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8243.xy, _8243.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8254.xy, _8254.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8313 = fa_tex_fix(param_21, param_22);\n    vec4 _11736 = base_t;\n    _11736.x = _8313.x;\n    _11736.y = _8313.y;\n    _11736.z = _8313.z;\n    base_t = _11736;\n    vec4 _8327 = (_11736 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11431 = i.world_normal;\n    vec2 _11454 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8347 = dFdx(i.uv);\n        vec2 _8351 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8347;\n            vec2 param_26 = _8351;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8347;\n            vec2 param_32 = _8351;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _8390 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8347;\n            vec2 param_36 = _8351;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _8401 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8390.xy, _8390.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8401.xy, _8401.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _8460 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_8460 * 2.0) - vec3(1.0);\n        bool _8467 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8474;\n        if (_8467)\n        {\n            _8474 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8474 = _8467;\n        }\n        if (_8474)\n        {\n            _11454 = m.xy;\n        }\n        else\n        {\n            vec3 _8483 = m;\n            vec2 _8485 = _8483.xy * fa_mesh_fs_params[6].x;\n            vec3 _11745 = _8483;\n            _11745.x = _8485.x;\n            _11745.y = _8485.y;\n            m = _11745;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _11745;\n            _11431 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _8499 = dFdx(i.uv);\n    vec2 _8503 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _8499;\n        vec2 param_51 = _8503;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _8499;\n        vec2 param_57 = _8503;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _8542 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _8499;\n        vec2 param_61 = _8503;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _8553 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _8542.xy, _8542.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _8553.xy, _8553.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _8611 = fa_tex_fix(param_69, param_70);\n    vec4 _11749 = mrt;\n    _11749.x = _8611.x;\n    _11749.y = _8611.y;\n    _11749.z = _8611.z;\n    mrt = _11749;\n    vec2 _8635 = dFdx(i.uv);\n    vec2 _8639 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _8635;\n        vec2 param_74 = _8639;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _8635;\n        vec2 param_80 = _8639;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _8678 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _8635;\n        vec2 param_84 = _8639;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _8689 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _8678.xy, _8678.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _8689.xy, _8689.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _8748 = fa_tex_fix(param_92, param_93);\n    vec2 _8760 = dFdx(i.uv);\n    vec2 _8764 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _8760;\n        vec2 param_97 = _8764;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _8760;\n        vec2 param_103 = _8764;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _8803 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _8760;\n        vec2 param_107 = _8764;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _8814 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8803.xy, _8803.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8814.xy, _8814.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _8878 = fa_tex_fix(param_115, param_116);\n    float _11436 = fa_mesh_fs_params[20].x;\n    float _11437 = fa_mesh_fs_params[20].y;\n    float _11440 = fa_mesh_fs_params[20].z;\n    float _11439 = fa_mesh_fs_params[21].w;\n    float _11442 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11436 *= _8748.y;\n            _11437 *= _8748.z;\n            _11439 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11440 *= mrt.x;\n            _11442 *= mrt.w;\n        }\n    }\n    return Surface(_8327.xyz, _8327.w, _11431, clamp(fa_mesh_fs_params[5].x * _8611.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8611.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8748.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8878), _11436, _11437, fa_mesh_fs_params[21].xyz, _11439, _11440, fa_mesh_fs_params[20].w, _11442, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11454);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1885 = rect.zw - rect.xy;\n    vec2 _1889 = _1885 * atlas;\n    vec2 _1893 = ddx * _1889;\n    vec2 _1897 = ddy * _1889;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1885), clamp(0.5 * log2(max(max(dot(_1893, _1893), dot(_1897, _1897)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1930 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1937;\n    if (!_1930)\n    {\n        _1937 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1937 = _1930;\n    }\n    if (_1937)\n    {\n        return;\n    }\n    vec3 _1943 = dFdx(world_pos);\n    vec3 _1946 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1950 = fa_cluster_texel(param);\n    int _1954 = int(_1950.w);\n    if (_1954 < 1)\n    {\n        return;\n    }\n    int _1964 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1964;\n    vec4 _1968 = fa_light_texel(param_1);\n    vec2 _1971 = _1968.yz;\n    int _1975 = int(_1968.w);\n    int param_2 = _1964 + 1;\n    vec4 _1980 = fa_light_texel(param_2);\n    float _1981 = _1980.x;\n    int _1987 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1991 = int(_1950.z);\n    vec3 _2256;\n    for (int k = 0; k < _1954; k++)\n    {\n        int _2004 = _1991 + k;\n        int param_3 = _1975 + (_2004 >> 2);\n        int _2021 = (_1964 + 2) + (int(fa_light_texel(param_3)[_2004 & 3]) * 7);\n        int param_4 = _2021 + 6;\n        vec4 _2026 = fa_light_texel(param_4);\n        if (((int(_2026.w + 0.5) >> _1987) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2021;\n        vec4 _2041 = fa_light_texel(param_5);\n        int param_6 = _2021 + 1;\n        vec4 _2046 = fa_light_texel(param_6);\n        int param_7 = _2021 + 2;\n        vec4 _2051 = fa_light_texel(param_7);\n        vec3 _2054 = _2041.xyz;\n        float _2059 = dot(_2054, world_pos) + _2041.w;\n        vec3 _2061 = _2046.xyz;\n        float _2066 = dot(_2061, world_pos) + _2046.w;\n        vec3 _2068 = _2051.xyz;\n        float _2073 = dot(_2068, world_pos) + _2051.w;\n        bool _2078 = abs(_2059) > 0.5;\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2066) > 0.5;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        bool _2094;\n        if (!_2086)\n        {\n            _2094 = abs(_2073) > 0.5;\n        }\n        else\n        {\n            _2094 = _2086;\n        }\n        if (_2094)\n        {\n            continue;\n        }\n        float _2109 = clamp(dot(geo_normal, normalize(_2068)) * _2026.z, 0.0, 1.0);\n        if (_2109 <= 0.0)\n        {\n            continue;\n        }\n        float _2129 = (clamp((0.5 - abs(_2073)) * 10.0, 0.0, 1.0) * _2109) * _2026.x;\n        vec2 _2137 = vec2(_2059 + 0.5, 0.5 - _2066);\n        vec2 _2147 = vec2(dot(_2054, _1943), dot(_2061, _1943));\n        vec2 _2157 = vec2(dot(_2054, _1946), dot(_2061, _1946));\n        int param_8 = _2021 + 5;\n        vec4 _2162 = fa_light_texel(param_8);\n        int param_9 = _2021 + 3;\n        vec4 _2167 = fa_light_texel(param_9);\n        int param_10 = _2021 + 4;\n        vec4 _2172 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2162.xyz;\n        bool _2182 = _2167.z > _2167.x;\n        if (_2182)\n        {\n            vec4 param_11 = _2167;\n            vec2 param_12 = _2137;\n            vec2 param_13 = _1971;\n            vec2 param_14 = _2147;\n            vec2 param_15 = _2157;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1981 > 0.5) && (_1981 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2208 = fa_dc_to_linear(param_16);\n                vec4 _11532 = tx;\n                _11532.x = _2208.x;\n                _11532.y = _2208.y;\n                _11532.z = _2208.z;\n                tx = _11532;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2129 * tex_a) * _2162.w, 0.0, 1.0)));\n        if (_2172.z > _2172.x)\n        {\n            vec4 param_17 = _2172;\n            vec2 param_18 = _2137;\n            vec2 param_19 = _1971;\n            vec2 param_20 = _2147;\n            vec2 param_21 = _2157;\n            vec4 _2252 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1981 > 1.5)\n            {\n                vec3 param_22 = _2252.xyz;\n                vec3 _2262 = fa_dc_to_srgb(param_22);\n                _2256 = _2262;\n            }\n            else\n            {\n                _2256 = _2252.xyz;\n            }\n            vec3 _2271 = (_2256 * 2.0) - vec3(1.0);\n            vec2 _2276 = _2271.xy * _2026.y;\n            vec3 _2298 = (normalize(_2054) * _2276.x) + (normalize(_2061) * _2276.y);\n            vec3 _2301 = normalize(normal);\n            normal = normalize(mix(_2301, normalize((_2301 * max(_2271.z, 0.0500000007450580596923828125)) + (_2298 - (_2301 * dot(_2301, _2298)))), vec3(clamp(_2129 * (_2182 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9209 = ix < org.x;\n    bool _9218;\n    if (!_9209)\n    {\n        _9218 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9218 = _9209;\n    }\n    bool _9226;\n    if (!_9218)\n    {\n        _9226 = iz < org.y;\n    }\n    else\n    {\n        _9226 = _9218;\n    }\n    bool _9235;\n    if (!_9226)\n    {\n        _9235 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9235 = _9226;\n    }\n    if (_9235)\n    {\n        return 0.0;\n    }\n    int _9245 = ((ix & 31) * 32) + (iz & 31);\n    int _9250 = base + (_9245 >> 2);\n    vec4 _9261 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9250 & 1023, _9250 >> 10), 0);\n    int _9264 = _9245 & 3;\n    float _9268;\n    if (_9264 == 0)\n    {\n        _9268 = _9261.x;\n    }\n    else\n    {\n        float _9276;\n        if (_9264 == 1)\n        {\n            _9276 = _9261.y;\n        }\n        else\n        {\n            float _9284;\n            if (_9264 == 2)\n            {\n                _9284 = _9261.z;\n            }\n            else\n            {\n                _9284 = _9261.w;\n            }\n            _9276 = _9284;\n        }\n        _9268 = _9276;\n    }\n    return float(y < (_9268 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[67].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9314 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9319 = _9314.xz - vec2(0.5);\n    vec2 _9322 = floor(_9319);\n    vec2 _9326 = _9319 - _9322;\n    int _9330 = int(_9322.x);\n    int _9334 = int(_9322.y);\n    int _9338 = int(fa_mesh_fs_params[67].x);\n    ivec2 _9346 = ivec2(int(fa_mesh_fs_params[67].y), int(fa_mesh_fs_params[67].z));\n    int param = _9330;\n    int param_1 = _9334;\n    float _9354 = _9314.y;\n    float param_2 = _9354;\n    int param_3 = _9338;\n    ivec2 param_4 = _9346;\n    int _9362 = _9330 + 1;\n    int param_5 = _9362;\n    int param_6 = _9334;\n    float param_7 = _9354;\n    int param_8 = _9338;\n    ivec2 param_9 = _9346;\n    int _9376 = _9334 + 1;\n    int param_10 = _9330;\n    int param_11 = _9376;\n    float param_12 = _9354;\n    int param_13 = _9338;\n    ivec2 param_14 = _9346;\n    int param_15 = _9362;\n    int param_16 = _9376;\n    float param_17 = _9354;\n    int param_18 = _9338;\n    ivec2 param_19 = _9346;\n    float _9406 = _9326.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9406), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9406), _9326.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[68].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8996 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9006 = _8996 + vec3(dot(_8996, _8996.yzx + vec3(33.3300018310546875)));\n    return fract((_9006.x + _9006.y) * _9006.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9020 = floor(p);\n    vec2 _9023 = fract(p);\n    vec2 _9031 = (_9023 * _9023) * (vec2(3.0) - (_9023 * 2.0));\n    vec2 _9036 = mod(_9020, vec2(period));\n    vec2 _9043 = mod(_9020 + vec2(1.0), vec2(period));\n    vec2 param = _9036;\n    vec2 param_1 = vec2(_9043.x, _9036.y);\n    float _9055 = _9031.x;\n    vec2 param_2 = vec2(_9036.x, _9043.y);\n    vec2 param_3 = _9043;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9055), mix(fa_hash21(param_2), fa_hash21(param_3), _9055), _9031.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9098 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9098 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9106 = xz * 3.0;\n    vec2 _9112 = mod(floor(_9106), vec2(3840.0));\n    vec2 param = _9112 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9130 = fract(_9106) - vec2(0.5);\n    vec2 param_1 = _9112 + vec2(3.0);\n    vec2 param_2 = _9112 + vec2(29.0);\n    vec2 _9148 = _9130 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9112 + vec2(17.0);\n    float _9160 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9163 = length(_9148);\n    float _9168 = _9163 - (_9160 * 0.3499999940395355224609375);\n    return (_9148 / vec2(max(_9163, 9.9999997473787516355514526367188e-05))) * ((sin(_9168 * 70.0) * (((1.0 - _9160) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9168)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9130.x), abs(_9130.y))))) * _9098);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9422 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9422;\n    float _9426 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9426;\n    float _9430 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9430;\n    if (((_9422 <= 0.0) && (_9426 <= 0.0)) && (_9430 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9448 = 1.0 - fa_shelter(param);\n    float _9450 = wet;\n    float _9451 = _9450 * _9448;\n    wet = _9451;\n    float _9453 = snow;\n    float _9454 = _9453 * _9448;\n    snow = _9454;\n    float _9456 = pud;\n    float _9457 = _9456 * _9448;\n    pud = _9457;\n    if (((_9451 <= 0.0) && (_9454 <= 0.0)) && (_9457 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9472 = s.normal;\n    float _9476 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9472).y);\n    float _9479 = s.metallic;\n    float _9481 = 1.0 - clamp(_9479, 0.0, 1.0);\n    float _9485 = 1.0 - _9476;\n    float _9486 = wet * _9485;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9486) * _9481));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9486);\n    float _9509 = (0.300000011920928955078125 * _9486) * _9481;\n    if (_9509 > s.clearcoat)\n    {\n        s.clearcoat = _9509;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9522;\n    if (pud > 0.0)\n    {\n        _9522 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9522 = 0.0;\n    }\n    if (_9522 > 0.0)\n    {\n        vec2 _9540 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9540 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9540 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9574 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9522) * _9485;\n        if (_9574 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9574));\n            float _9589 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9589 > 0.0)\n            {\n                vec2 param_5 = _9540;\n                float param_6 = _9589;\n                float param_7 = fa_footprint;\n                vec2 _9601 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9601.x, 0.0, _9601.y) * _9574);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9574));\n            s.metallic *= (1.0 - _9574);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9574);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9574);\n            s.clearcoat = max(s.clearcoat, _9574);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9476 * 0.949999988079071044921875));\n    s.metallic *= _9485;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9476);\n    s.clearcoat *= _9485;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5454 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5454;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6106 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6111 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6106 > 0.0005000000237487256526947021484375)\n    {\n        if (_6111)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6106;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6106;\n        }\n    }\n    bool _6161 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6161)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6192 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6192)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6111 || _6161) || _6192)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5474 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5477 = _5474.x;\n    float _5479 = _5474.z;\n    vec2 e = vec2(_5477, _5479);\n    if (_5474.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5479)) * ((_5477 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5477)) * ((_5479 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9690 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9695 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9700 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9705 = fa_light_texel(param_3);\n    bool _9708 = _9705.z < 0.5;\n    bool _9716;\n    if (!_9708)\n    {\n        _9716 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9716 = _9708;\n    }\n    if (_9716)\n    {\n        return vec3(0.0);\n    }\n    float _9723 = max(_9690.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9726 = _9695.xyz;\n    vec3 _9730 = _9690.xyz;\n    vec3 _9734 = (fa_world_pos - _9730) / vec3(_9723);\n    vec3 _9743 = min(_9734 + vec3(0.5), (_9726 - vec3(0.5)) - _9734);\n    float _9752 = min(_9743.x, min(_9743.y, _9743.z));\n    if (!(_9752 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9767 = _9726 - vec3(1.0);\n    vec3 _9768 = clamp(_9734, vec3(0.0), _9767);\n    vec3 _9776 = min(floor(_9768), max(_9726 - vec3(2.0), vec3(0.0)));\n    vec3 _9780 = _9768 - _9776;\n    vec3 _9791 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9723));\n    int _9796 = int(_9700.y + 0.5);\n    float _9801 = 0.3257350027561187744140625 * n.y;\n    float _9805 = 0.3257350027561187744140625 * n.z;\n    float _9809 = 0.3257350027561187744140625 * n.x;\n    float _9816 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9823 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9832 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9839 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9852 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9859 = 8 + int(_9705.w);\n    float _9886;\n    float _9899;\n    float _9913;\n    for (int k = 0; k < _9859; k++)\n    {\n        float _9872 = float(k & 1);\n        float _9876 = float((k >> 1) & 1);\n        float _9880 = float((k >> 2) & 1);\n        if (_9872 > 0.5)\n        {\n            _9886 = _9780.x;\n        }\n        else\n        {\n            _9886 = 1.0 - _9780.x;\n        }\n        if (_9876 > 0.5)\n        {\n            _9899 = _9780.y;\n        }\n        else\n        {\n            _9899 = 1.0 - _9780.y;\n        }\n        if (_9880 > 0.5)\n        {\n            _9913 = _9780.z;\n        }\n        else\n        {\n            _9913 = 1.0 - _9780.z;\n        }\n        float _9923 = (_9886 * _9899) * _9913;\n        if (!(_9923 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9936 = min(_9776 + vec3(_9872, _9876, _9880), _9767);\n        int _9956 = int(((_9700.x + _9936.x) + (_9695.x * (_9936.y + (_9695.y * _9936.z)))) + 0.5);\n        vec2 _9970 = vec2(float(_9956 % _9796) * 10.0, 1024.0 + (float(_9956 / _9796) * 11.0));\n        vec2 param_4 = _9970 + vec2(9.5, 10.5);\n        vec4 _9978 = fa_gi_fetch(param_4);\n        bool _9981 = _9978.y < 0.5;\n        bool _9990;\n        if (!_9981)\n        {\n            _9990 = _9978.x > _9705.y;\n        }\n        else\n        {\n            _9990 = _9981;\n        }\n        if (_9990)\n        {\n            continue;\n        }\n        vec3 _10002 = _9791 - (_9730 + (_9936 * _9723));\n        float _10005 = length(_10002);\n        vec3 _10011 = _10002 / vec3(max(_10005, 9.9999997473787516355514526367188e-05));\n        float _10021 = max(9.9999997473787516355514526367188e-05, (dot(-_10011, n) + 1.0) * 0.5);\n        float w = _9923 * (_10021 * _10021);\n        vec3 param_5 = _10011;\n        vec2 param_6 = (_9970 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10040 = fa_gi_fetch(param_6);\n        float _10047 = _10005 / max(_9700.z, 9.9999997473787516355514526367188e-05);\n        float _10050 = _10040.x;\n        if (_10047 > _10050)\n        {\n            float _10063 = max(_10040.y - (_10050 * _10050), 0.0);\n            float _10068 = _10047 - _10050;\n            float _10077 = _10063 / max(_10063 + (_10068 * _10068), 9.9999999600419720025001879548654e-13);\n            w *= ((_10077 * _10077) * _10077);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9970 + vec2(0.5, 10.5);\n        vec2 param_8 = _9970 + vec2(1.5, 10.5);\n        vec2 param_9 = _9970 + vec2(2.5, 10.5);\n        vec2 param_10 = _9970 + vec2(3.5, 10.5);\n        vec2 param_11 = _9970 + vec2(4.5, 10.5);\n        vec2 param_12 = _9970 + vec2(5.5, 10.5);\n        vec2 param_13 = _9970 + vec2(6.5, 10.5);\n        vec2 param_14 = _9970 + vec2(7.5, 10.5);\n        vec2 param_15 = _9970 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9801)) + (fa_gi_fetch(param_9).xyz * _9805)) + (fa_gi_fetch(param_10).xyz * _9809)) + (fa_gi_fetch(param_11).xyz * _9816)) + (fa_gi_fetch(param_12).xyz * _9823)) + (fa_gi_fetch(param_13).xyz * _9832)) + (fa_gi_fetch(param_14).xyz * _9839)) + (fa_gi_fetch(param_15).xyz * _9852)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9752 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10202;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10202 = _9705.x;\n    }\n    else\n    {\n        _10202 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9700.w * _10202);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10223 = fa_mesh_fs_params[70].x > 0.0;\n    bool _10231;\n    if (_10223)\n    {\n        _10231 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _10231 = _10223;\n    }\n    vec4 _10232;\n    if (_10231)\n    {\n        _10232 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _10232 = fa_mesh_fs_params[0];\n    }\n    vec3 _10244 = normalize(_10232.xyz - fa_world_pos);\n    int _10249 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10254 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10254) && (k < 8); k++)\n    {\n        int param = _10249 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10244;\n        vec3 _10279 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10284 = param_3 * left;\n        acc += (_10279 * _10284);\n        left -= _10284;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10313 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10313;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10354 = vec4(fa_world_pos, 1.0);\n        vec2 _10373 = vec2(dot(fa_mesh_fs_params[26], _10354), dot(fa_mesh_fs_params[27], _10354)) / vec2(max(dot(fa_mesh_fs_params[28], _10354), 9.9999997473787516355514526367188e-05));\n        float _10382;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10382 = (_10373.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10382 = 0.5 - (_10373.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10373.x * 0.5) + 0.5, _10382) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6294 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6302 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6305 = int(_6294);\n    int _6308 = int(_6302);\n    float _6318 = _6302 - float(_6308);\n    int _6373 = (_6305 * 9) + _6308;\n    int _6393 = ((_6305 + 1) * 9) + _6308;\n    return mix(mix(_6369[_6373], _6369[_6373 + 1], _6318), mix(_6369[_6393], _6369[_6393 + 1], _6318), _6294 - float(_6305));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11255 = false;\n    float _11256 = 1.0;\n    float _11257 = 1.0;\n    float _11258 = 1.0;\n    float _11259 = 0.0;\n    float _11260 = 0.0;\n    float _11261 = 0.0;\n    float _11262 = 0.0;\n    float _11264 = 1.0;\n    bool _11265 = false;\n    vec3 _11266 = vec3(0.0);\n    float _11267 = 1.0;\n    float _11268 = 1.0;\n    float _11269 = 1.0;\n    float _11270 = 0.0;\n    float _11271 = 0.0;\n    vec3 _11272 = vec3(1.0, 0.0, 0.0);\n    vec3 _11273 = vec3(0.0, 0.0, 1.0);\n    float _11274 = 1.0;\n    float _11275 = 1.0;\n    bool _11276 = false;\n    float _11277 = 0.0;\n    vec3 _11278 = vec3(1.0, 0.0, 0.0);\n    float _11279 = 0.0;\n    float _11280 = 0.0;\n    vec3 _11281 = vec3(1.0);\n    float _11282 = 0.0;\n    float _6452 = clamp(s.specular, 0.0, 1.0);\n    float _6456 = clamp(s.ior, 1.0, 3.0);\n    bool _6461 = (_6452 != 1.0) || (_6456 != 1.5);\n    bool _6469;\n    if (!_6461)\n    {\n        _6469 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6469 = _6461;\n    }\n    if (_6469)\n    {\n        float _6477 = (_6456 - 1.0) / (_6456 + 1.0);\n        f0 = mix(min(vec3(_6477 * _6477) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6452, s.albedo, vec3(metallic));\n        _11256 = mix(_6452, 1.0, metallic);\n        _11255 = true;\n    }\n    float _6504 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6504 > 0.0)\n    {\n        float _6512 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11259 = _6504;\n        _11260 = _6512;\n        float _6519 = _6512 * _6512;\n        _11261 = _6519;\n        _11262 = _6519 * _6519;\n        float _6531 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11264 = _6531;\n        _11257 = 1.0 - (_6504 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6531, 0.0, 1.0), 5.0))));\n        _11255 = true;\n    }\n    vec3 _6550 = max(s.sheen_color, vec3(0.0));\n    float _6559 = max(_6550.x, max(_6550.y, _6550.z));\n    if (_6559 > 0.0)\n    {\n        float _6567 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11265 = true;\n        _11266 = _6550;\n        _11267 = _6567;\n        _11268 = _6567 * _6567;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6567;\n        float _6584 = fa_sheen_albedo(param, param_1);\n        _11270 = _6584;\n        _11269 = 1.0 - min(_6559 * _6584, 1.0);\n        _11255 = true;\n    }\n    _11258 = _11257 * _11269;\n    float _6603 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6603 != 0.0)\n    {\n        vec3 _6618 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6618;\n        if (dot(_6618, _6618) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6630 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6630.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6630.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6630.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6634 = t;\n        vec3 _6635 = normalize(_6634);\n        t = _6635;\n        vec3 _6660 = normalize((_6635 * cos(s.anisotropy_rotation)) + ((cross(n, _6635) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11272 = _6660;\n        _11273 = cross(n, _6660);\n        float _6670 = roughness * roughness;\n        float _6676 = mix(_6670, 1.0, _6603 * _6603);\n        bool _6678 = _6603 > 0.0;\n        _11274 = _6678 ? _6676 : _6670;\n        _11275 = _6678 ? _6670 : _6676;\n        _11271 = _6603;\n        _11255 = true;\n    }\n    float _6695 = clamp(s.hair, 0.0, 1.0);\n    if (_6695 > 0.0)\n    {\n        vec3 _6710 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6710;\n        if (dot(_6710, _6710) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6721 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6721.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6721.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6721.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6725 = t_1;\n        vec3 _6726 = normalize(_6725);\n        t_1 = _6726;\n        vec3 _6735 = cross(n, _6726) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11278 = normalize((t_1 * s.hair_flow.x) + (_6735 * s.hair_flow.y));\n        }\n        else\n        {\n            _11278 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6735 * sin(s.anisotropy_rotation)));\n        }\n        _11276 = true;\n        _11277 = _6695;\n        _11279 = clamp(s.hair_shift, -1.0, 1.0);\n        _11280 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11281 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11282 = clamp(s.hair_wrap, 0.0, 1.0) * _6695;\n        _11255 = true;\n    }\n    return FaLayers(_11255, _11256, _11257, _11258, _11259, _11260, _11261, _11262, i.world_normal, _11264, _11265, _11266, _11267, _11268, _11269, _11270, _11271, _11272, _11273, _11274, _11275, _11276, _11277, _11278, _11279, _11280, _11281, _11282);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6258 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6261 = _6258.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6261 * _6261, exp2((-9.27999973297119140625) * ndv)) * _6261) + _6258.y)) + _6258.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5693 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5700 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5707 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5713 = dot(bx.xyz, d);\n    float _5717 = dot(by.xyz, d);\n    float _5721 = dot(bz.xyz, d);\n    float _5727;\n    if (_5713 > 9.9999999747524270787835121154785e-07)\n    {\n        _5727 = (1.0 - _5693) / _5713;\n    }\n    else\n    {\n        float _5741;\n        if (_5713 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5741 = ((-1.0) - _5693) / _5713;\n        }\n        else\n        {\n            _5741 = 1000000015047466219876688855040.0;\n        }\n        _5727 = _5741;\n    }\n    float tx = _5727;\n    float _5758;\n    if (_5717 > 9.9999999747524270787835121154785e-07)\n    {\n        _5758 = (1.0 - _5700) / _5717;\n    }\n    else\n    {\n        float _5771;\n        if (_5717 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5771 = ((-1.0) - _5700) / _5717;\n        }\n        else\n        {\n            _5771 = 1000000015047466219876688855040.0;\n        }\n        _5758 = _5771;\n    }\n    float ty = _5758;\n    float _5787;\n    if (_5721 > 9.9999999747524270787835121154785e-07)\n    {\n        _5787 = (1.0 - _5707) / _5721;\n    }\n    else\n    {\n        float _5800;\n        if (_5721 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5800 = ((-1.0) - _5707) / _5721;\n        }\n        else\n        {\n            _5800 = 1000000015047466219876688855040.0;\n        }\n        _5787 = _5800;\n    }\n    float _5812 = tx;\n    float _5815 = (_5812 > 0.0) ? _5812 : 1000000015047466219876688855040.0;\n    tx = _5815;\n    float _5816 = ty;\n    float _5819 = (_5816 > 0.0) ? _5816 : 1000000015047466219876688855040.0;\n    ty = _5819;\n    float _5829 = min(_5815, min(_5819, (_5787 > 0.0) ? _5787 : 1000000015047466219876688855040.0));\n    if (_5829 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5845 = (fa_world_pos + (d * _5829)) - posw.xyz;\n    vec3 _5850;\n    if (dot(_5845, _5845) > 1.0000000133514319600180897396058e-10)\n    {\n        _5850 = normalize(_5845);\n    }\n    else\n    {\n        _5850 = d;\n    }\n    return _5850;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5526;\n    if (lv == 0)\n    {\n        _5526 = 0.0;\n    }\n    else\n    {\n        _5526 = res + 2.0;\n    }\n    float _5536;\n    if (lv == 0)\n    {\n        _5536 = 0.0;\n    }\n    else\n    {\n        _5536 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5526, _5536)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5582;\n    if (res > 64.5)\n    {\n        _5582 = 5.0;\n    }\n    else\n    {\n        _5582 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5597 = clamp(rough, 0.0, 1.0) * (_5582 - 1.0);\n    int _5604 = int(min(floor(_5597), _5582 - 2.0));\n    float _5609 = _5597 - float(_5604);\n    vec3 param = d;\n    vec2 _5613 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5604;\n    vec2 param_4 = _5613;\n    vec3 _5623 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5609 < 0.00200000009499490261077880859375)\n    {\n        return _5623;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5604 + 1;\n    vec2 param_8 = _5613;\n    return mix(_5623, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5609));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5876 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5880 = _5876 > 0.0005000000237487256526947021484375;\n    bool _5886;\n    if (_5880)\n    {\n        _5886 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5886 = _5880;\n    }\n    if (_5886)\n    {\n        float _5892 = rough * rough;\n        float _5921 = 0.60000002384185791015625 * _5892;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5892)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5921, 0.0500000007450580596923828125 + _5921, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5892 * 0.60000002384185791015625)) * _5876;\n    }\n    vec4 _5985;\n    vec4 _6006;\n    vec4 _6020;\n    vec4 _6034;\n    vec4 _6048;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5876;\n        bool _5975;\n        if (_5880)\n        {\n            _5975 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5975 = _5880;\n        }\n        bool run = _5975;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5985 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5985 = fa_mesh_fs_params[47];\n            }\n            origin = _5985.xy;\n            res = _5985.z;\n            wgt = _5985.w;\n            run = _5985.w > 0.0;\n            if (t == 1)\n            {\n                _6006 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6006 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6020 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6020 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6034 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6034 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6048 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6048 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6006;\n                vec4 param_2 = _6020;\n                vec4 param_3 = _6034;\n                vec4 param_4 = _6048;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6814 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6814, _6814) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6814), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6842;\n            if (L.aniso >= 0.0)\n            {\n                _6842 = L.b;\n            }\n            else\n            {\n                _6842 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6842, v), _6842), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6873 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6873.x) + (vec3(L.f90) * _6873.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6943 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6943.x) + _6943.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6994 = clamp(s.metallic, 0.0, 1.0);\n    float _6998 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7009 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7009;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _6994;\n    float param_5 = _6998;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_6994));\n    FaLayers _7026 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7026;\n    vec3 param_8 = _7009;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _6998;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7320;\n    if (fa_lm.z > 0.5)\n    {\n        _7320 = 0.0;\n    }\n    else\n    {\n        _7320 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7333 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7320 >= 1.0) && (!_7333))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7348 = fa_light_texel(param_1);\n    bool _7363;\n    if (_7333)\n    {\n        _7363 = (int(_7348.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7363 = _7333;\n    }\n    if (_7363)\n    {\n        return 0.0;\n    }\n    bool _7368 = _7320 < 1.0;\n    bool _7374;\n    if (_7368)\n    {\n        _7374 = _7348.w > 0.5;\n    }\n    else\n    {\n        _7374 = _7368;\n    }\n    return _7374 ? _7320 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _881 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _894 = (c - (ru * hx)) - p;\n        vec3 _900 = ru * (2.0 * hx);\n        float _906 = max(dot(_900, _900), 9.9999999392252902907785028219223e-09);\n        float _910 = dot(_894, _900);\n        float t = clamp((-_910) / _906, 0.0, 1.0);\n        if (_881)\n        {\n            float _925 = dot(r, _900);\n            float _931 = _906 - (_925 * _925);\n            if (abs(_931) > (9.9999997473787516355514526367188e-06 * _906))\n            {\n                t = clamp(((dot(r, _894) * _925) - _910) / _931, 0.0, 1.0);\n            }\n        }\n        return (p + _894) + (_900 * t);\n    }\n    vec3 q = p;\n    float _963 = dot(r, axis);\n    bool _971;\n    if (_881)\n    {\n        _971 = abs(_963) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _971 = _881;\n    }\n    if (_971)\n    {\n        float _981 = dot(c - p, axis) / _963;\n        if (_981 > 0.0)\n        {\n            q = p + (r * _981);\n        }\n    }\n    vec3 _994 = q - c;\n    vec2 xy = vec2(dot(_994, ru), dot(_994, uu));\n    if (shape > 0.5)\n    {\n        float _1009 = length(xy);\n        if (_1009 > hx)\n        {\n            xy *= (hx / _1009);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _800 = dot(d, right);\n    float _804 = dot(d, up);\n    float _815;\n    if (((_800 * _800) + (_804 * _804)) > 1.0000000133514319600180897396058e-10)\n    {\n        _815 = atan(_804, _800) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _815 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_815 - floor(_815)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _585 = abs(d);\n    float _587 = _585.x;\n    float _589 = _585.y;\n    bool _590 = _587 >= _589;\n    bool _598;\n    if (_590)\n    {\n        _598 = _587 >= _585.z;\n    }\n    else\n    {\n        _598 = _590;\n    }\n    int _599;\n    if (_598)\n    {\n        _599 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _613;\n        if (_589 >= _585.z)\n        {\n            _613 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _613 = (d.z > 0.0) ? 4 : 5;\n        }\n        _599 = _613;\n    }\n    return _599;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1047 = fa_light_base(param);\n    bool _1051 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1047;\n    vec4 _1055 = fa_light_texel(param_1);\n    int param_2 = _1047 + 1;\n    vec4 _1060 = fa_light_texel(param_2);\n    float _1063 = _1060.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1075 = _1051 && (_1063 > 2.5);\n    fa_light_is_area = _1075;\n    bool _1077 = _1063 < 0.5;\n    vec3 l;\n    if (_1077)\n    {\n        l = normalize(_1055.xyz);\n        if (_1051)\n        {\n            int param_3 = _1047 + 6;\n            vec4 _1091 = fa_light_texel(param_3);\n            if (_1091.z > 0.5)\n            {\n                int param_4 = _1047 + 4;\n                vec4 _1101 = fa_light_texel(param_4);\n                int param_5 = _1047 + 5;\n                vec4 _1106 = fa_light_texel(param_5);\n                vec2 param_6 = _1091.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1101.xyz) * _1101.w, (-dot(world_pos, _1106.xyz)) * _1106.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1136 = _1055.xyz;\n        vec3 _1138 = _1136 - world_pos;\n        vec3 to_light = _1138;\n        float _1141 = length(_1138);\n        float reach = _1141;\n        bool front = true;\n        if (_1075)\n        {\n            int param_8 = _1047 + 7;\n            reach = max(_1141 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1047 + 4;\n            vec4 _1165 = fa_light_texel(param_9);\n            int param_10 = _1047 + 5;\n            vec4 _1170 = fa_light_texel(param_10);\n            int param_11 = _1047 + 6;\n            vec4 _1175 = fa_light_texel(param_11);\n            float _1176 = _1175.w;\n            int param_12 = _1047 + 2;\n            vec3 _1183 = normalize(fa_light_texel(param_12).xyz);\n            bool _1185 = _1176 > 1.5;\n            bool _1193;\n            if (!_1185)\n            {\n                _1193 = dot(_1183, to_light) < 0.0;\n            }\n            else\n            {\n                _1193 = _1185;\n            }\n            front = _1193;\n            vec3 r = vec3(0.0);\n            bool _1200 = fa_mesh_fs_params[70].x > 0.0;\n            bool _1211;\n            if (_1200)\n            {\n                _1211 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n            }\n            else\n            {\n                _1211 = _1200;\n            }\n            vec4 _1212;\n            if (_1211)\n            {\n                _1212 = fa_mesh_fs_params[69];\n            }\n            else\n            {\n                _1212 = fa_mesh_fs_params[0];\n            }\n            vec3 _1225 = _1212.xyz - world_pos;\n            bool _1229 = dot(n, n) > 0.5;\n            bool _1237;\n            if (_1229)\n            {\n                _1237 = dot(_1225, _1225) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1237 = _1229;\n            }\n            if (_1237)\n            {\n                r = reflect(-normalize(_1225), normalize(n));\n            }\n            vec3 param_13 = _1136;\n            vec3 param_14 = _1183;\n            vec3 param_15 = _1165.xyz;\n            vec3 param_16 = _1170.xyz;\n            float param_17 = _1165.w;\n            float param_18 = _1170.w;\n            float param_19 = _1176;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1273 = length(to_light);\n        dist = _1273;\n        l = to_light / vec3(max(_1273, 9.9999997473787516355514526367188e-05));\n        float _1287 = reach / max(_1055.w, 0.001000000047497451305389404296875);\n        float _1293 = clamp(1.0 - (_1287 * _1287), 0.0, 1.0);\n        float _1295;\n        if (front)\n        {\n            _1295 = _1293 * _1293;\n        }\n        else\n        {\n            _1295 = 0.0;\n        }\n        atten = _1295;\n        bool _1306 = _1063 < 2.5;\n        if ((_1063 > 1.5) && _1306)\n        {\n            int param_22 = _1047 + 2;\n            vec4 _1314 = fa_light_texel(param_22);\n            float _1324 = _1314.w;\n            int param_23 = _1047 + 3;\n            vec4 _1329 = fa_light_texel(param_23);\n            float _1330 = _1329.x;\n            float cos_inner = _1330;\n            if (_1330 > 1.5)\n            {\n                cos_inner = mix(_1324, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1324, cos_inner, dot(-l, normalize(_1314.xyz)));\n        }\n        if (_1051 && (_1063 < 1.5))\n        {\n            int param_24 = _1047 + 6;\n            vec4 _1354 = fa_light_texel(param_24);\n            if (_1354.z > 0.5)\n            {\n                vec3 _1362 = -to_light;\n                int param_25 = _1047 + 4;\n                int param_26 = _1047 + 5;\n                vec3 _1376 = fa_light_texel(param_25).xyz;\n                vec3 _1380 = fa_light_texel(param_26).xyz;\n                vec3 _1389 = vec3(dot(_1362, _1376), dot(_1362, _1380), dot(_1362, cross(_1376, _1380)));\n                vec3 param_27 = _1389;\n                int _1393 = fa_cube_face(param_27);\n                int param_28 = _1393;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1420 = vec2(dot(_1389, cross(param_29, param_30)), dot(_1389, param_30)) / vec2(max(dot(_1389, param_29), 9.9999997473787516355514526367188e-05));\n                int _1424 = _1393 / 3;\n                vec2 param_31 = _1354.xy + (vec2(float(_1393 - (_1424 * 3)), float(_1424)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1420.x), 0.5 - (0.5 * _1420.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1047 + 7;\n            vec4 _1454 = fa_light_texel(param_33);\n            if (_1454.z > 0.5)\n            {\n                int param_34 = _1047 + 2;\n                int param_35 = _1047 + 4;\n                int param_36 = _1047 + 5;\n                vec2 param_37 = _1454.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1051 && _1306)\n            {\n                int param_42 = _1047 + 6;\n                vec4 _1501 = fa_light_texel(param_42);\n                int param_43 = _1047 + 7;\n                vec4 _1506 = fa_light_texel(param_43);\n                bool _1509 = _1501.z > 0.5;\n                bool _1516;\n                if (!_1509)\n                {\n                    _1516 = _1506.z > 0.5;\n                }\n                else\n                {\n                    _1516 = _1509;\n                }\n                if (_1516)\n                {\n                    int param_44 = _1047 + 2;\n                    vec4 _1523 = fa_light_texel(param_44);\n                    vec3 _1527 = normalize(_1523.xyz);\n                    int param_45 = _1047 + 4;\n                    vec4 _1532 = fa_light_texel(param_45);\n                    int param_46 = _1047 + 5;\n                    vec4 _1537 = fa_light_texel(param_46);\n                    if (_1509)\n                    {\n                        vec3 _1545 = -to_light;\n                        float _1552 = _1523.w;\n                        float _1568 = 0.5 / max(dot(_1545, _1527) * (sqrt(max(1.0 - (_1552 * _1552), 0.0)) / max(_1552, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1501.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1545, _1532.xyz) * _1568), 0.5 - (dot(_1545, _1537.xyz) * _1568));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1506.z > 0.5)\n                    {\n                        vec2 param_49 = _1506.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1527;\n                        vec3 param_52 = _1532.xyz;\n                        vec3 param_53 = _1537.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11243 = _1060.xyz * atten;\n    if (_1051)\n    {\n        _11243 *= fa_light_tint;\n    }\n    int _1636;\n    if (_1077)\n    {\n        _1636 = 0;\n    }\n    else\n    {\n        _1636 = ((_1063 > 1.5) && (_1063 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11243, atten, 1.0, dist, _1636);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4997 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5000 = _4997.w > 0.5;\n    bool _5010;\n    if (_5000)\n    {\n        _5010 = abs(d - _4997.x) <= tol;\n    }\n    else\n    {\n        _5010 = _5000;\n    }\n    if (_5010)\n    {\n        best = min(best, mod(floor(_4997.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3227 = int(face.y + 0.5);\n    int _3238 = 32 >> _3227;\n    int _3241 = 32 >> ((want < _3227) ? _3227 : want);\n    int n = _3241;\n    vec2 _3253 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3265 = ivec2(clamp(floor(_3253 * float(_3241)), vec2(0.0), vec2(float(_3241 - 1))));\n    ivec2 page = _3265;\n    int _3283 = (((((_3238 * _3238) - (_3241 * _3241)) * 4) / 3) + (_3265.y * _3241)) + _3265.x;\n    int param = int(face.x + 0.5) + (_3283 >> 2);\n    vec4 _3293 = fa_light_texel(param);\n    int _3296 = _3283 & 3;\n    float _3300;\n    if (_3296 == 0)\n    {\n        _3300 = _3293.x;\n    }\n    else\n    {\n        float _3308;\n        if (_3296 == 1)\n        {\n            _3308 = _3293.y;\n        }\n        else\n        {\n            float _3316;\n            if (_3296 == 2)\n            {\n                _3316 = _3293.z;\n            }\n            else\n            {\n                _3316 = _3293.w;\n            }\n            _3308 = _3316;\n        }\n        _3300 = _3308;\n    }\n    if (_3300 < 0.5)\n    {\n        return -1;\n    }\n    int _3335 = int(_3300 + 0.5);\n    int _3339 = (_3335 >> 14) & 15;\n    int _3341 = 32 >> _3339;\n    n = _3341;\n    float _3344 = float(_3341);\n    page = ivec2(clamp(floor(_3253 * _3344), vec2(0.0), vec2(float(_3341 - 1))));\n    int _3356 = (_3335 & 16383) - 1;\n    int _3361 = int(fa_shadows[44].w + 0.5);\n    float _3372 = ((2.0 * face.z) * q.z) / (_3344 * 128.0);\n    float _3377;\n    if (biases.y > 0.0)\n    {\n        _3377 = biases.y;\n    }\n    else\n    {\n        _3377 = 1.5 * _3372;\n    }\n    vec3 _3391 = q + (dq * _3377);\n    float _3399 = _3391.z;\n    int _3419 = _3356 / _3361;\n    vec2 _3429 = vec2(float(_3356 - (_3419 * _3361)), float(_3419)) * 136.0;\n    uv = ((_3429 + vec2(4.0)) + clamp(((((_3391.xy / vec2((2.0 * face.z) * max(_3399, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3429 + vec2(0.5)) / fa_shadows[46].xy, (_3429 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3459;\n    if (biases.x > 0.0)\n    {\n        _3459 = biases.x;\n    }\n    else\n    {\n        _3459 = 1.5 * _3372;\n    }\n    z = vec4(_3399 - (_3459 * (1.0 + (0.5 * biases.z))), _3372, (_3372 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3335 >> 18);\n    return _3339;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2439 = fa_shadow_depth(param, param_1);\n    float _2443;\n    if (conv.x < 0.5)\n    {\n        _2443 = _2439;\n    }\n    else\n    {\n        _2443 = (conv.y * conv.z) / (conv.z - (_2439 * (conv.z - conv.y)));\n    }\n    return _2443;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2341;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n    {\n        _2341 = fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _2341 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2341, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2489 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2495 = vec2(cos(_2489), sin(_2489));\n    vec2 dir = _2495;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2504;\n        if (k < 0.0)\n        {\n            _2504 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2504 = k;\n        }\n        float _2527 = clamp((_2504 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2545 = sqrt((float(i) + 0.5) * 0.0625) * _2527;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2545));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2559 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2559 < (zr - (_2545 * plane)))\n            {\n                sum += _2559;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2587 = sum / cnt;\n        float _2597;\n        if (k < 0.0)\n        {\n            _2597 = (-k) / max(_2587, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2597 = k;\n        }\n        fa_shadow_want = ((max(zr - _2587, 0.0) * unit) * _2597) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2495;\n    }\n    float lit = 0.0;\n    int _2631 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2631; i_1++)\n    {\n        float _2650 = sqrt((float(i_1) + 0.5) / float(_2631)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2650));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2650 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2631);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3493 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3500;\n    if (!_3493)\n    {\n        _3500 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3500 = _3493;\n    }\n    if (_3500)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3513 = fa_light_texel(param);\n    float _3514 = _3513.x;\n    if (_3514 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3523 = int(_3514 + 0.5);\n    int param_1 = _3523;\n    vec4 _3527 = fa_light_texel(param_1);\n    int param_2 = _3523 + 1;\n    vec4 _3532 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3535 = _3527.y;\n    if (_3535 > 0.0)\n    {\n        float _3552 = 1.0 - smoothstep(0.75 * _3535, _3535, length(world - fa_shadows[27].xyz));\n        fade = _3552;\n        if (_3552 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3560 = _3527.x;\n    bool _3561 = _3560 > 2.5;\n    int face = 0;\n    bool _3565 = _3560 > 3.5;\n    bool _3577;\n    if (!_3565)\n    {\n        bool _3570 = !_3561;\n        bool _3576;\n        if (_3570)\n        {\n            _3576 = _3560 > 1.5;\n        }\n        else\n        {\n            _3576 = _3570;\n        }\n        _3577 = _3576;\n    }\n    else\n    {\n        _3577 = _3565;\n    }\n    if (_3577)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3591 = clamp(dot(n, l), 0.0, 1.0);\n    float _3597 = sqrt(1.0 - (_3591 * _3591));\n    int _3602 = int(_3527.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3561)\n    {\n        int param_4 = _3523 + 2;\n        vec4 _3621 = fa_light_texel(param_4);\n        int param_5 = (_3523 + 3) + face;\n        vec4 _3628 = fa_light_texel(param_5);\n        if (_3628.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3639 = world - lpos;\n        vec3 axis;\n        if (_3565)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3639;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3597;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3523 + 4;\n            vec3 _3669 = fa_light_texel(param_12).xyz;\n            int param_13 = _3523 + 5;\n            vec3 _3675 = fa_light_texel(param_13).xyz;\n            int param_14 = _3523 + 6;\n            vec3 _3681 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3639, _3669), dot(_3639, _3675), dot(_3639, _3681));\n            vec3 _3701 = vec3(dot(n, _3669), dot(n, _3675), dot(n, _3681));\n            axis = _3701;\n            dq = _3701 * _3597;\n        }\n        planes = _3621.xy;\n        bool _3711 = q.z < _3621.x;\n        bool _3720;\n        if (!_3711)\n        {\n            _3720 = q.z > planes.y;\n        }\n        else\n        {\n            _3720 = _3711;\n        }\n        bool _3733;\n        if (!_3720)\n        {\n            _3733 = abs(q.x) > (_3621.w * q.z);\n        }\n        else\n        {\n            _3733 = _3720;\n        }\n        bool _3746;\n        if (!_3733)\n        {\n            _3746 = abs(q.y) > (_3621.w * q.z);\n        }\n        else\n        {\n            _3746 = _3733;\n        }\n        if (_3746)\n        {\n            return 1.0;\n        }\n        float _3753 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3532.xy, min(sqrt(1.0 - (_3753 * _3753)) / max(abs(dot(n, _3639)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3628.xy, _3621.w, 0.0);\n        int _3826 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3621.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3532.z)), int(_3628.z + 0.5), 5);\n        own = _3826;\n        bool _3831 = (_3602 == 2) && (_3826 < 5);\n        wide = _3831;\n        tries = _3831 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3840 = (_3523 + 2) + (face * 6);\n        int param_15 = _3840;\n        int param_16 = _3840 + 1;\n        int param_17 = _3840 + 3;\n        vec4 _3854 = fa_light_texel(param_17);\n        int param_18 = _3840 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3840 + 5;\n        vec4 _3863 = fa_light_texel(param_19);\n        float _3875 = _3863.x * max(dot(_3854, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3892 = clamp(dot(n, _3854.xyz), -1.0, 1.0);\n        float _3911 = min(sqrt(1.0 - (_3892 * _3892)) / max(abs(dot(n, world - lpos)) / max(dot(_3854, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3914 = _3532.y;\n        float _3916;\n        if (_3914 > 0.0)\n        {\n            _3916 = _3914;\n        }\n        else\n        {\n            _3916 = 1.5 * _3875;\n        }\n        vec4 _3936 = vec4(world + (n * (_3916 * _3597)), 1.0);\n        float _3940 = dot(_3854, _3936);\n        if (_3940 < _3863.y)\n        {\n            return 1.0;\n        }\n        vec2 _3957 = vec2(dot(fa_light_texel(param_15), _3936), dot(fa_light_texel(param_16), _3936)) / vec2(_3940);\n        uv = _3957;\n        bool _3962 = _3957.x < rect.x;\n        bool _3971;\n        if (!_3962)\n        {\n            _3971 = uv.x > rect.z;\n        }\n        else\n        {\n            _3971 = _3962;\n        }\n        bool _3980;\n        if (!_3971)\n        {\n            _3980 = uv.y < rect.y;\n        }\n        else\n        {\n            _3980 = _3971;\n        }\n        bool _3989;\n        if (!_3980)\n        {\n            _3989 = uv.y > rect.w;\n        }\n        else\n        {\n            _3989 = _3980;\n        }\n        if (_3989)\n        {\n            return 1.0;\n        }\n        float _3995 = _3532.x;\n        float _3997;\n        if (_3995 > 0.0)\n        {\n            _3997 = _3995;\n        }\n        else\n        {\n            _3997 = 1.5 * _3875;\n        }\n        z = vec4(_3940 - (_3997 * (1.0 + (0.5 * _3911))), _3875, (_3875 * min(_3911, 3.0)) * 0.5, 0.0);\n        planes = _3863.yz;\n    }\n    float s = -1.0;\n    int _4037;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4069;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3561)\n        {\n            if (wide)\n            {\n                _4037 = min((own + 2), 5);\n            }\n            else\n            {\n                _4037 = own;\n            }\n            int param_20 = _4037;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4058 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4058;\n            if (_4058 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4069 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4069 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3602;\n        float param_37 = _3527.w;\n        float param_38 = _4069;\n        float _4112 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4112 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4112;\n        if (_3561)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4132;\n    if (s < 0.0)\n    {\n        _4132 = 1.0;\n    }\n    else\n    {\n        _4132 = mix(1.0, s, fade);\n    }\n    return _4132;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5030 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5036;\n    if (_5030)\n    {\n        _5036 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5036 = _5030;\n    }\n    bool _5042;\n    if (_5036)\n    {\n        _5042 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5042 = _5036;\n    }\n    if (_5042)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5054 = fa_light_texel(param);\n        float _5055 = _5054.z;\n        if (_5055 > 0.5)\n        {\n            traced = true;\n            float _5068 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5074 = ((0.00200000009499490261077880859375 * _5068) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5080 = vec4(world, 1.0);\n            float _5085 = dot(fa_mesh_fs_params[28], _5080);\n            if (_5085 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5102 = vec2(dot(fa_mesh_fs_params[26], _5080), dot(fa_mesh_fs_params[27], _5080)) / vec2(_5085);\n                float _5107 = (_5102.x * 0.5) + 0.5;\n                float _5111;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5111 = (_5102.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5111 = 0.5 - (_5102.y * 0.5);\n                }\n                bool _5127 = _5107 >= 0.0;\n                bool _5133;\n                if (_5127)\n                {\n                    _5133 = _5107 < 1.0;\n                }\n                else\n                {\n                    _5133 = _5127;\n                }\n                bool _5139;\n                if (_5133)\n                {\n                    _5139 = _5111 >= 0.0;\n                }\n                else\n                {\n                    _5139 = _5133;\n                }\n                bool _5145;\n                if (_5139)\n                {\n                    _5145 = _5111 < 1.0;\n                }\n                else\n                {\n                    _5145 = _5139;\n                }\n                if (_5145)\n                {\n                    ivec2 _5152 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5163 = clamp(ivec2(vec2(_5107, _5111) * fa_mesh_fs_params[24].zw), ivec2(0), _5152 - ivec2(1));\n                    float _5167;\n                    if (_5055 < 1.5)\n                    {\n                        _5167 = 1.0;\n                    }\n                    else\n                    {\n                        _5167 = (_5055 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5182 = texelFetch(fa_screen_tex_fa_shadow_smp, _5163, 0);\n                    bool _5185 = _5182.w > 0.5;\n                    bool _5195;\n                    if (_5185)\n                    {\n                        _5195 = abs(_5068 - _5182.x) <= _5074;\n                    }\n                    else\n                    {\n                        _5195 = _5185;\n                    }\n                    if (_5195)\n                    {\n                        best = mod(floor(_5182.z / _5167), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5163 + ivec2(-1);\n                        ivec2 param_2 = _5152;\n                        float param_3 = _5068;\n                        float param_4 = _5074;\n                        float param_5 = _5167;\n                        float param_6 = best;\n                        float _5220 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5220;\n                        ivec2 param_7 = _5163 + ivec2(0, -1);\n                        ivec2 param_8 = _5152;\n                        float param_9 = _5068;\n                        float param_10 = _5074;\n                        float param_11 = _5167;\n                        float param_12 = _5220;\n                        float _5235 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5235;\n                        ivec2 param_13 = _5163 + ivec2(1, -1);\n                        ivec2 param_14 = _5152;\n                        float param_15 = _5068;\n                        float param_16 = _5074;\n                        float param_17 = _5167;\n                        float param_18 = _5235;\n                        float _5250 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5250;\n                        ivec2 param_19 = _5163 + ivec2(-1, 0);\n                        ivec2 param_20 = _5152;\n                        float param_21 = _5068;\n                        float param_22 = _5074;\n                        float param_23 = _5167;\n                        float param_24 = _5250;\n                        float _5265 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5265;\n                        ivec2 param_25 = _5163 + ivec2(1, 0);\n                        ivec2 param_26 = _5152;\n                        float param_27 = _5068;\n                        float param_28 = _5074;\n                        float param_29 = _5167;\n                        float param_30 = _5265;\n                        float _5280 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5280;\n                        ivec2 param_31 = _5163 + ivec2(-1, 1);\n                        ivec2 param_32 = _5152;\n                        float param_33 = _5068;\n                        float param_34 = _5074;\n                        float param_35 = _5167;\n                        float param_36 = _5280;\n                        float _5295 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5295;\n                        ivec2 param_37 = _5163 + ivec2(0, 1);\n                        ivec2 param_38 = _5152;\n                        float param_39 = _5068;\n                        float param_40 = _5074;\n                        float param_41 = _5167;\n                        float param_42 = _5295;\n                        float _5310 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5310;\n                        ivec2 param_43 = _5163 + ivec2(1);\n                        ivec2 param_44 = _5152;\n                        float param_45 = _5068;\n                        float param_46 = _5074;\n                        float param_47 = _5167;\n                        float param_48 = _5310;\n                        float _5325 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5325;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5328 = !traced;\n    bool _5335;\n    if (!_5328)\n    {\n        _5335 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5335 = _5328;\n    }\n    if (_5335)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5348 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5348;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2380;\n    if (i == 0)\n    {\n        _2380 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2398;\n        if (i == 1)\n        {\n            _2398 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2406;\n            if (i == 2)\n            {\n                _2406 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2406 = fa_shadows[24].w;\n            }\n            _2398 = _2406;\n        }\n        _2380 = _2398;\n    }\n    return _2380;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2696 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2701 = clamp(dot(n, l), 0.0, 1.0);\n    float _2707 = sqrt(1.0 - (_2701 * _2701));\n    float _2715 = min(_2707 / max(_2701, 0.20000000298023223876953125), 4.0);\n    float _2720;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2720 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2720 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2745 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2720 * _2707)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2745.xy;\n    z = vec4(0.0);\n    float _2753 = _2745.x;\n    bool _2756 = _2753 < rect.x;\n    bool _2765;\n    if (!_2756)\n    {\n        _2765 = _2753 > rect.z;\n    }\n    else\n    {\n        _2765 = _2756;\n    }\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2745.y < rect.y;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2745.y > rect.w;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2790;\n    if (!_2783)\n    {\n        _2790 = _2745.z > 1.0;\n    }\n    else\n    {\n        _2790 = _2783;\n    }\n    if (_2790)\n    {\n        return false;\n    }\n    float _2799;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2799 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2799 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2745.z - ((_2799 * (1.0 + (0.5 * _2715))) / _2696), fa_shadows[ci * 1 + 20].x, _2696, ((fa_shadows[ci * 1 + 20].x * min(_2715, 3.0)) * 0.5) / _2696);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2849 = fa_vsm_texel(param);\n    int _2852 = entry & 3;\n    float _2855;\n    if (_2852 == 0)\n    {\n        _2855 = _2849.x;\n    }\n    else\n    {\n        float _2863;\n        if (_2852 == 1)\n        {\n            _2863 = _2849.y;\n        }\n        else\n        {\n            float _2871;\n            if (_2852 == 2)\n            {\n                _2871 = _2849.z;\n            }\n            else\n            {\n                _2871 = _2849.w;\n            }\n            _2863 = _2871;\n        }\n        _2855 = _2863;\n    }\n    return _2855;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2898 = 0.125 * exp2(float(level));\n    float _2904 = exp2(float(got - level));\n    float _2927 = _2898 * _2904;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2898)) + vec2(0.5))) / vec2(_2904)) * _2927), _2927, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2946 = 0.125 * exp2(float(level));\n    vec2 _2955 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2946));\n    float _2957 = _2955.x;\n    bool _2958 = _2957 < 0.0;\n    bool _2965;\n    if (!_2958)\n    {\n        _2965 = _2955.y < 0.0;\n    }\n    else\n    {\n        _2965 = _2958;\n    }\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2957 >= 64.0;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2955.y >= 64.0;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2995 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2955)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2995.y * 64) + _2995.x;\n    float _3007 = fa_vsm_entry(param, param_1);\n    if (_3007 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3019 = (int(_3007 + 0.5) >> 14) & 15;\n    if (_3019 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3019;\n        vec2 param_4 = _2955;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3007);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2955 * _2946), _2946, _3007);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3056 = int(found.w + 0.5);\n    int _3064 = (_3056 & 16383) - 1;\n    int _3070 = int(fa_shadows[44].w + 0.5);\n    float _3074 = found.z * 0.0078125;\n    float _3079;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3079 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3079 = found.z * 0.01171875;\n    }\n    float _3092 = _3079 * b.z;\n    int _3118 = _3064 / _3070;\n    vec2 _3129 = vec2(float(_3064 - (_3118 * _3070)), float(_3118)) * 136.0;\n    uv = ((_3129 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3092)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3129 + vec2(0.5)) / fa_shadows[46].xy, (_3129 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3163 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3168;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3168 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3168 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3092)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3168 * (1.0 + (0.5 * b.w))) / _3163), _3074, _3163, ((_3074 * min(b.w, 3.0)) * 0.5) / _3163);\n    fa_vsm_fresh = float(_3056 >> 18);\n    return (_3056 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4152 = int(fa_shadows[25].x + 0.5);\n    if (_4152 < 1)\n    {\n        return 1.0;\n    }\n    bool _4161 = fa_shadows[29].y > 0.5;\n    float _4171 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4174;\n    if (_4161)\n    {\n        _4174 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4152 - 1;\n        _4174 = fa_shadow_split_at(param);\n    }\n    if (_4171 > _4174)\n    {\n        return 1.0;\n    }\n    int _4196 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4161)\n    {\n        int _4213 = int(fa_shadows[45].w + 0.5);\n        float _4228 = log2(max(((fa_shadows[45].x * _4171) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4233 = clamp(int(floor(_4228)), 0, _4213);\n        own = _4233;\n        if (((fa_shadows[25].y > 0.0) && (_4228 > 0.0)) && (_4233 < _4213))\n        {\n            t = clamp((fract(_4228) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4258 = (_4196 == 2) && (own < _4213);\n        wide = _4258;\n        int _4260;\n        if (_4258)\n        {\n            _4260 = min((own + 2), _4213);\n        }\n        else\n        {\n            _4260 = own;\n        }\n        m = _4260;\n        end = _4213 + 1;\n        tries = _4213 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4276 = _4152 > 1;\n        bool _4283;\n        if (_4276)\n        {\n            _4283 = _4171 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4283 = _4276;\n        }\n        if (_4283)\n        {\n            m = 1;\n        }\n        bool _4287 = _4152 > 2;\n        bool _4294;\n        if (_4287)\n        {\n            _4294 = _4171 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4294 = _4287;\n        }\n        if (_4294)\n        {\n            m = 2;\n        }\n        bool _4298 = _4152 > 3;\n        bool _4305;\n        if (_4298)\n        {\n            _4305 = _4171 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4305 = _4298;\n        }\n        if (_4305)\n        {\n            m = 3;\n        }\n        int _4309 = min(_4152, 4);\n        end = _4309;\n        tries = _4309;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4161)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4345 = clamp(dot(n, l), 0.0, 1.0);\n        float _4351 = sqrt(1.0 - (_4345 * _4345));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4351, min(_4351 / max(_4345, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4444;\n    int _4515;\n    float _4543;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4161)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4398 = fa_vsm_page_at(param_1, param_2);\n            float _4400 = _4398.w;\n            bool _4401 = _4400 >= 0.0;\n            has = _4401;\n            none = (_4400 > (-1.5)) && (!_4401);\n            if (_4401)\n            {\n                vec4 param_3 = _4398;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4421 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4421;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4437 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4437;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4444 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4444 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4196;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4444;\n            float _4486 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4486;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4515 = end;\n            }\n            else\n            {\n                _4515 = m + 1;\n            }\n            m = _4515;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4161)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4543 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4543 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4562 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4543, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4171 - (fa_shadow_split_at(param_29) - _4562)) / _4562, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4161)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4161)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4611 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4171 - (fa_shadows[24].x - _4611)) / _4611, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4632;\n        if ((found + 1) < _4152)\n        {\n            _4632 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4632 = 1.0;\n        }\n        s = mix(s, _4632, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4804 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4810;\n    if (_4804)\n    {\n        _4810 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4810 = _4804;\n    }\n    if (_4810)\n    {\n        float _4824 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4832 = vec4(fa_world_pos, 1.0);\n        float _4838 = dot(fa_mesh_fs_params[28], _4832);\n        if (_4838 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4857 = vec2(dot(fa_mesh_fs_params[26], _4832), dot(fa_mesh_fs_params[27], _4832)) / vec2(_4838);\n            float _4862 = (_4857.x * 0.5) + 0.5;\n            float _4866;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4866 = (_4857.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4866 = 0.5 - (_4857.y * 0.5);\n            }\n            bool _4882 = _4862 >= 0.0;\n            bool _4888;\n            if (_4882)\n            {\n                _4888 = _4862 < 1.0;\n            }\n            else\n            {\n                _4888 = _4882;\n            }\n            bool _4894;\n            if (_4888)\n            {\n                _4894 = _4866 >= 0.0;\n            }\n            else\n            {\n                _4894 = _4888;\n            }\n            bool _4900;\n            if (_4894)\n            {\n                _4900 = _4866 < 1.0;\n            }\n            else\n            {\n                _4900 = _4894;\n            }\n            if (_4900)\n            {\n                vec4 _4925 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4862, _4866) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4928 = _4925.w > 0.5;\n                bool _4944;\n                if (_4928)\n                {\n                    _4944 = abs(_4824 - _4925.x) <= (((0.00200000009499490261077880859375 * _4824) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4944 = _4928;\n                }\n                if (_4944)\n                {\n                    rt_hit = true;\n                    rt_vis = _4925.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4951 = !rt_hit;\n    bool _4958;\n    if (!_4951)\n    {\n        _4958 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4958 = _4951;\n    }\n    if (_4958)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4967 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4967;\n    }\n    if (rt_hit)\n    {\n        float _4974;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4974 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4974 = rt_vis;\n        }\n        return _4974;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7047 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7054;\n    if (!_7047)\n    {\n        _7054 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7054 = _7047;\n    }\n    if (_7054)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7067 = fa_light_texel(param);\n    float _7068 = _7067.y;\n    float len = _7068;\n    if (_7068 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7078 = fa_mesh_fs_params[70].x > 0.0;\n    bool _7086;\n    if (_7078)\n    {\n        _7086 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _7086 = _7078;\n    }\n    vec4 _7087;\n    if (_7086)\n    {\n        _7087 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _7087 = fa_mesh_fs_params[0];\n    }\n    float _7098 = length(world - _7087.xyz);\n    float _7107 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7098);\n    if (_7107 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7113 = len;\n    float _7116 = min(_7113, 0.89999997615814208984375 * dist);\n    len = _7116;\n    float _7121 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7098);\n    float _7126 = _7121 + (0.5 * _7116);\n    vec3 _7132 = world + (gn * _7121);\n    float _7134 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7195;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7149 = (float(k) + _7134) * 0.083333335816860198974609375;\n        vec3 _7157 = _7132 + (l * (_7149 * len));\n        vec4 _7163 = vec4(_7157, 1.0);\n        float _7168 = dot(fa_mesh_fs_params[28], _7163);\n        if (_7168 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7186 = vec2(dot(fa_mesh_fs_params[26], _7163), dot(fa_mesh_fs_params[27], _7163)) / vec2(_7168);\n        float _7190 = _7186.x * 0.5;\n        float _7191 = _7190 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7195 = (_7186.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7195 = 0.5 - (_7186.y * 0.5);\n        }\n        bool _7211 = _7191 < 0.0;\n        bool _7218;\n        if (!_7211)\n        {\n            _7218 = _7191 >= 1.0;\n        }\n        else\n        {\n            _7218 = _7211;\n        }\n        bool _7225;\n        if (!_7218)\n        {\n            _7225 = _7195 < 0.0;\n        }\n        else\n        {\n            _7225 = _7218;\n        }\n        bool _7232;\n        if (!_7225)\n        {\n            _7232 = _7195 >= 1.0;\n        }\n        else\n        {\n            _7232 = _7225;\n        }\n        if (_7232)\n        {\n            break;\n        }\n        vec4 _7256 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7191, _7195) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7256.w < 0.5)\n        {\n            continue;\n        }\n        float _7274 = (dot(fa_mesh_fs_params[29].xyz, _7157) + fa_mesh_fs_params[29].w) - _7256.x;\n        if ((_7274 > _7121) && (_7274 < _7126))\n        {\n            occ = max(occ, (1.0 - (_7149 * _7149)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7191, 0.5 - _7190), min(_7195, 1.0 - _7195))));\n        }\n    }\n    return 1.0 - (occ * _7107);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7441 = fa_baked_keep(param);\n    if (_7441 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7467 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11411 = _7467.color;\n    float _11412 = _7467.attenuation;\n    float _11413 = _7467.shadow;\n    bool _7471 = shadow_always || fa_light_is_area;\n    bool _7478;\n    if (!_7471)\n    {\n        _7478 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7478 = _7471;\n    }\n    bool _7487;\n    if (!_7478)\n    {\n        _7487 = dot(seen, _7467.direction) > 0.0;\n    }\n    else\n    {\n        _7487 = _7478;\n    }\n    bool _7496;\n    if (!_7487)\n    {\n        _7496 = dot(coat, _7467.direction) > 0.0;\n    }\n    else\n    {\n        _7496 = _7487;\n    }\n    bool _7503;\n    if (_7496)\n    {\n        _7503 = _7467.type == 0;\n    }\n    else\n    {\n        _7503 = _7496;\n    }\n    if (_7503 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7467.direction;\n        float _7514 = fa_shadow_factor(param_5, param_6);\n        _11413 = _7514;\n        _11411 *= _7514;\n    }\n    else\n    {\n        bool _7529;\n        if (_7496)\n        {\n            _7529 = _7467.type != 0;\n        }\n        else\n        {\n            _7529 = _7496;\n        }\n        bool _7535;\n        if (_7529)\n        {\n            _7535 = _11412 > 0.0;\n        }\n        else\n        {\n            _7535 = _7529;\n        }\n        if (_7535)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7467.direction;\n            float _7554 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11413 = _7554;\n            _11411 *= _7554;\n        }\n    }\n    bool _7568;\n    if (_7496)\n    {\n        _7568 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7568 = _7496;\n    }\n    bool _7574;\n    if (_7568)\n    {\n        _7574 = _11412 > 0.0;\n    }\n    else\n    {\n        _7574 = _7568;\n    }\n    if (_7574)\n    {\n        float _7581;\n        if (_7467.type == 0)\n        {\n            _7581 = 1000000000.0;\n        }\n        else\n        {\n            _7581 = _7467._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7467.direction;\n        float param_18 = _7581;\n        float _7599 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11413 *= _7599;\n        _11411 *= _7599;\n    }\n    float _7612 = _11412;\n    float _7613 = _7612 * _7441;\n    _11412 = _7613;\n    vec3 _7617 = _11411;\n    vec3 _7618 = _7617 * _7441;\n    _11411 = _7618;\n    return LightSample(_7467.direction, _7618, _7613, _11413, _7467._distance, _7467.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4676 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4679;\n            if (_4676 == 0)\n            {\n                _4679 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4687;\n                if (_4676 == 1)\n                {\n                    _4687 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4695;\n                    if (_4676 == 2)\n                    {\n                        _4695 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4703;\n                        if (_4676 == 3)\n                        {\n                            _4703 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4713 = bvec3(_4676 == 4);\n                            _4703 = vec3(_4713.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4713.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4713.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4695 = _4703;\n                    }\n                    _4687 = _4695;\n                }\n                _4679 = _4687;\n            }\n            paint = mix(_4679, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4735 = int(fa_shadows[25].x + 0.5);\n    float _4745 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4748 = _4735 > 0;\n    bool _4757;\n    if (_4748)\n    {\n        int param = _4735 - 1;\n        _4757 = _4745 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4757 = _4748;\n    }\n    if (_4757)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4761 = _4735 > 1;\n        bool _4768;\n        if (_4761)\n        {\n            _4768 = _4745 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4768 = _4761;\n        }\n        if (_4768)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4772 = _4735 > 2;\n        bool _4779;\n        if (_4772)\n        {\n            _4779 = _4745 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4779 = _4772;\n        }\n        if (_4779)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4783 = _4735 > 3;\n        bool _4790;\n        if (_4783)\n        {\n            _4790 = _4745 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4790 = _4783;\n        }\n        if (_4790)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8086 = ivec2(frag) & ivec2(3);\n    int _8089 = _8086.x;\n    int _8092 = _8086.y;\n    int _8093 = _8092 & 1;\n    int _8106 = _8092 >> 1;\n    return (float((4 * ((2 * ((_8089 & 1) ^ _8093)) + _8093)) + ((2 * ((_8089 >> 1) ^ _8106)) + _8106)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8129 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8129)\n    {\n        vec3 param = c;\n        vec3 _8134 = fa_linear_to_srgb(param);\n        c = _8134;\n    }\n    float _8139 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8144;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8154;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n        {\n            _8154 = fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _8154 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8154, 0.0);\n        _8144 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8144 = 0.5;\n    }\n    c = floor((c * _8139) + vec3(_8144)) / vec3(_8139);\n    if (_8129)\n    {\n        vec3 param_2 = c;\n        vec3 _8184 = fa_srgb_to_linear(param_2);\n        c = _8184;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10972 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10972 = -_10972;\n    }\n    vec2 param = fa_uv;\n    vec2 _10488 = fa_retro_uv(param);\n    bool _10495 = fa_mesh_fs_params[70].x > 0.0;\n    bool _10503;\n    if (_10495)\n    {\n        _10503 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _10503 = _10495;\n    }\n    vec4 _10504;\n    if (_10503)\n    {\n        _10504 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _10504 = fa_mesh_fs_params[0];\n    }\n    vec3 _10516 = normalize(_10504.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10972, fa_world_tangent, _10488, fa_vertex_color, _10516, gl_FrontFacing);\n    Surface _10524 = fa_standard_surface(param_2);\n    vec3 _11011 = _10524.albedo;\n    float _11012 = _10524.alpha;\n    vec3 _11013 = _10524.normal;\n    float _11014 = _10524.metallic;\n    float _11015 = _10524.roughness;\n    float _11016 = _10524.occlusion;\n    vec3 _11017 = _10524.emission;\n    float _11018 = _10524.clearcoat;\n    float _11019 = _10524.clearcoat_roughness;\n    vec3 _11020 = _10524.sheen_color;\n    float _11021 = _10524.sheen_roughness;\n    float _11022 = _10524.anisotropy;\n    float _11023 = _10524.anisotropy_rotation;\n    float _11024 = _10524.specular;\n    float _11025 = _10524.ior;\n    vec3 _11026 = _10524.specular_color;\n    float _11027 = _10524.transmission;\n    float _11028 = _10524.thickness;\n    vec3 _11029 = _10524.attenuation_color;\n    float _11030 = _10524.attenuation_distance;\n    float _11031 = _10524.hair;\n    float _11032 = _10524.hair_shift;\n    float _11033 = _10524.hair_secondary_shift;\n    vec3 _11034 = _10524.hair_secondary_color;\n    float _11035 = _10524.hair_wrap;\n    vec2 _11036 = _10524.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10972, fa_world_tangent, _10488, fa_vertex_color, _10516, gl_FrontFacing);\n    Surface param_4 = _10524;\n    surface(param_3, param_4);\n    _11011 = param_4.albedo;\n    _11012 = param_4.alpha;\n    _11013 = param_4.normal;\n    _11014 = param_4.metallic;\n    _11015 = param_4.roughness;\n    _11016 = param_4.occlusion;\n    _11017 = param_4.emission;\n    _11018 = param_4.clearcoat;\n    _11019 = param_4.clearcoat_roughness;\n    _11020 = param_4.sheen_color;\n    _11021 = param_4.sheen_roughness;\n    _11022 = param_4.anisotropy;\n    _11023 = param_4.anisotropy_rotation;\n    _11024 = param_4.specular;\n    _11025 = param_4.ior;\n    _11026 = param_4.specular_color;\n    _11027 = param_4.transmission;\n    _11028 = param_4.thickness;\n    _11029 = param_4.attenuation_color;\n    _11030 = param_4.attenuation_distance;\n    _11031 = param_4.hair;\n    _11032 = param_4.hair_shift;\n    _11033 = param_4.hair_secondary_shift;\n    _11034 = param_4.hair_secondary_color;\n    _11035 = param_4.hair_wrap;\n    _11036 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10972;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11011 = param_7;\n    _11013 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11011, _11012, _11013, _11014, _11015, _11016, _11017, _11018, _11019, _11020, _11021, _11022, _11023, _11024, _11025, _11026, _11027, _11028, _11029, _11030, _11031, _11032, _11033, _11034, _11035, _11036);\n        vec3 param_10 = _10972;\n        fa_apply_weather(param_9, param_10);\n        _11011 = param_9.albedo;\n        _11012 = param_9.alpha;\n        _11013 = param_9.normal;\n        _11014 = param_9.metallic;\n        _11015 = param_9.roughness;\n        _11016 = param_9.occlusion;\n        _11017 = param_9.emission;\n        _11018 = param_9.clearcoat;\n        _11019 = param_9.clearcoat_roughness;\n        _11020 = param_9.sheen_color;\n        _11021 = param_9.sheen_roughness;\n        _11022 = param_9.anisotropy;\n        _11023 = param_9.anisotropy_rotation;\n        _11024 = param_9.specular;\n        _11025 = param_9.ior;\n        _11026 = param_9.specular_color;\n        _11027 = param_9.transmission;\n        _11028 = param_9.thickness;\n        _11029 = param_9.attenuation_color;\n        _11030 = param_9.attenuation_distance;\n        _11031 = param_9.hair;\n        _11032 = param_9.hair_shift;\n        _11033 = param_9.hair_secondary_shift;\n        _11034 = param_9.hair_secondary_color;\n        _11035 = param_9.hair_wrap;\n        _11036 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11011;\n    }\n    else\n    {\n        vec3 _10575 = _11013;\n        vec3 _10576 = normalize(_10575);\n        _11013 = _10576;\n        vec3 param_11 = _10576;\n        SurfaceInput param_12 = SurfaceInput(fa_world_pos, _10972, fa_world_tangent, _10488, fa_vertex_color, _10516, gl_FrontFacing);\n        Surface param_13 = Surface(_11011, _11012, _11013, _11014, _11015, _11016, _11017, _11018, _11019, _11020, _11021, _11022, _11023, _11024, _11025, _11026, _11027, _11028, _11029, _11030, _11031, _11032, _11033, _11034, _11035, _11036);\n        vec3 param_14 = fa_indirect_diffuse(param_11);\n        vec3 lit = ambient(param_12, param_13, param_14);\n        int _10595 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _10595; ln++)\n        {\n            int param_15 = ln;\n            int _10608 = fa_cl_light(param_15);\n            int param_16 = _10608;\n            if (fa_baked_keep(param_16) <= 0.0)\n            {\n                continue;\n            }\n            int param_17 = _10608;\n            vec3 param_18 = fa_world_pos;\n            vec3 param_19 = _10972;\n            vec3 param_20 = _10972;\n            vec3 param_21 = _10972;\n            bool param_22 = true;\n            LightSample _10629 = fa_light_shadowed(param_17, param_18, param_19, param_20, param_21, param_22);\n            SurfaceInput param_23 = SurfaceInput(fa_world_pos, _10972, fa_world_tangent, _10488, fa_vertex_color, _10516, gl_FrontFacing);\n            Surface param_24 = Surface(_11011, _11012, _11013, _11014, _11015, _11016, _11017, _11018, _11019, _11020, _11021, _11022, _11023, _11024, _11025, _11026, _11027, _11028, _11029, _11030, _11031, _11032, _11033, _11034, _11035, _11036);\n            LightSample param_25 = _10629;\n            lit += light(param_23, param_24, param_25);\n        }\n        result = lit;\n    }\n    vec3 _10644 = result;\n    vec3 _10645 = _10644 + _11017;\n    result = _10645;\n    vec3 param_26 = _10645;\n    vec3 param_27 = fa_world_pos;\n    result = fa_shadow_debug(param_26, param_27);\n    bool _10654 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10661;\n    if (!_10654)\n    {\n        _10661 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10661 = _10654;\n    }\n    if (_10661)\n    {\n        bool _10677;\n        if (_10495)\n        {\n            _10677 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _10677 = _10495;\n        }\n        vec4 _10678;\n        if (_10677)\n        {\n            _10678 = fa_mesh_fs_params[69];\n        }\n        else\n        {\n            _10678 = fa_mesh_fs_params[0];\n        }\n        vec3 _10688 = fa_world_pos - _10678.xyz;\n        float _10694 = dot(_10688, fa_mesh_fs_params[9].xyz);\n        bool _10698 = fa_mesh_fs_params[9].w > 0.5;\n        float _10699;\n        if (_10698)\n        {\n            _10699 = _10694;\n        }\n        else\n        {\n            _10699 = length(_10688);\n        }\n        float _10711 = _10699 - fa_mesh_fs_params[8].x;\n        if (_10711 > 0.0)\n        {\n            float _10720 = fa_mesh_fs_params[7].w * _10711;\n            float tau = _10720 * _10720;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10736;\n                if (_10698)\n                {\n                    _10736 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10694);\n                }\n                else\n                {\n                    bool _10756;\n                    if (_10495)\n                    {\n                        _10756 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n                    }\n                    else\n                    {\n                        _10756 = _10495;\n                    }\n                    vec4 _10757;\n                    if (_10756)\n                    {\n                        _10757 = fa_mesh_fs_params[69];\n                    }\n                    else\n                    {\n                        _10757 = fa_mesh_fs_params[0];\n                    }\n                    _10736 = _10757.y;\n                }\n                float _10776 = mix(_10736, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10699, 0.0, 1.0));\n                float _10780 = fa_world_pos.y - _10776;\n                float _10785 = _10776 - fa_mesh_fs_params[8].z;\n                float _10790 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10793 = _10785 <= 0.0;\n                bool _10794 = !_10793;\n                bool _10800;\n                if (_10794)\n                {\n                    _10800 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10800 = _10793;\n                }\n                float _10801;\n                if (_10800)\n                {\n                    _10801 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10801 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10785, 80.0));\n                }\n                bool _10828;\n                if (_10794)\n                {\n                    _10828 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10828 = _10793;\n                }\n                float _10829;\n                if (_10828)\n                {\n                    _10829 = fa_mesh_fs_params[8].y * _10785;\n                }\n                else\n                {\n                    _10829 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10785, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10854 = _10790 <= 0.0;\n                bool _10861;\n                if (!_10854)\n                {\n                    _10861 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10861 = _10854;\n                }\n                float _10862;\n                if (_10861)\n                {\n                    _10862 = fa_mesh_fs_params[8].y * _10790;\n                }\n                else\n                {\n                    _10862 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10790, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10889;\n                if (abs(_10780) < 0.001000000047497451305389404296875)\n                {\n                    _10889 = _10801;\n                }\n                else\n                {\n                    _10889 = (_10862 - _10829) / _10780;\n                }\n                tau += (_10711 * max(_10889, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10699 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_28 = result;\n        vec3 _10959 = fa_retro_depth(param_28);\n        result = _10959;\n    }\n    fa_frag_color = vec4(result, _11012);\n}\n\n",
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
            "inst_name": "_713",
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
            "inst_name": "_2392",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _733 = _574.world_pos;\n    fa_world_pos = _733;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_733, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_713",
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
            "inst_name": "_2392",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _720 = _566.world_pos;\n    fa_world_pos = _720;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_720, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_713",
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
            "inst_name": "_2392",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1002 = _833.world_pos;\n    fa_world_pos = _1002;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1002, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_713",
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
            "inst_name": "_2392",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _612 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_612, 1.0);\n    fa_world_pos = _612;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_612 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[71];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _655;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _655 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _655 = uv;\n    }\n    return _655;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _195;\n    if (info.x < 0.0)\n    {\n        _195 = (-1.0) - info.x;\n    }\n    else\n    {\n        _195 = info.x;\n    }\n    int _207 = int(_195);\n    int param = _207 + (level >> 1);\n    vec4 _214 = fa_vt_texel(param);\n    vec2 _219;\n    if ((level & 1) == 0)\n    {\n        _219 = _214.xy;\n    }\n    else\n    {\n        _219 = _214.zw;\n    }\n    vec2 _238 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _241 = fract(uv);\n    vec2 _256 = min(floor((_241 * _238) * vec2(0.0078125)), ceil(_238 * vec2(0.0078125)) - vec2(1.0));\n    int _272 = (int(_219.x) + (int(_256.y) * int(_219.y))) + int(_256.x);\n    int param_1 = (_207 + 8) + (_272 >> 2);\n    vec4 _281 = fa_vt_texel(param_1);\n    int _285 = _272 & 3;\n    float _289;\n    if (_285 == 0)\n    {\n        _289 = _281.x;\n    }\n    else\n    {\n        float _297;\n        if (_285 == 1)\n        {\n            _297 = _281.y;\n        }\n        else\n        {\n            float _305;\n            if (_285 == 2)\n            {\n                _305 = _281.z;\n            }\n            else\n            {\n                _305 = _281.w;\n            }\n            _297 = _305;\n        }\n        _289 = _297;\n    }\n    float _319 = max(_289 - 1.0, 0.0);\n    float _324 = floor(_319 * 0.000244140625);\n    float _329 = _319 - (_324 * 4096.0);\n    float _334 = floor(_329 * 0.015625);\n    vec2 _350 = max(floor(info.yz * exp2(-_324)), vec2(1.0));\n    return vec4((((vec2(_329 - (_334 * 64.0), _334) * 136.0) + vec2(4.0)) + clamp((_241 * _350) - (min(floor(_256 * exp2(float(level) - _324)), ceil(_350 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _350 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _407 = dx * info.yz;\n    vec2 _412 = dy * info.yz;\n    float _416 = dot(_407, _407);\n    float _420 = dot(_412, _412);\n    float _442 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _453 = clamp((0.5 * log2(max(max(min(_416, _420), max(_416, _420) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _442);\n    float _456 = floor(_453);\n    weight = _453 - _456;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_456);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_456 + 1.0, _442));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _483 = dx * tap.zw;\n    vec2 _488 = dy * tap.zw;\n    float _496 = max(length(_483), length(_488)) * side;\n    float _500;\n    if (_496 > 4.0)\n    {\n        _500 = 4.0 / _496;\n    }\n    else\n    {\n        _500 = 1.0;\n    }\n    return vec4(_483 * _500, _488 * _500);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _542 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _548 = min(_542, vec2(128.0) - _542);\n    vec3 _563 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _574 = bvec3(min(_548.x, _548.y) < 2.0);\n    return vec4(vec3(_574.x ? vec3(0.0).x : _563.x, _574.y ? vec3(0.0).y : _563.y, _574.z ? vec3(0.0).z : _563.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _631 = fa_linear_to_srgb(param);\n        c = _631;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _639 = fa_srgb_to_linear(param_1);\n            c = _639;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _103;\n    if (i.front_facing)\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    vec3 _127 = normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    vec3 _155 = normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    vec3 _158;\n    if (i.front_facing)\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _682 = dFdx(i.uv);\n    vec2 _686 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _682;\n        vec2 param_3 = _686;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _682;\n        vec2 param_9 = _686;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _728 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _682;\n        vec2 param_13 = _686;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _739 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _728.xy, _728.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _739.xy, _739.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _798 = fa_tex_fix(param_21, param_22);\n    vec4 _1949 = base_t;\n    _1949.x = _798.x;\n    _1949.y = _798.y;\n    _1949.z = _798.z;\n    base_t = _1949;\n    vec4 _813 = (_1949 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1881 = i.world_normal;\n    vec2 _1904 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _835 = dFdx(i.uv);\n        vec2 _839 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _835;\n            vec2 param_26 = _839;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _835;\n            vec2 param_32 = _839;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _878 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _835;\n            vec2 param_36 = _839;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _889 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _878.xy, _878.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _889.xy, _889.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _948 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_948 * 2.0) - vec3(1.0);\n        bool _955 = fa_mesh_fs_params[57].w > 0.5;\n        bool _962;\n        if (_955)\n        {\n            _962 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _962 = _955;\n        }\n        if (_962)\n        {\n            _1904 = m.xy;\n        }\n        else\n        {\n            vec3 _971 = m;\n            vec2 _973 = _971.xy * fa_mesh_fs_params[6].x;\n            vec3 _1958 = _971;\n            _1958.x = _973.x;\n            _1958.y = _973.y;\n            m = _1958;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1958;\n            _1881 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _987 = dFdx(i.uv);\n    vec2 _991 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _987;\n        vec2 param_51 = _991;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _987;\n        vec2 param_57 = _991;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _1030 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _987;\n        vec2 param_61 = _991;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _1041 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1030.xy, _1030.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1041.xy, _1041.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1099 = fa_tex_fix(param_69, param_70);\n    vec4 _1962 = mrt;\n    _1962.x = _1099.x;\n    _1962.y = _1099.y;\n    _1962.z = _1099.z;\n    mrt = _1962;\n    vec2 _1125 = dFdx(i.uv);\n    vec2 _1129 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1125;\n        vec2 param_74 = _1129;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1125;\n        vec2 param_80 = _1129;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _1168 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1125;\n        vec2 param_84 = _1129;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _1179 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1168.xy, _1168.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1179.xy, _1179.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1239 = fa_tex_fix(param_92, param_93);\n    vec2 _1251 = dFdx(i.uv);\n    vec2 _1255 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1251;\n        vec2 param_97 = _1255;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1251;\n        vec2 param_103 = _1255;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _1294 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1251;\n        vec2 param_107 = _1255;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _1305 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1294.xy, _1294.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1305.xy, _1305.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1369 = fa_tex_fix(param_115, param_116);\n    float _1886 = fa_mesh_fs_params[20].x;\n    float _1887 = fa_mesh_fs_params[20].y;\n    float _1890 = fa_mesh_fs_params[20].z;\n    float _1889 = fa_mesh_fs_params[21].w;\n    float _1892 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1886 *= _1239.y;\n            _1887 *= _1239.z;\n            _1889 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1890 *= mrt.x;\n            _1892 *= mrt.w;\n        }\n    }\n    return Surface(_813.xyz, _813.w, _1881, clamp(fa_mesh_fs_params[5].x * _1099.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1099.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1239.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1369), _1886, _1887, fa_mesh_fs_params[21].xyz, _1889, _1890, fa_mesh_fs_params[20].w, _1892, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1904);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1752 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1752 = -_1752;\n    }\n    vec2 param = fa_uv;\n    vec2 _1537 = fa_retro_uv(param);\n    bool _1545 = fa_mesh_fs_params[70].x > 0.0;\n    bool _1553;\n    if (_1545)\n    {\n        _1553 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _1553 = _1545;\n    }\n    vec4 _1554;\n    if (_1553)\n    {\n        _1554 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _1554 = fa_mesh_fs_params[0];\n    }\n    vec3 _1567 = normalize(_1554.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1752, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1752, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1582 = normalize(param_3.normal);\n    vec3 _1597 = normalize(vec3(dot(fa_pre_r0, _1582), dot(fa_pre_r1, _1582), dot(fa_pre_r2, _1582)));\n    float _1609 = _1597.z;\n    vec2 e = _1597.xy / vec2((abs(_1597.x) + abs(_1597.y)) + abs(_1609));\n    if (_1609 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1652 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1659;\n    if (_1652)\n    {\n        _1659 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1088 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1088, 1.0);\n    fa_world_pos = _1088;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1088 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1150 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1150, 1.0);\n    fa_world_pos = _1150;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1150 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1587 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1587, 1.0);\n    fa_world_pos = _1587;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1587 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
