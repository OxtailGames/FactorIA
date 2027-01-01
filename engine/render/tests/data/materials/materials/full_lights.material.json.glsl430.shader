{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "e49441ad4b9af224b28a78c063249304fba3e68381cd3c48a8a691d034ef2201",
  "slang": "glsl430",
  "params": [
    "base"
  ],
  "textures": [],
  "full": true,
  "shadow": "none",
  "prepass": false,
  "passes": [
    {
      "name": "main",
      "cull": "back",
      "depthTest": true,
      "depthWrite": true,
      "blend": "none",
      "program": "mesh",
      "programSkin": "mesh_skin"
    }
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 0) out vec3 v_pos;\nlayout(location = 1) out vec3 v_normal;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 2) out vec4 v_shadow;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _49 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_49 >> 16) & 255), float((_49 >> 8) & 255), float(_49 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvec3 fa_world_direction(vec3 n)\n{\n    vec3 _111 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_111 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _111) < 0.0) ? (-1.0) : 1.0));\n}\n\nvec4 fa_shadow_coord(vec3 world)\n{\n    return vec4(world, 1.0);\n}\n\nvoid fa_user_main()\n{\n    vec3 param = fa_position;\n    vec3 _157 = fa_world_position(param);\n    v_pos = _157;\n    vec3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    vec3 param_2 = _157;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_157, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    fa_model = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    fa_user_main();\n}\n\n",
      "fs": "#version 430\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_full_light_tex_fa_full_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_full_light_atlas_fa_env_smp;\nlayout(binding = 2) uniform sampler2D fa_full_shadow_tex_fa_full_shadow_smp;\nlayout(binding = 3) uniform sampler2D fa_full_screen_tex_fa_full_shadow_smp;\n\nlayout(location = 1) in vec3 v_normal;\nlayout(location = 0) in vec3 v_pos;\nlayout(location = 2) in vec4 v_shadow;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nvec3 fa_light_tint;\nbool fa_light_is_area;\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(fa_mesh_fs_params[10].x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_full_light_tex_fa_full_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_full_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_full_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_cloud_shadow(vec4 e, vec2 centre, vec3 p, vec3 l)\n{\n    vec2 _769 = ((p.xz - ((l.xz / vec2(max(l.y, 0.07999999821186065673828125))) * p.y)) * vec2(e.w, -e.w)) + vec2(0.5);\n    vec2 _782 = abs(_769 - ((centre * vec2(e.w, -e.w)) + vec2(0.5)));\n    float _788 = floor(e.z * 0.000244140625);\n    vec2 param = vec2(e.z - (_788 * 4096.0), _788);\n    vec2 param_1 = fract(_769);\n    return mix(mix(fa_cookie_sample(param, param_1), vec3(e.x), vec3(clamp((max(_782.x, _782.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), vec3(1.0), vec3(clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _925 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _938 = (c - (ru * hx)) - p;\n        vec3 _944 = ru * (2.0 * hx);\n        float _950 = max(dot(_944, _944), 9.9999999392252902907785028219223e-09);\n        float _954 = dot(_938, _944);\n        float t = clamp((-_954) / _950, 0.0, 1.0);\n        if (_925)\n        {\n            float _969 = dot(r, _944);\n            float _975 = _950 - (_969 * _969);\n            if (abs(_975) > (9.9999997473787516355514526367188e-06 * _950))\n            {\n                t = clamp(((dot(r, _938) * _969) - _954) / _975, 0.0, 1.0);\n            }\n        }\n        return (p + _938) + (_944 * t);\n    }\n    vec3 q = p;\n    float _1007 = dot(r, axis);\n    bool _1014;\n    if (_925)\n    {\n        _1014 = abs(_1007) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1014 = _925;\n    }\n    if (_1014)\n    {\n        float _1024 = dot(c - p, axis) / _1007;\n        if (_1024 > 0.0)\n        {\n            q = p + (r * _1024);\n        }\n    }\n    vec3 _1037 = q - c;\n    vec2 xy = vec2(dot(_1037, ru), dot(_1037, uu));\n    if (shape > 0.5)\n    {\n        float _1052 = length(xy);\n        if (_1052 > hx)\n        {\n            xy *= (hx / _1052);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _530 = abs(d);\n    float _532 = _530.x;\n    float _534 = _530.y;\n    bool _535 = _532 >= _534;\n    bool _543;\n    if (_535)\n    {\n        _543 = _532 >= _530.z;\n    }\n    else\n    {\n        _543 = _535;\n    }\n    int _544;\n    if (_543)\n    {\n        _544 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _557;\n        if (_534 >= _530.z)\n        {\n            _557 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _557 = (d.z > 0.0) ? 4 : 5;\n        }\n        _544 = _557;\n    }\n    return _544;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _844 = dot(d, right);\n    float _848 = dot(d, up);\n    float _859;\n    if (((_844 * _844) + (_848 * _848)) > 1.0000000133514319600180897396058e-10)\n    {\n        _859 = atan(_848, _844) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _859 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_859 - floor(_859)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1090 = fa_light_base(param);\n    bool _1094 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1090;\n    vec4 _1098 = fa_light_texel(param_1);\n    int param_2 = _1090 + 1;\n    vec4 _1103 = fa_light_texel(param_2);\n    float _1106 = _1103.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1117 = _1094 && (_1106 > 2.5);\n    fa_light_is_area = _1117;\n    bool _1119 = _1106 < 0.5;\n    vec3 l;\n    if (_1119)\n    {\n        l = normalize(_1098.xyz);\n        if (_1094)\n        {\n            int param_3 = _1090 + 6;\n            vec4 _1134 = fa_light_texel(param_3);\n            float _1136 = _1134.z;\n            if (_1136 > 0.5)\n            {\n                int param_4 = _1090 + 4;\n                vec4 _1144 = fa_light_texel(param_4);\n                int param_5 = _1090 + 5;\n                vec4 _1149 = fa_light_texel(param_5);\n                bool _1170 = _1136 < 1.5;\n                bool _1177;\n                if (!_1170)\n                {\n                    _1177 = _1136 > 2.5;\n                }\n                else\n                {\n                    _1177 = _1170;\n                }\n                if (_1177)\n                {\n                    vec2 param_6 = _1134.xy;\n                    vec2 param_7 = fract(vec2(dot(world_pos, _1144.xyz) * _1144.w, (-dot(world_pos, _1149.xyz)) * _1149.w) + vec2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1136 > 1.5)\n                {\n                    int param_8 = _1090 + 7;\n                    int param_9 = _1090 + 2;\n                    vec4 param_10 = fa_light_texel(param_8);\n                    vec2 param_11 = vec2(_1134.w, fa_light_texel(param_9).w);\n                    vec3 param_12 = world_pos;\n                    vec3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        vec3 _1217 = _1098.xyz;\n        vec3 _1219 = _1217 - world_pos;\n        vec3 to_light = _1219;\n        float _1222 = length(_1219);\n        float reach = _1222;\n        bool front = true;\n        if (_1117)\n        {\n            int param_14 = _1090 + 7;\n            reach = max(_1222 - fa_light_texel(param_14).w, 0.0);\n            int param_15 = _1090 + 4;\n            vec4 _1244 = fa_light_texel(param_15);\n            int param_16 = _1090 + 5;\n            vec4 _1249 = fa_light_texel(param_16);\n            int param_17 = _1090 + 6;\n            vec4 _1254 = fa_light_texel(param_17);\n            float _1255 = _1254.w;\n            int param_18 = _1090 + 2;\n            vec3 _1262 = normalize(fa_light_texel(param_18).xyz);\n            bool _1264 = _1255 > 1.5;\n            bool _1272;\n            if (!_1264)\n            {\n                _1272 = dot(_1262, to_light) < 0.0;\n            }\n            else\n            {\n                _1272 = _1264;\n            }\n            front = _1272;\n            vec3 r = vec3(0.0);\n            vec3 _1281 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1285 = dot(n, n) > 0.5;\n            bool _1293;\n            if (_1285)\n            {\n                _1293 = dot(_1281, _1281) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1293 = _1285;\n            }\n            if (_1293)\n            {\n                r = reflect(-normalize(_1281), normalize(n));\n            }\n            vec3 param_19 = _1217;\n            vec3 param_20 = _1262;\n            vec3 param_21 = _1244.xyz;\n            vec3 param_22 = _1249.xyz;\n            float param_23 = _1244.w;\n            float param_24 = _1249.w;\n            float param_25 = _1255;\n            vec3 param_26 = world_pos;\n            vec3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1329 = length(to_light);\n        dist = _1329;\n        l = to_light / vec3(max(_1329, 9.9999997473787516355514526367188e-05));\n        float _1343 = reach / max(_1098.w, 0.001000000047497451305389404296875);\n        float _1349 = clamp(1.0 - (_1343 * _1343), 0.0, 1.0);\n        float _1351;\n        if (front)\n        {\n            _1351 = _1349 * _1349;\n        }\n        else\n        {\n            _1351 = 0.0;\n        }\n        atten = _1351;\n        bool _1362 = _1106 < 2.5;\n        if ((_1106 > 1.5) && _1362)\n        {\n            int param_28 = _1090 + 2;\n            vec4 _1370 = fa_light_texel(param_28);\n            float _1380 = _1370.w;\n            int param_29 = _1090 + 3;\n            vec4 _1385 = fa_light_texel(param_29);\n            float _1386 = _1385.x;\n            float cos_inner = _1386;\n            if (_1386 > 1.5)\n            {\n                cos_inner = mix(_1380, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1380, cos_inner, dot(-l, normalize(_1370.xyz)));\n        }\n        if (_1094 && (_1106 < 1.5))\n        {\n            int param_30 = _1090 + 6;\n            vec4 _1410 = fa_light_texel(param_30);\n            if (_1410.z > 0.5)\n            {\n                vec3 _1418 = -to_light;\n                int param_31 = _1090 + 4;\n                int param_32 = _1090 + 5;\n                vec3 _1432 = fa_light_texel(param_31).xyz;\n                vec3 _1436 = fa_light_texel(param_32).xyz;\n                vec3 _1445 = vec3(dot(_1418, _1432), dot(_1418, _1436), dot(_1418, cross(_1432, _1436)));\n                vec3 param_33 = _1445;\n                int _1449 = fa_cube_face(param_33);\n                int param_34 = _1449;\n                vec3 param_35;\n                vec3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                vec2 _1476 = vec2(dot(_1445, cross(param_35, param_36)), dot(_1445, param_36)) / vec2(max(dot(_1445, param_35), 9.9999997473787516355514526367188e-05));\n                int _1480 = _1449 / 3;\n                vec2 param_37 = _1410.xy + (vec2(float(_1449 - (_1480 * 3)), float(_1480)) * 256.0);\n                vec2 param_38 = vec2(0.5 + (0.5 * _1476.x), 0.5 - (0.5 * _1476.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1090 + 7;\n            vec4 _1510 = fa_light_texel(param_39);\n            if (_1510.z > 0.5)\n            {\n                int param_40 = _1090 + 2;\n                int param_41 = _1090 + 4;\n                int param_42 = _1090 + 5;\n                vec2 param_43 = _1510.xy;\n                vec3 param_44 = -l;\n                vec3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                vec3 param_46 = fa_light_texel(param_41).xyz;\n                vec3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1094 && _1362)\n            {\n                int param_48 = _1090 + 6;\n                vec4 _1557 = fa_light_texel(param_48);\n                int param_49 = _1090 + 7;\n                vec4 _1562 = fa_light_texel(param_49);\n                bool _1565 = _1557.z > 0.5;\n                bool _1572;\n                if (!_1565)\n                {\n                    _1572 = _1562.z > 0.5;\n                }\n                else\n                {\n                    _1572 = _1565;\n                }\n                if (_1572)\n                {\n                    int param_50 = _1090 + 2;\n                    vec4 _1579 = fa_light_texel(param_50);\n                    vec3 _1583 = normalize(_1579.xyz);\n                    int param_51 = _1090 + 4;\n                    vec4 _1588 = fa_light_texel(param_51);\n                    int param_52 = _1090 + 5;\n                    vec4 _1593 = fa_light_texel(param_52);\n                    if (_1565)\n                    {\n                        vec3 _1601 = -to_light;\n                        float _1608 = _1579.w;\n                        float _1624 = 0.5 / max(dot(_1601, _1583) * (sqrt(max(1.0 - (_1608 * _1608), 0.0)) / max(_1608, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_53 = _1557.xy;\n                        vec2 param_54 = vec2(0.5 + (dot(_1601, _1588.xyz) * _1624), 0.5 - (dot(_1601, _1593.xyz) * _1624));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1562.z > 0.5)\n                    {\n                        vec2 param_55 = _1562.xy;\n                        vec3 param_56 = -l;\n                        vec3 param_57 = _1583;\n                        vec3 param_58 = _1588.xyz;\n                        vec3 param_59 = _1593.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _4480 = _1103.xyz * atten;\n    if (_1094)\n    {\n        _4480 *= fa_light_tint;\n    }\n    int _1693;\n    if (_1119)\n    {\n        _1693 = 0;\n    }\n    else\n    {\n        _1693 = ((_1106 > 1.5) && (_1106 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _4480, atten, 1.0, dist, _1693);\n}\n\nbool fa_light_reaches(int li)\n{\n    if (fa_mesh_fs_params[53].y < 0.5)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) != 0;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1759;\n    if (i == 0)\n    {\n        _1759 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _1777;\n        if (i == 1)\n        {\n            _1777 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _1785;\n            if (i == 2)\n            {\n                _1785 = fa_shadows[24].z;\n            }\n            else\n            {\n                _1785 = fa_shadows[24].w;\n            }\n            _1777 = _1785;\n        }\n        _1759 = _1777;\n    }\n    return _1759;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2231 = fa_vsm_texel(param);\n    int _2234 = entry & 3;\n    float _2237;\n    if (_2234 == 0)\n    {\n        _2237 = _2231.x;\n    }\n    else\n    {\n        float _2245;\n        if (_2234 == 1)\n        {\n            _2245 = _2231.y;\n        }\n        else\n        {\n            float _2253;\n            if (_2234 == 2)\n            {\n                _2253 = _2231.z;\n            }\n            else\n            {\n                _2253 = _2231.w;\n            }\n            _2245 = _2253;\n        }\n        _2237 = _2245;\n    }\n    return _2237;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2280 = 0.125 * exp2(float(level));\n    float _2286 = exp2(float(got - level));\n    float _2309 = _2280 * _2286;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2280)) + vec2(0.5))) / vec2(_2286)) * _2309), _2309, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2328 = 0.125 * exp2(float(level));\n    vec2 _2337 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2328));\n    float _2339 = _2337.x;\n    bool _2340 = _2339 < 0.0;\n    bool _2347;\n    if (!_2340)\n    {\n        _2347 = _2337.y < 0.0;\n    }\n    else\n    {\n        _2347 = _2340;\n    }\n    bool _2354;\n    if (!_2347)\n    {\n        _2354 = _2339 >= 64.0;\n    }\n    else\n    {\n        _2354 = _2347;\n    }\n    bool _2361;\n    if (!_2354)\n    {\n        _2361 = _2337.y >= 64.0;\n    }\n    else\n    {\n        _2361 = _2354;\n    }\n    if (_2361)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _2377 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2337)) & ivec2(63);\n    int param = level;\n    int param_1 = (_2377.y * 64) + _2377.x;\n    float _2389 = fa_vsm_entry(param, param_1);\n    if (_2389 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2403 = (int(_2389 + 0.5) >> 14) & 15;\n    if (_2403 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2403;\n        vec2 param_4 = _2337;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2389);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2337 * _2328), _2328, _2389);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _2440 = int(found.w + 0.5);\n    int _2448 = (_2440 & 16383) - 1;\n    int _2454 = int(fa_shadows[44].w + 0.5);\n    float _2458 = found.z * 0.0078125;\n    float _2463;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2463 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2463 = found.z * 0.01171875;\n    }\n    float _2476 = _2463 * b.z;\n    int _2502 = _2448 / _2454;\n    vec2 _2513 = vec2(float(_2448 - (_2502 * _2454)), float(_2502)) * 136.0;\n    uv = ((_2513 + vec2(4.0)) + clamp((((a.xy + (a.zw * _2476)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_2513 + vec2(0.5)) / fa_shadows[46].xy, (_2513 + vec2(135.5)) / fa_shadows[46].xy);\n    float _2547 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _2552;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2552 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2552 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _2476)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_2552 * (1.0 + (0.5 * b.w))) / _2547), _2458, _2547, ((_2458 * min(b.w, 3.0)) * 0.5) / _2547);\n    fa_vsm_fresh = float(_2440 >> 18);\n    return (_2440 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2078 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2083 = clamp(dot(n, l), 0.0, 1.0);\n    float _2089 = sqrt(1.0 - (_2083 * _2083));\n    float _2097 = min(_2089 / max(_2083, 0.20000000298023223876953125), 4.0);\n    float _2102;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2102 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2102 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2127 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2102 * _2089)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2127.xy;\n    z = vec4(0.0);\n    float _2135 = _2127.x;\n    bool _2138 = _2135 < rect.x;\n    bool _2147;\n    if (!_2138)\n    {\n        _2147 = _2135 > rect.z;\n    }\n    else\n    {\n        _2147 = _2138;\n    }\n    bool _2156;\n    if (!_2147)\n    {\n        _2156 = _2127.y < rect.y;\n    }\n    else\n    {\n        _2156 = _2147;\n    }\n    bool _2165;\n    if (!_2156)\n    {\n        _2165 = _2127.y > rect.w;\n    }\n    else\n    {\n        _2165 = _2156;\n    }\n    bool _2172;\n    if (!_2165)\n    {\n        _2172 = _2127.z > 1.0;\n    }\n    else\n    {\n        _2172 = _2165;\n    }\n    if (_2172)\n    {\n        return false;\n    }\n    float _2181;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2181 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2181 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2127.z - ((_2181 * (1.0 + (0.5 * _2097))) / _2078), fa_shadows[ci * 1 + 20].x, _2078, ((fa_shadows[ci * 1 + 20].x * min(_2097, 3.0)) * 0.5) / _2078);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_full_shadow_tex_fa_full_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _1818 = fa_shadow_depth(param, param_1);\n    float _1822;\n    if (conv.x < 0.5)\n    {\n        _1822 = _1818;\n    }\n    else\n    {\n        _1822 = (conv.y * conv.z) / (conv.z - (_1818 * (conv.z - conv.y)));\n    }\n    return _1822;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1720;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _1720 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1720 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_1720, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1868 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _1874 = vec2(cos(_1868), sin(_1868));\n    vec2 dir = _1874;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1883;\n        if (k < 0.0)\n        {\n            _1883 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1883 = k;\n        }\n        float _1907 = clamp((_1883 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1926 = sqrt((float(i) + 0.5) * 0.0625) * _1907;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _1926));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _1940 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1940 < (zr - (_1926 * plane)))\n            {\n                sum += _1940;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1968 = sum / cnt;\n        float _1978;\n        if (k < 0.0)\n        {\n            _1978 = (-k) / max(_1968, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1978 = k;\n        }\n        fa_shadow_want = ((max(zr - _1968, 0.0) * unit) * _1978) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _1874;\n    }\n    float lit = 0.0;\n    int _2013 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2013; i_1++)\n    {\n        float _2032 = sqrt((float(i_1) + 0.5) / float(_2013)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2032));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2032 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2013);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3537 = int(fa_shadows[25].x + 0.5);\n    if (_3537 < 1)\n    {\n        return 1.0;\n    }\n    bool _3546 = fa_shadows[29].y > 0.5;\n    float _3556 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _3559;\n    if (_3546)\n    {\n        _3559 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _3537 - 1;\n        _3559 = fa_shadow_split_at(param);\n    }\n    if (_3556 > _3559)\n    {\n        return 1.0;\n    }\n    int _3581 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3546)\n    {\n        int _3598 = int(fa_shadows[45].w + 0.5);\n        float _3613 = log2(max(((fa_shadows[45].x * _3556) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _3618 = clamp(int(floor(_3613)), 0, _3598);\n        own = _3618;\n        if (((fa_shadows[25].y > 0.0) && (_3613 > 0.0)) && (_3618 < _3598))\n        {\n            t = clamp((fract(_3613) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _3643 = (_3581 == 2) && (own < _3598);\n        wide = _3643;\n        int _3645;\n        if (_3643)\n        {\n            _3645 = min((own + 2), _3598);\n        }\n        else\n        {\n            _3645 = own;\n        }\n        m = _3645;\n        end = _3598 + 1;\n        tries = _3598 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3661 = _3537 > 1;\n        bool _3668;\n        if (_3661)\n        {\n            _3668 = _3556 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3668 = _3661;\n        }\n        if (_3668)\n        {\n            m = 1;\n        }\n        bool _3672 = _3537 > 2;\n        bool _3679;\n        if (_3672)\n        {\n            _3679 = _3556 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3679 = _3672;\n        }\n        if (_3679)\n        {\n            m = 2;\n        }\n        bool _3683 = _3537 > 3;\n        bool _3690;\n        if (_3683)\n        {\n            _3690 = _3556 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3690 = _3683;\n        }\n        if (_3690)\n        {\n            m = 3;\n        }\n        int _3694 = min(_3537, 4);\n        end = _3694;\n        tries = _3694;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_3546)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _3730 = clamp(dot(n, l), 0.0, 1.0);\n        float _3736 = sqrt(1.0 - (_3730 * _3730));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _3736, min(_3736 / max(_3730, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _3829;\n    int _3900;\n    float _3928;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_3546)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _3783 = fa_vsm_page_at(param_1, param_2);\n            float _3785 = _3783.w;\n            bool _3786 = _3785 >= 0.0;\n            has = _3786;\n            none = (_3785 > (-1.5)) && (!_3786);\n            if (_3786)\n            {\n                vec4 param_3 = _3783;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _3806 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3806;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _3822 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3822;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _3829 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _3829 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _3581;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _3829;\n            float _3871 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _3871;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _3900 = end;\n            }\n            else\n            {\n                _3900 = m + 1;\n            }\n            m = _3900;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3546)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _3928 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _3928 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _3947 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _3928, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_3556 - (fa_shadow_split_at(param_29) - _3947)) / _3947, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3546)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3546)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _3996 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_3556 - (fa_shadows[24].x - _3996)) / _3996, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4017;\n        if ((found + 1) < _3537)\n        {\n            _4017 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4017 = 1.0;\n        }\n        s = mix(s, _4017, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(vec4 coord, vec3 n, vec3 l)\n{\n    vec3 param = coord.xyz / vec3(coord.w);\n    vec3 param_1 = n;\n    vec3 param_2 = l;\n    float _4045 = fa_shadow_sun(param, param_1, param_2);\n    return _4045;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _2611 = int(face.y + 0.5);\n    int _2622 = 32 >> _2611;\n    int _2625 = 32 >> ((want < _2611) ? _2611 : want);\n    int n = _2625;\n    vec2 _2637 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _2649 = ivec2(clamp(floor(_2637 * float(_2625)), vec2(0.0), vec2(float(_2625 - 1))));\n    ivec2 page = _2649;\n    int _2667 = (((((_2622 * _2622) - (_2625 * _2625)) * 4) / 3) + (_2649.y * _2625)) + _2649.x;\n    int param = int(face.x + 0.5) + (_2667 >> 2);\n    vec4 _2677 = fa_light_texel(param);\n    int _2680 = _2667 & 3;\n    float _2684;\n    if (_2680 == 0)\n    {\n        _2684 = _2677.x;\n    }\n    else\n    {\n        float _2692;\n        if (_2680 == 1)\n        {\n            _2692 = _2677.y;\n        }\n        else\n        {\n            float _2700;\n            if (_2680 == 2)\n            {\n                _2700 = _2677.z;\n            }\n            else\n            {\n                _2700 = _2677.w;\n            }\n            _2692 = _2700;\n        }\n        _2684 = _2692;\n    }\n    if (_2684 < 0.5)\n    {\n        return -1;\n    }\n    int _2719 = int(_2684 + 0.5);\n    int _2723 = (_2719 >> 14) & 15;\n    int _2725 = 32 >> _2723;\n    n = _2725;\n    float _2728 = float(_2725);\n    page = ivec2(clamp(floor(_2637 * _2728), vec2(0.0), vec2(float(_2725 - 1))));\n    int _2740 = (_2719 & 16383) - 1;\n    int _2745 = int(fa_shadows[44].w + 0.5);\n    float _2756 = ((2.0 * face.z) * q.z) / (_2728 * 128.0);\n    float _2761;\n    if (biases.y > 0.0)\n    {\n        _2761 = biases.y;\n    }\n    else\n    {\n        _2761 = 1.5 * _2756;\n    }\n    vec3 _2775 = q + (dq * _2761);\n    float _2783 = _2775.z;\n    int _2803 = _2740 / _2745;\n    vec2 _2813 = vec2(float(_2740 - (_2803 * _2745)), float(_2803)) * 136.0;\n    uv = ((_2813 + vec2(4.0)) + clamp(((((_2775.xy / vec2((2.0 * face.z) * max(_2783, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_2813 + vec2(0.5)) / fa_shadows[46].xy, (_2813 + vec2(135.5)) / fa_shadows[46].xy);\n    float _2843;\n    if (biases.x > 0.0)\n    {\n        _2843 = biases.x;\n    }\n    else\n    {\n        _2843 = 1.5 * _2756;\n    }\n    z = vec4(_2783 - (_2843 * (1.0 + (0.5 * biases.z))), _2756, (_2756 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_2719 >> 18);\n    return _2723;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2877 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2884;\n    if (!_2877)\n    {\n        _2884 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2884 = _2877;\n    }\n    if (_2884)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2897 = fa_light_texel(param);\n    float _2898 = _2897.x;\n    if (_2898 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2907 = int(_2898 + 0.5);\n    int param_1 = _2907;\n    vec4 _2911 = fa_light_texel(param_1);\n    int param_2 = _2907 + 1;\n    vec4 _2916 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2919 = _2911.y;\n    if (_2919 > 0.0)\n    {\n        float _2936 = 1.0 - smoothstep(0.75 * _2919, _2919, length(world - fa_shadows[27].xyz));\n        fade = _2936;\n        if (_2936 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _2944 = _2911.x;\n    bool _2945 = _2944 > 2.5;\n    int face = 0;\n    bool _2949 = _2944 > 3.5;\n    bool _2961;\n    if (!_2949)\n    {\n        bool _2954 = !_2945;\n        bool _2960;\n        if (_2954)\n        {\n            _2960 = _2944 > 1.5;\n        }\n        else\n        {\n            _2960 = _2954;\n        }\n        _2961 = _2960;\n    }\n    else\n    {\n        _2961 = _2949;\n    }\n    if (_2961)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2975 = clamp(dot(n, l), 0.0, 1.0);\n    float _2981 = sqrt(1.0 - (_2975 * _2975));\n    int _2986 = int(_2911.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2945)\n    {\n        int param_4 = _2907 + 2;\n        vec4 _3005 = fa_light_texel(param_4);\n        int param_5 = (_2907 + 3) + face;\n        vec4 _3012 = fa_light_texel(param_5);\n        if (_3012.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3023 = world - lpos;\n        vec3 axis;\n        if (_2949)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3023;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2981;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2907 + 4;\n            vec3 _3053 = fa_light_texel(param_12).xyz;\n            int param_13 = _2907 + 5;\n            vec3 _3059 = fa_light_texel(param_13).xyz;\n            int param_14 = _2907 + 6;\n            vec3 _3065 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3023, _3053), dot(_3023, _3059), dot(_3023, _3065));\n            vec3 _3085 = vec3(dot(n, _3053), dot(n, _3059), dot(n, _3065));\n            axis = _3085;\n            dq = _3085 * _2981;\n        }\n        planes = _3005.xy;\n        bool _3095 = q.z < _3005.x;\n        bool _3104;\n        if (!_3095)\n        {\n            _3104 = q.z > planes.y;\n        }\n        else\n        {\n            _3104 = _3095;\n        }\n        bool _3117;\n        if (!_3104)\n        {\n            _3117 = abs(q.x) > (_3005.w * q.z);\n        }\n        else\n        {\n            _3117 = _3104;\n        }\n        bool _3130;\n        if (!_3117)\n        {\n            _3130 = abs(q.y) > (_3005.w * q.z);\n        }\n        else\n        {\n            _3130 = _3117;\n        }\n        if (_3130)\n        {\n            return 1.0;\n        }\n        float _3137 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_2916.xy, min(sqrt(1.0 - (_3137 * _3137)) / max(abs(dot(n, _3023)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3012.xy, _3005.w, 0.0);\n        int _3211 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3005.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _2916.z)), int(_3012.z + 0.5), 5);\n        own = _3211;\n        bool _3216 = (_2986 == 2) && (_3211 < 5);\n        wide = _3216;\n        tries = _3216 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3225 = (_2907 + 2) + (face * 6);\n        int param_15 = _3225;\n        int param_16 = _3225 + 1;\n        int param_17 = _3225 + 3;\n        vec4 _3239 = fa_light_texel(param_17);\n        int param_18 = _3225 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3225 + 5;\n        vec4 _3248 = fa_light_texel(param_19);\n        float _3260 = _3248.x * max(dot(_3239, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3277 = clamp(dot(n, _3239.xyz), -1.0, 1.0);\n        float _3296 = min(sqrt(1.0 - (_3277 * _3277)) / max(abs(dot(n, world - lpos)) / max(dot(_3239, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3299 = _2916.y;\n        float _3301;\n        if (_3299 > 0.0)\n        {\n            _3301 = _3299;\n        }\n        else\n        {\n            _3301 = 1.5 * _3260;\n        }\n        vec4 _3321 = vec4(world + (n * (_3301 * _2981)), 1.0);\n        float _3325 = dot(_3239, _3321);\n        if (_3325 < _3248.y)\n        {\n            return 1.0;\n        }\n        vec2 _3342 = vec2(dot(fa_light_texel(param_15), _3321), dot(fa_light_texel(param_16), _3321)) / vec2(_3325);\n        uv = _3342;\n        bool _3347 = _3342.x < rect.x;\n        bool _3356;\n        if (!_3347)\n        {\n            _3356 = uv.x > rect.z;\n        }\n        else\n        {\n            _3356 = _3347;\n        }\n        bool _3365;\n        if (!_3356)\n        {\n            _3365 = uv.y < rect.y;\n        }\n        else\n        {\n            _3365 = _3356;\n        }\n        bool _3374;\n        if (!_3365)\n        {\n            _3374 = uv.y > rect.w;\n        }\n        else\n        {\n            _3374 = _3365;\n        }\n        if (_3374)\n        {\n            return 1.0;\n        }\n        float _3380 = _2916.x;\n        float _3382;\n        if (_3380 > 0.0)\n        {\n            _3382 = _3380;\n        }\n        else\n        {\n            _3382 = 1.5 * _3260;\n        }\n        z = vec4(_3325 - (_3382 * (1.0 + (0.5 * _3296))), _3260, (_3260 * min(_3296, 3.0)) * 0.5, 0.0);\n        planes = _3248.yz;\n    }\n    float s = -1.0;\n    int _3422;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _3454;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2945)\n        {\n            if (wide)\n            {\n                _3422 = min((own + 2), 5);\n            }\n            else\n            {\n                _3422 = own;\n            }\n            int param_20 = _3422;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _3443 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3443;\n            if (_3443 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3454 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _3454 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _2986;\n        float param_37 = _2911.w;\n        float param_38 = _3454;\n        float _3497 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_3497 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _3497;\n        if (_2945)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _3517;\n    if (s < 0.0)\n    {\n        _3517 = 1.0;\n    }\n    else\n    {\n        _3517 = mix(1.0, s, fade);\n    }\n    return _3517;\n}\n\nLightSample fa_light(int li, vec3 world_pos, vec3 gn, vec4 coord)\n{\n    int param = li;\n    vec3 param_1 = world_pos;\n    vec3 param_2 = gn;\n    LightSample _4061 = fa_light_sample_n(param, param_1, param_2);\n    vec3 _4493 = _4061.color;\n    float _4494 = _4061.attenuation;\n    float _4495 = _4061.shadow;\n    int param_3 = li;\n    if (!fa_light_reaches(param_3))\n    {\n        _4493 = vec3(0.0);\n        _4494 = 0.0;\n        return LightSample(_4061.direction, vec3(0.0), 0.0, _4495, _4061._distance, _4061.type);\n    }\n    if ((_4061.type == 0) && (li == 0))\n    {\n        vec4 param_4 = coord;\n        vec3 param_5 = gn;\n        vec3 param_6 = _4061.direction;\n        float _4087 = fa_shadow(param_4, param_5, param_6);\n        _4495 = _4087;\n        _4493 *= _4087;\n    }\n    else\n    {\n        bool _4098 = _4061.type != 0;\n        bool _4104;\n        if (_4098)\n        {\n            _4104 = _4494 > 0.0;\n        }\n        else\n        {\n            _4104 = _4098;\n        }\n        if (_4104)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _4061.direction;\n            float _4123 = fa_shadow_local(param_9, param_10, param_11, param_12, param_13);\n            _4495 = _4123;\n            _4493 *= _4123;\n        }\n    }\n    return LightSample(_4061.direction, _4493, _4494, _4495, _4061._distance, _4061.type);\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _239 = int(g0.w);\n    vec2 _254 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _259 = ivec2(_254);\n    ivec2 _270 = min((_259 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _275 = _254 - vec2(_259);\n    ivec2 _301 = ivec2((k - ((k / _239) * _239)) * int(g0.x), ((k / _239) * int(g0.y)) + int(g1.w));\n    vec4 _333 = vec4(_275.x);\n    return mix(mix(texelFetch(fa_full_screen_tex_fa_full_shadow_smp, _301 + _259, 0), texelFetch(fa_full_screen_tex_fa_full_shadow_smp, _301 + ivec2(_270.x, _259.y), 0), _333), mix(texelFetch(fa_full_screen_tex_fa_full_shadow_smp, _301 + ivec2(_259.x, _270.y), 0), texelFetch(fa_full_screen_tex_fa_full_shadow_smp, _301 + _270, 0), _333), vec4(_275.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _379 = clamp(r, 0.0, g1.y);\n    float _384;\n    if (_379 < g1.x)\n    {\n        _384 = _379 / g1.x;\n    }\n    else\n    {\n        _384 = 1.0 + (((g0.z - 1.0) * log(_379 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _409 = g0.z - 1.0;\n    int _411 = int(clamp(floor(_384), 0.0, _409));\n    float _415;\n    if (_411 == 0)\n    {\n        _415 = 0.0;\n    }\n    else\n    {\n        _415 = g1.x * exp((g1.z * float(_411 - 1)) / _409);\n    }\n    float _453 = clamp((_379 - _415) / max((g1.x * exp((g1.z * float(_411)) / _409)) - _415, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_411 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _411 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _411;\n    vec2 param_7 = s;\n    vec4 _479 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _482 = _479.w;\n    float _486 = max(_482 - lo.w, 0.0);\n    float _490;\n    if (_486 > 9.9999997473787516355514526367188e-05)\n    {\n        float _494 = -_486;\n        _490 = (1.0 - exp(_494 * _453)) / (1.0 - exp(_494));\n    }\n    else\n    {\n        _490 = _453;\n    }\n    return vec4(mix(lo.xyz, _479.xyz, vec3(_490)), exp(-mix(lo.w, _482, _453)));\n}\n\nvec3 fa_apply_fog(inout vec3 result, vec3 world_pos)\n{\n    bool _4136 = fa_mesh_fs_params[7].w > 0.0;\n    bool _4143;\n    if (!_4136)\n    {\n        _4143 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _4143 = _4136;\n    }\n    if (_4143)\n    {\n        vec3 _4151 = world_pos - fa_mesh_fs_params[0].xyz;\n        float _4157 = dot(_4151, fa_mesh_fs_params[9].xyz);\n        bool _4161 = fa_mesh_fs_params[9].w > 0.5;\n        float _4162;\n        if (_4161)\n        {\n            _4162 = _4157;\n        }\n        else\n        {\n            _4162 = length(_4151);\n        }\n        float _4174 = _4162 - fa_mesh_fs_params[8].x;\n        if (_4174 > 0.0)\n        {\n            float _4183 = fa_mesh_fs_params[7].w * _4174;\n            float tau = _4183 * _4183;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _4199;\n                if (_4161)\n                {\n                    _4199 = world_pos.y - (fa_mesh_fs_params[9].y * _4157);\n                }\n                else\n                {\n                    _4199 = fa_mesh_fs_params[0].y;\n                }\n                float _4220 = mix(_4199, world_pos.y, clamp(fa_mesh_fs_params[8].x / _4162, 0.0, 1.0));\n                float _4224 = world_pos.y - _4220;\n                float _4229 = _4220 - fa_mesh_fs_params[8].z;\n                float _4234 = world_pos.y - fa_mesh_fs_params[8].z;\n                bool _4237 = _4229 <= 0.0;\n                bool _4238 = !_4237;\n                bool _4244;\n                if (_4238)\n                {\n                    _4244 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4244 = _4237;\n                }\n                float _4245;\n                if (_4244)\n                {\n                    _4245 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _4245 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _4229, 80.0));\n                }\n                bool _4272;\n                if (_4238)\n                {\n                    _4272 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4272 = _4237;\n                }\n                float _4273;\n                if (_4272)\n                {\n                    _4273 = fa_mesh_fs_params[8].y * _4229;\n                }\n                else\n                {\n                    _4273 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _4229, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _4298 = _4234 <= 0.0;\n                bool _4305;\n                if (!_4298)\n                {\n                    _4305 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4305 = _4298;\n                }\n                float _4306;\n                if (_4305)\n                {\n                    _4306 = fa_mesh_fs_params[8].y * _4234;\n                }\n                else\n                {\n                    _4306 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _4234, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _4333;\n                if (abs(_4224) < 0.001000000047497451305389404296875)\n                {\n                    _4333 = _4245;\n                }\n                else\n                {\n                    _4333 = (_4306 - _4273) / _4224;\n                }\n                tau += (_4174 * max(_4333, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[72].x > 0.0)\n    {\n        vec4 param = fa_mesh_fs_params[72];\n        vec4 param_1 = fa_mesh_fs_params[73];\n        vec2 param_2 = (gl_FragCoord.xy - fa_mesh_fs_params[74].xy) * fa_mesh_fs_params[74].zw;\n        float param_3 = length(world_pos - fa_mesh_fs_params[0].xyz);\n        vec4 _4397 = fa_fog_read(param, param_1, param_2, param_3);\n        result = (result * _4397.w) + _4397.xyz;\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    vec3 _4412 = normalize(v_normal);\n    vec3 lit = fa_mesh_fs_params[1].xyz * fa_material[0].xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        vec3 param_1 = v_pos;\n        vec3 param_2 = _4412;\n        vec4 param_3 = v_shadow;\n        LightSample _4444 = fa_light(param, param_1, param_2, param_3);\n        lit += ((fa_material[0].xyz * _4444.color) * max(dot(_4412, _4444.direction), 0.0));\n    }\n    vec3 param_4 = lit;\n    vec3 param_5 = v_pos;\n    vec3 _4467 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = vec4(_4467, 1.0);\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    fa_user_main();\n}\n\n",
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
            "inst_name": "_177",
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
            "inst_name": "_659",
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
            "inst_name": "_1771",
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
            "inst_name": "_4419",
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
              "slot": 1,
              "stage": "fragment",
              "name": "fa_full_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_full_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_full_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_full_screen_tex",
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
            "name": "fa_full_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_full_light_tex_fa_full_shadow_smp",
            "view_name": "fa_full_light_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_full_light_tex_fa_full_shadow_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_light_atlas_fa_env_smp",
            "view_name": "fa_full_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_full_light_atlas_fa_env_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_full_shadow_tex_fa_full_shadow_smp",
            "view_name": "fa_full_shadow_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_full_shadow_tex_fa_full_shadow_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_full_screen_tex_fa_full_shadow_smp",
            "view_name": "fa_full_screen_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_full_screen_tex_fa_full_shadow_smp"
          }
        ]
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 0) out vec3 v_pos;\nlayout(location = 1) out vec3 v_normal;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 2) out vec4 v_shadow;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nmat4 fa_model;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _70 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_70 >> 16) & 255), float((_70 >> 8) & 255), float(_70 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _120 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _120) & 65535u);\n    return float((weights[i >> 1] >> _120) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _171 = int(fa_skin[1].x);\n    if (_171 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _189 = uintBitsToFloat(weights[i]);\n            int _203 = base + ((int(joints[i]) + ((_189 < 0.0) ? 256 : 0)) * 3);\n            float _206 = abs(_189);\n            int param = _203;\n            r0 += (fa_pal_texel(param) * _206);\n            int param_1 = _203 + 1;\n            r1 += (fa_pal_texel(param_1) * _206);\n            int param_2 = _203 + 2;\n            r2 += (fa_pal_texel(param_2) * _206);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _171)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _258 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_258 == 0.0)\n            {\n                break;\n            }\n            int _269 = base + (param_6 * 3);\n            total += _258;\n            int param_7 = _269;\n            r0 += (fa_pal_texel(param_7) * _258);\n            int param_8 = _269 + 1;\n            r1 += (fa_pal_texel(param_8) * _258);\n            int param_9 = _269 + 2;\n            r2 += (fa_pal_texel(param_9) * _258);\n        }\n        if ((_171 < 8) && (total > 0.0))\n        {\n            vec4 _307 = vec4(total);\n            r0 /= _307;\n            r1 /= _307;\n            r2 /= _307;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_world_position(vec3 p)\n{\n    return (fa_model * vec4(p, 1.0)).xyz;\n}\n\nvec3 fa_world_direction(vec3 n)\n{\n    vec3 _407 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_407 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _407) < 0.0) ? (-1.0) : 1.0));\n}\n\nvec4 fa_shadow_coord(vec3 world)\n{\n    return vec4(world, 1.0);\n}\n\nvoid fa_user_main()\n{\n    vec3 param = fa_position;\n    vec3 _449 = fa_world_position(param);\n    v_pos = _449;\n    vec3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    vec3 param_2 = _449;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_449, 1.0);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _540 = fa_skin_matrix(param, param_1, param_2);\n    fa_model = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _540;\n    fa_user_main();\n}\n\n",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_155",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_469",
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
            "inst_name": "_659",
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
            "inst_name": "_1771",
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
            "inst_name": "_4419",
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
              "slot": 1,
              "stage": "fragment",
              "name": "fa_full_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_full_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_full_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_full_screen_tex",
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
            "name": "fa_full_shadow_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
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
            "name": "fa_full_light_tex_fa_full_shadow_smp",
            "view_name": "fa_full_light_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_full_light_tex_fa_full_shadow_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_full_light_atlas_fa_env_smp",
            "view_name": "fa_full_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_full_light_atlas_fa_env_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_full_shadow_tex_fa_full_shadow_smp",
            "view_name": "fa_full_shadow_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1,
            "glsl_name": "fa_full_shadow_tex_fa_full_shadow_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_full_screen_tex_fa_full_shadow_smp",
            "view_name": "fa_full_screen_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_full_screen_tex_fa_full_shadow_smp"
          }
        ]
      },
      "fsFrom": "mesh"
    }
  }
}
