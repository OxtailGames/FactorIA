{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "11208b474ae69b8c4e1cbcff25ea808b17f3903202d392d59cfcbb4f6365f6f9",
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
      "fs": "#version 430\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_full_light_tex_fa_full_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_full_light_atlas_fa_env_smp;\nlayout(binding = 2) uniform sampler2D fa_full_shadow_tex_fa_full_shadow_smp;\n\nlayout(location = 1) in vec3 v_normal;\nlayout(location = 0) in vec3 v_pos;\nlayout(location = 2) in vec4 v_shadow;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nvec3 fa_light_tint;\nbool fa_light_is_area;\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(fa_mesh_fs_params[10].x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_full_light_tex_fa_full_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_full_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_full_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _538 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _551 = (c - (ru * hx)) - p;\n        vec3 _557 = ru * (2.0 * hx);\n        float _563 = max(dot(_557, _557), 9.9999999392252902907785028219223e-09);\n        float _567 = dot(_551, _557);\n        float t = clamp((-_567) / _563, 0.0, 1.0);\n        if (_538)\n        {\n            float _582 = dot(r, _557);\n            float _588 = _563 - (_582 * _582);\n            if (abs(_588) > (9.9999997473787516355514526367188e-06 * _563))\n            {\n                t = clamp(((dot(r, _551) * _582) - _567) / _588, 0.0, 1.0);\n            }\n        }\n        return (p + _551) + (_557 * t);\n    }\n    vec3 q = p;\n    float _620 = dot(r, axis);\n    bool _628;\n    if (_538)\n    {\n        _628 = abs(_620) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _628 = _538;\n    }\n    if (_628)\n    {\n        float _638 = dot(c - p, axis) / _620;\n        if (_638 > 0.0)\n        {\n            q = p + (r * _638);\n        }\n    }\n    vec3 _651 = q - c;\n    vec2 xy = vec2(dot(_651, ru), dot(_651, uu));\n    if (shape > 0.5)\n    {\n        float _666 = length(xy);\n        if (_666 > hx)\n        {\n            xy *= (hx / _666);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _215 = abs(d);\n    float _219 = _215.x;\n    float _222 = _215.y;\n    bool _223 = _219 >= _222;\n    bool _232;\n    if (_223)\n    {\n        _232 = _219 >= _215.z;\n    }\n    else\n    {\n        _232 = _223;\n    }\n    int _233;\n    if (_232)\n    {\n        _233 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _248;\n        if (_222 >= _215.z)\n        {\n            _248 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _248 = (d.z > 0.0) ? 4 : 5;\n        }\n        _233 = _248;\n    }\n    return _233;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _457 = dot(d, right);\n    float _461 = dot(d, up);\n    float _472;\n    if (((_457 * _457) + (_461 * _461)) > 1.0000000133514319600180897396058e-10)\n    {\n        _472 = atan(_461, _457) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _472 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_472 - floor(_472)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _704 = fa_light_base(param);\n    bool _708 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _704;\n    vec4 _712 = fa_light_texel(param_1);\n    int param_2 = _704 + 1;\n    vec4 _717 = fa_light_texel(param_2);\n    float _720 = _717.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _732 = _708 && (_720 > 2.5);\n    fa_light_is_area = _732;\n    bool _734 = _720 < 0.5;\n    vec3 l;\n    if (_734)\n    {\n        l = normalize(_712.xyz);\n        if (_708)\n        {\n            int param_3 = _704 + 6;\n            vec4 _749 = fa_light_texel(param_3);\n            if (_749.z > 0.5)\n            {\n                int param_4 = _704 + 4;\n                vec4 _759 = fa_light_texel(param_4);\n                int param_5 = _704 + 5;\n                vec4 _764 = fa_light_texel(param_5);\n                vec2 param_6 = _749.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _759.xyz) * _759.w, (-dot(world_pos, _764.xyz)) * _764.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _794 = _712.xyz;\n        vec3 _796 = _794 - world_pos;\n        vec3 to_light = _796;\n        float _799 = length(_796);\n        float reach = _799;\n        bool front = true;\n        if (_732)\n        {\n            int param_8 = _704 + 7;\n            reach = max(_799 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _704 + 4;\n            vec4 _822 = fa_light_texel(param_9);\n            int param_10 = _704 + 5;\n            vec4 _827 = fa_light_texel(param_10);\n            int param_11 = _704 + 6;\n            vec4 _832 = fa_light_texel(param_11);\n            float _833 = _832.w;\n            int param_12 = _704 + 2;\n            vec3 _840 = normalize(fa_light_texel(param_12).xyz);\n            bool _842 = _833 > 1.5;\n            bool _850;\n            if (!_842)\n            {\n                _850 = dot(_840, to_light) < 0.0;\n            }\n            else\n            {\n                _850 = _842;\n            }\n            front = _850;\n            vec3 r = vec3(0.0);\n            vec3 _859 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _863 = dot(n, n) > 0.5;\n            bool _871;\n            if (_863)\n            {\n                _871 = dot(_859, _859) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _871 = _863;\n            }\n            if (_871)\n            {\n                r = reflect(-normalize(_859), normalize(n));\n            }\n            vec3 param_13 = _794;\n            vec3 param_14 = _840;\n            vec3 param_15 = _822.xyz;\n            vec3 param_16 = _827.xyz;\n            float param_17 = _822.w;\n            float param_18 = _827.w;\n            float param_19 = _833;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _907 = length(to_light);\n        dist = _907;\n        l = to_light / vec3(max(_907, 9.9999997473787516355514526367188e-05));\n        float _921 = reach / max(_712.w, 0.001000000047497451305389404296875);\n        float _927 = clamp(1.0 - (_921 * _921), 0.0, 1.0);\n        float _929;\n        if (front)\n        {\n            _929 = _927 * _927;\n        }\n        else\n        {\n            _929 = 0.0;\n        }\n        atten = _929;\n        bool _940 = _720 < 2.5;\n        if ((_720 > 1.5) && _940)\n        {\n            int param_22 = _704 + 2;\n            vec4 _948 = fa_light_texel(param_22);\n            float _958 = _948.w;\n            int param_23 = _704 + 3;\n            vec4 _963 = fa_light_texel(param_23);\n            float _964 = _963.x;\n            float cos_inner = _964;\n            if (_964 > 1.5)\n            {\n                cos_inner = mix(_958, 1.0, 0.25);\n            }\n            atten *= smoothstep(_958, cos_inner, dot(-l, normalize(_948.xyz)));\n        }\n        if (_708 && (_720 < 1.5))\n        {\n            int param_24 = _704 + 6;\n            vec4 _988 = fa_light_texel(param_24);\n            if (_988.z > 0.5)\n            {\n                vec3 _996 = -to_light;\n                int param_25 = _704 + 4;\n                int param_26 = _704 + 5;\n                vec3 _1010 = fa_light_texel(param_25).xyz;\n                vec3 _1014 = fa_light_texel(param_26).xyz;\n                vec3 _1023 = vec3(dot(_996, _1010), dot(_996, _1014), dot(_996, cross(_1010, _1014)));\n                vec3 param_27 = _1023;\n                int _1027 = fa_cube_face(param_27);\n                int param_28 = _1027;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1054 = vec2(dot(_1023, cross(param_29, param_30)), dot(_1023, param_30)) / vec2(max(dot(_1023, param_29), 9.9999997473787516355514526367188e-05));\n                int _1058 = _1027 / 3;\n                vec2 param_31 = _988.xy + (vec2(float(_1027 - (_1058 * 3)), float(_1058)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1054.x), 0.5 - (0.5 * _1054.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _704 + 7;\n            vec4 _1088 = fa_light_texel(param_33);\n            if (_1088.z > 0.5)\n            {\n                int param_34 = _704 + 2;\n                int param_35 = _704 + 4;\n                int param_36 = _704 + 5;\n                vec2 param_37 = _1088.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_708 && _940)\n            {\n                int param_42 = _704 + 6;\n                vec4 _1135 = fa_light_texel(param_42);\n                int param_43 = _704 + 7;\n                vec4 _1140 = fa_light_texel(param_43);\n                bool _1143 = _1135.z > 0.5;\n                bool _1150;\n                if (!_1143)\n                {\n                    _1150 = _1140.z > 0.5;\n                }\n                else\n                {\n                    _1150 = _1143;\n                }\n                if (_1150)\n                {\n                    int param_44 = _704 + 2;\n                    vec4 _1157 = fa_light_texel(param_44);\n                    vec3 _1161 = normalize(_1157.xyz);\n                    int param_45 = _704 + 4;\n                    vec4 _1166 = fa_light_texel(param_45);\n                    int param_46 = _704 + 5;\n                    vec4 _1171 = fa_light_texel(param_46);\n                    if (_1143)\n                    {\n                        vec3 _1179 = -to_light;\n                        float _1186 = _1157.w;\n                        float _1202 = 0.5 / max(dot(_1179, _1161) * (sqrt(max(1.0 - (_1186 * _1186), 0.0)) / max(_1186, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1135.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1179, _1166.xyz) * _1202), 0.5 - (dot(_1179, _1171.xyz) * _1202));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1140.z > 0.5)\n                    {\n                        vec2 param_49 = _1140.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1161;\n                        vec3 param_52 = _1166.xyz;\n                        vec3 param_53 = _1171.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _4020 = _717.xyz * atten;\n    if (_708)\n    {\n        _4020 *= fa_light_tint;\n    }\n    int _1271;\n    if (_734)\n    {\n        _1271 = 0;\n    }\n    else\n    {\n        _1271 = ((_720 > 1.5) && (_720 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _4020, atten, 1.0, dist, _1271);\n}\n\nbool fa_light_reaches(int li)\n{\n    if (fa_mesh_fs_params[53].y < 0.5)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) != 0;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1337;\n    if (i == 0)\n    {\n        _1337 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _1355;\n        if (i == 1)\n        {\n            _1355 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _1363;\n            if (i == 2)\n            {\n                _1363 = fa_shadows[24].z;\n            }\n            else\n            {\n                _1363 = fa_shadows[24].w;\n            }\n            _1355 = _1363;\n        }\n        _1337 = _1355;\n    }\n    return _1337;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _1810 = fa_vsm_texel(param);\n    int _1813 = entry & 3;\n    float _1816;\n    if (_1813 == 0)\n    {\n        _1816 = _1810.x;\n    }\n    else\n    {\n        float _1824;\n        if (_1813 == 1)\n        {\n            _1824 = _1810.y;\n        }\n        else\n        {\n            float _1832;\n            if (_1813 == 2)\n            {\n                _1832 = _1810.z;\n            }\n            else\n            {\n                _1832 = _1810.w;\n            }\n            _1824 = _1832;\n        }\n        _1816 = _1824;\n    }\n    return _1816;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _1859 = 0.125 * exp2(float(level));\n    float _1865 = exp2(float(got - level));\n    float _1888 = _1859 * _1865;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_1859)) + vec2(0.5))) / vec2(_1865)) * _1888), _1888, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _1907 = 0.125 * exp2(float(level));\n    vec2 _1916 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_1907));\n    float _1918 = _1916.x;\n    bool _1919 = _1918 < 0.0;\n    bool _1926;\n    if (!_1919)\n    {\n        _1926 = _1916.y < 0.0;\n    }\n    else\n    {\n        _1926 = _1919;\n    }\n    bool _1933;\n    if (!_1926)\n    {\n        _1933 = _1918 >= 64.0;\n    }\n    else\n    {\n        _1933 = _1926;\n    }\n    bool _1940;\n    if (!_1933)\n    {\n        _1940 = _1916.y >= 64.0;\n    }\n    else\n    {\n        _1940 = _1933;\n    }\n    if (_1940)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _1957 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_1916)) & ivec2(63);\n    int param = level;\n    int param_1 = (_1957.y * 64) + _1957.x;\n    float _1969 = fa_vsm_entry(param, param_1);\n    if (_1969 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _1983 = (int(_1969 + 0.5) >> 14) & 15;\n    if (_1983 != level)\n    {\n        int param_2 = level;\n        int param_3 = _1983;\n        vec2 param_4 = _1916;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _1969);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_1916 * _1907), _1907, _1969);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _2020 = int(found.w + 0.5);\n    int _2028 = (_2020 & 16383) - 1;\n    int _2034 = int(fa_shadows[44].w + 0.5);\n    float _2038 = found.z * 0.0078125;\n    float _2043;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2043 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2043 = found.z * 0.01171875;\n    }\n    float _2056 = _2043 * b.z;\n    int _2082 = _2028 / _2034;\n    vec2 _2093 = vec2(float(_2028 - (_2082 * _2034)), float(_2082)) * 136.0;\n    uv = ((_2093 + vec2(4.0)) + clamp((((a.xy + (a.zw * _2056)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_2093 + vec2(0.5)) / fa_shadows[46].xy, (_2093 + vec2(135.5)) / fa_shadows[46].xy);\n    float _2127 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _2132;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2132 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2132 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _2056)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_2132 * (1.0 + (0.5 * b.w))) / _2127), _2038, _2127, ((_2038 * min(b.w, 3.0)) * 0.5) / _2127);\n    fa_vsm_fresh = float(_2020 >> 18);\n    return (_2020 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _1656 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _1661 = clamp(dot(n, l), 0.0, 1.0);\n    float _1667 = sqrt(1.0 - (_1661 * _1661));\n    float _1675 = min(_1667 / max(_1661, 0.20000000298023223876953125), 4.0);\n    float _1680;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _1680 = fa_shadows[26].y;\n    }\n    else\n    {\n        _1680 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _1705 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_1680 * _1667)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _1705.xy;\n    z = vec4(0.0);\n    float _1714 = _1705.x;\n    bool _1717 = _1714 < rect.x;\n    bool _1726;\n    if (!_1717)\n    {\n        _1726 = _1714 > rect.z;\n    }\n    else\n    {\n        _1726 = _1717;\n    }\n    bool _1735;\n    if (!_1726)\n    {\n        _1735 = _1705.y < rect.y;\n    }\n    else\n    {\n        _1735 = _1726;\n    }\n    bool _1744;\n    if (!_1735)\n    {\n        _1744 = _1705.y > rect.w;\n    }\n    else\n    {\n        _1744 = _1735;\n    }\n    bool _1751;\n    if (!_1744)\n    {\n        _1751 = _1705.z > 1.0;\n    }\n    else\n    {\n        _1751 = _1744;\n    }\n    if (_1751)\n    {\n        return false;\n    }\n    float _1760;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _1760 = fa_shadows[26].x;\n    }\n    else\n    {\n        _1760 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_1705.z - ((_1760 * (1.0 + (0.5 * _1675))) / _1656), fa_shadows[ci * 1 + 20].x, _1656, ((fa_shadows[ci * 1 + 20].x * min(_1675, 3.0)) * 0.5) / _1656);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_full_shadow_tex_fa_full_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _1396 = fa_shadow_depth(param, param_1);\n    float _1400;\n    if (conv.x < 0.5)\n    {\n        _1400 = _1396;\n    }\n    else\n    {\n        _1400 = (conv.y * conv.z) / (conv.z - (_1396 * (conv.z - conv.y)));\n    }\n    return _1400;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1298;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _1298 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1298 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_1298, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1446 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _1452 = vec2(cos(_1446), sin(_1446));\n    vec2 dir = _1452;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1461;\n        if (k < 0.0)\n        {\n            _1461 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1461 = k;\n        }\n        float _1485 = clamp((_1461 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1504 = sqrt((float(i) + 0.5) * 0.0625) * _1485;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _1504));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _1518 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1518 < (zr - (_1504 * plane)))\n            {\n                sum += _1518;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1546 = sum / cnt;\n        float _1556;\n        if (k < 0.0)\n        {\n            _1556 = (-k) / max(_1546, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1556 = k;\n        }\n        fa_shadow_want = ((max(zr - _1546, 0.0) * unit) * _1556) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _1452;\n    }\n    float lit = 0.0;\n    int _1591 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1591; i_1++)\n    {\n        float _1610 = sqrt((float(i_1) + 0.5) / float(_1591)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _1610));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_1610 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1591);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3118 = int(fa_shadows[25].x + 0.5);\n    if (_3118 < 1)\n    {\n        return 1.0;\n    }\n    bool _3127 = fa_shadows[29].y > 0.5;\n    float _3137 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _3140;\n    if (_3127)\n    {\n        _3140 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _3118 - 1;\n        _3140 = fa_shadow_split_at(param);\n    }\n    if (_3137 > _3140)\n    {\n        return 1.0;\n    }\n    int _3162 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3127)\n    {\n        int _3179 = int(fa_shadows[45].w + 0.5);\n        float _3194 = log2(max(((fa_shadows[45].x * _3137) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _3199 = clamp(int(floor(_3194)), 0, _3179);\n        own = _3199;\n        if (((fa_shadows[25].y > 0.0) && (_3194 > 0.0)) && (_3199 < _3179))\n        {\n            t = clamp((fract(_3194) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _3224 = (_3162 == 2) && (own < _3179);\n        wide = _3224;\n        int _3226;\n        if (_3224)\n        {\n            _3226 = min((own + 2), _3179);\n        }\n        else\n        {\n            _3226 = own;\n        }\n        m = _3226;\n        end = _3179 + 1;\n        tries = _3179 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3242 = _3118 > 1;\n        bool _3249;\n        if (_3242)\n        {\n            _3249 = _3137 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3249 = _3242;\n        }\n        if (_3249)\n        {\n            m = 1;\n        }\n        bool _3253 = _3118 > 2;\n        bool _3260;\n        if (_3253)\n        {\n            _3260 = _3137 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3260 = _3253;\n        }\n        if (_3260)\n        {\n            m = 2;\n        }\n        bool _3264 = _3118 > 3;\n        bool _3271;\n        if (_3264)\n        {\n            _3271 = _3137 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3271 = _3264;\n        }\n        if (_3271)\n        {\n            m = 3;\n        }\n        int _3275 = min(_3118, 4);\n        end = _3275;\n        tries = _3275;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_3127)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _3311 = clamp(dot(n, l), 0.0, 1.0);\n        float _3317 = sqrt(1.0 - (_3311 * _3311));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _3317, min(_3317 / max(_3311, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _3410;\n    int _3481;\n    float _3509;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_3127)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _3364 = fa_vsm_page_at(param_1, param_2);\n            float _3366 = _3364.w;\n            bool _3367 = _3366 >= 0.0;\n            has = _3367;\n            none = (_3366 > (-1.5)) && (!_3367);\n            if (_3367)\n            {\n                vec4 param_3 = _3364;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _3387 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3387;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _3403 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3403;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _3410 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _3410 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _3162;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _3410;\n            float _3452 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _3452;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _3481 = end;\n            }\n            else\n            {\n                _3481 = m + 1;\n            }\n            m = _3481;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3127)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _3509 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _3509 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _3528 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _3509, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_3137 - (fa_shadow_split_at(param_29) - _3528)) / _3528, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3127)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3127)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _3577 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_3137 - (fa_shadows[24].x - _3577)) / _3577, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _3598;\n        if ((found + 1) < _3118)\n        {\n            _3598 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3598 = 1.0;\n        }\n        s = mix(s, _3598, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(vec4 coord, vec3 n, vec3 l)\n{\n    vec3 param = coord.xyz / vec3(coord.w);\n    vec3 param_1 = n;\n    vec3 param_2 = l;\n    float _3626 = fa_shadow_sun(param, param_1, param_2);\n    return _3626;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _2192 = int(face.y + 0.5);\n    int _2203 = 32 >> _2192;\n    int _2206 = 32 >> ((want < _2192) ? _2192 : want);\n    int n = _2206;\n    vec2 _2218 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _2230 = ivec2(clamp(floor(_2218 * float(_2206)), vec2(0.0), vec2(float(_2206 - 1))));\n    ivec2 page = _2230;\n    int _2248 = (((((_2203 * _2203) - (_2206 * _2206)) * 4) / 3) + (_2230.y * _2206)) + _2230.x;\n    int param = int(face.x + 0.5) + (_2248 >> 2);\n    vec4 _2258 = fa_light_texel(param);\n    int _2261 = _2248 & 3;\n    float _2265;\n    if (_2261 == 0)\n    {\n        _2265 = _2258.x;\n    }\n    else\n    {\n        float _2273;\n        if (_2261 == 1)\n        {\n            _2273 = _2258.y;\n        }\n        else\n        {\n            float _2281;\n            if (_2261 == 2)\n            {\n                _2281 = _2258.z;\n            }\n            else\n            {\n                _2281 = _2258.w;\n            }\n            _2273 = _2281;\n        }\n        _2265 = _2273;\n    }\n    if (_2265 < 0.5)\n    {\n        return -1;\n    }\n    int _2300 = int(_2265 + 0.5);\n    int _2304 = (_2300 >> 14) & 15;\n    int _2306 = 32 >> _2304;\n    n = _2306;\n    float _2309 = float(_2306);\n    page = ivec2(clamp(floor(_2218 * _2309), vec2(0.0), vec2(float(_2306 - 1))));\n    int _2321 = (_2300 & 16383) - 1;\n    int _2326 = int(fa_shadows[44].w + 0.5);\n    float _2337 = ((2.0 * face.z) * q.z) / (_2309 * 128.0);\n    float _2342;\n    if (biases.y > 0.0)\n    {\n        _2342 = biases.y;\n    }\n    else\n    {\n        _2342 = 1.5 * _2337;\n    }\n    vec3 _2356 = q + (dq * _2342);\n    float _2364 = _2356.z;\n    int _2384 = _2321 / _2326;\n    vec2 _2394 = vec2(float(_2321 - (_2384 * _2326)), float(_2384)) * 136.0;\n    uv = ((_2394 + vec2(4.0)) + clamp(((((_2356.xy / vec2((2.0 * face.z) * max(_2364, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_2394 + vec2(0.5)) / fa_shadows[46].xy, (_2394 + vec2(135.5)) / fa_shadows[46].xy);\n    float _2424;\n    if (biases.x > 0.0)\n    {\n        _2424 = biases.x;\n    }\n    else\n    {\n        _2424 = 1.5 * _2337;\n    }\n    z = vec4(_2364 - (_2424 * (1.0 + (0.5 * biases.z))), _2337, (_2337 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_2300 >> 18);\n    return _2304;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2458 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2465;\n    if (!_2458)\n    {\n        _2465 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2465 = _2458;\n    }\n    if (_2465)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2478 = fa_light_texel(param);\n    float _2479 = _2478.x;\n    if (_2479 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2488 = int(_2479 + 0.5);\n    int param_1 = _2488;\n    vec4 _2492 = fa_light_texel(param_1);\n    int param_2 = _2488 + 1;\n    vec4 _2497 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2500 = _2492.y;\n    if (_2500 > 0.0)\n    {\n        float _2517 = 1.0 - smoothstep(0.75 * _2500, _2500, length(world - fa_shadows[27].xyz));\n        fade = _2517;\n        if (_2517 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _2525 = _2492.x;\n    bool _2526 = _2525 > 2.5;\n    int face = 0;\n    bool _2530 = _2525 > 3.5;\n    bool _2542;\n    if (!_2530)\n    {\n        bool _2535 = !_2526;\n        bool _2541;\n        if (_2535)\n        {\n            _2541 = _2525 > 1.5;\n        }\n        else\n        {\n            _2541 = _2535;\n        }\n        _2542 = _2541;\n    }\n    else\n    {\n        _2542 = _2530;\n    }\n    if (_2542)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2556 = clamp(dot(n, l), 0.0, 1.0);\n    float _2562 = sqrt(1.0 - (_2556 * _2556));\n    int _2567 = int(_2492.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2526)\n    {\n        int param_4 = _2488 + 2;\n        vec4 _2586 = fa_light_texel(param_4);\n        int param_5 = (_2488 + 3) + face;\n        vec4 _2593 = fa_light_texel(param_5);\n        if (_2593.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _2604 = world - lpos;\n        vec3 axis;\n        if (_2530)\n        {\n            int param_6 = face;\n            vec3 param_7 = _2604;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2562;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2488 + 4;\n            vec3 _2634 = fa_light_texel(param_12).xyz;\n            int param_13 = _2488 + 5;\n            vec3 _2640 = fa_light_texel(param_13).xyz;\n            int param_14 = _2488 + 6;\n            vec3 _2646 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_2604, _2634), dot(_2604, _2640), dot(_2604, _2646));\n            vec3 _2666 = vec3(dot(n, _2634), dot(n, _2640), dot(n, _2646));\n            axis = _2666;\n            dq = _2666 * _2562;\n        }\n        planes = _2586.xy;\n        bool _2676 = q.z < _2586.x;\n        bool _2685;\n        if (!_2676)\n        {\n            _2685 = q.z > planes.y;\n        }\n        else\n        {\n            _2685 = _2676;\n        }\n        bool _2698;\n        if (!_2685)\n        {\n            _2698 = abs(q.x) > (_2586.w * q.z);\n        }\n        else\n        {\n            _2698 = _2685;\n        }\n        bool _2711;\n        if (!_2698)\n        {\n            _2711 = abs(q.y) > (_2586.w * q.z);\n        }\n        else\n        {\n            _2711 = _2698;\n        }\n        if (_2711)\n        {\n            return 1.0;\n        }\n        float _2718 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_2497.xy, min(sqrt(1.0 - (_2718 * _2718)) / max(abs(dot(n, _2604)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_2593.xy, _2586.w, 0.0);\n        int _2792 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_2586.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _2497.z)), int(_2593.z + 0.5), 5);\n        own = _2792;\n        bool _2797 = (_2567 == 2) && (_2792 < 5);\n        wide = _2797;\n        tries = _2797 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _2806 = (_2488 + 2) + (face * 6);\n        int param_15 = _2806;\n        int param_16 = _2806 + 1;\n        int param_17 = _2806 + 3;\n        vec4 _2820 = fa_light_texel(param_17);\n        int param_18 = _2806 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _2806 + 5;\n        vec4 _2829 = fa_light_texel(param_19);\n        float _2841 = _2829.x * max(dot(_2820, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _2858 = clamp(dot(n, _2820.xyz), -1.0, 1.0);\n        float _2877 = min(sqrt(1.0 - (_2858 * _2858)) / max(abs(dot(n, world - lpos)) / max(dot(_2820, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _2880 = _2497.y;\n        float _2882;\n        if (_2880 > 0.0)\n        {\n            _2882 = _2880;\n        }\n        else\n        {\n            _2882 = 1.5 * _2841;\n        }\n        vec4 _2902 = vec4(world + (n * (_2882 * _2562)), 1.0);\n        float _2906 = dot(_2820, _2902);\n        if (_2906 < _2829.y)\n        {\n            return 1.0;\n        }\n        vec2 _2923 = vec2(dot(fa_light_texel(param_15), _2902), dot(fa_light_texel(param_16), _2902)) / vec2(_2906);\n        uv = _2923;\n        bool _2928 = _2923.x < rect.x;\n        bool _2937;\n        if (!_2928)\n        {\n            _2937 = uv.x > rect.z;\n        }\n        else\n        {\n            _2937 = _2928;\n        }\n        bool _2946;\n        if (!_2937)\n        {\n            _2946 = uv.y < rect.y;\n        }\n        else\n        {\n            _2946 = _2937;\n        }\n        bool _2955;\n        if (!_2946)\n        {\n            _2955 = uv.y > rect.w;\n        }\n        else\n        {\n            _2955 = _2946;\n        }\n        if (_2955)\n        {\n            return 1.0;\n        }\n        float _2961 = _2497.x;\n        float _2963;\n        if (_2961 > 0.0)\n        {\n            _2963 = _2961;\n        }\n        else\n        {\n            _2963 = 1.5 * _2841;\n        }\n        z = vec4(_2906 - (_2963 * (1.0 + (0.5 * _2877))), _2841, (_2841 * min(_2877, 3.0)) * 0.5, 0.0);\n        planes = _2829.yz;\n    }\n    float s = -1.0;\n    int _3003;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _3035;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2526)\n        {\n            if (wide)\n            {\n                _3003 = min((own + 2), 5);\n            }\n            else\n            {\n                _3003 = own;\n            }\n            int param_20 = _3003;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _3024 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3024;\n            if (_3024 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3035 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _3035 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _2567;\n        float param_37 = _2492.w;\n        float param_38 = _3035;\n        float _3078 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_3078 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _3078;\n        if (_2526)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _3098;\n    if (s < 0.0)\n    {\n        _3098 = 1.0;\n    }\n    else\n    {\n        _3098 = mix(1.0, s, fade);\n    }\n    return _3098;\n}\n\nLightSample fa_light(int li, vec3 world_pos, vec3 gn, vec4 coord)\n{\n    int param = li;\n    vec3 param_1 = world_pos;\n    vec3 param_2 = gn;\n    LightSample _3642 = fa_light_sample_n(param, param_1, param_2);\n    vec3 _4033 = _3642.color;\n    float _4034 = _3642.attenuation;\n    float _4035 = _3642.shadow;\n    int param_3 = li;\n    if (!fa_light_reaches(param_3))\n    {\n        _4033 = vec3(0.0);\n        _4034 = 0.0;\n        return LightSample(_3642.direction, vec3(0.0), 0.0, _4035, _3642._distance, _3642.type);\n    }\n    if ((_3642.type == 0) && (li == 0))\n    {\n        vec4 param_4 = coord;\n        vec3 param_5 = gn;\n        vec3 param_6 = _3642.direction;\n        float _3668 = fa_shadow(param_4, param_5, param_6);\n        _4035 = _3668;\n        _4033 *= _3668;\n    }\n    else\n    {\n        bool _3679 = _3642.type != 0;\n        bool _3685;\n        if (_3679)\n        {\n            _3685 = _4034 > 0.0;\n        }\n        else\n        {\n            _3685 = _3679;\n        }\n        if (_3685)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _3642.direction;\n            float _3704 = fa_shadow_local(param_9, param_10, param_11, param_12, param_13);\n            _4035 = _3704;\n            _4033 *= _3704;\n        }\n    }\n    return LightSample(_3642.direction, _4033, _4034, _4035, _3642._distance, _3642.type);\n}\n\nvec3 fa_apply_fog(inout vec3 result, vec3 world_pos)\n{\n    bool _3717 = fa_mesh_fs_params[7].w > 0.0;\n    bool _3724;\n    if (!_3717)\n    {\n        _3724 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _3724 = _3717;\n    }\n    if (_3724)\n    {\n        vec3 _3732 = world_pos - fa_mesh_fs_params[0].xyz;\n        float _3738 = dot(_3732, fa_mesh_fs_params[9].xyz);\n        bool _3742 = fa_mesh_fs_params[9].w > 0.5;\n        float _3743;\n        if (_3742)\n        {\n            _3743 = _3738;\n        }\n        else\n        {\n            _3743 = length(_3732);\n        }\n        float _3755 = _3743 - fa_mesh_fs_params[8].x;\n        if (_3755 > 0.0)\n        {\n            float _3764 = fa_mesh_fs_params[7].w * _3755;\n            float tau = _3764 * _3764;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _3780;\n                if (_3742)\n                {\n                    _3780 = world_pos.y - (fa_mesh_fs_params[9].y * _3738);\n                }\n                else\n                {\n                    _3780 = fa_mesh_fs_params[0].y;\n                }\n                float _3801 = mix(_3780, world_pos.y, clamp(fa_mesh_fs_params[8].x / _3743, 0.0, 1.0));\n                float _3805 = world_pos.y - _3801;\n                float _3810 = _3801 - fa_mesh_fs_params[8].z;\n                float _3815 = world_pos.y - fa_mesh_fs_params[8].z;\n                bool _3818 = _3810 <= 0.0;\n                bool _3819 = !_3818;\n                bool _3825;\n                if (_3819)\n                {\n                    _3825 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3825 = _3818;\n                }\n                float _3826;\n                if (_3825)\n                {\n                    _3826 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _3826 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _3810, 80.0));\n                }\n                bool _3853;\n                if (_3819)\n                {\n                    _3853 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3853 = _3818;\n                }\n                float _3854;\n                if (_3853)\n                {\n                    _3854 = fa_mesh_fs_params[8].y * _3810;\n                }\n                else\n                {\n                    _3854 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _3810, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _3879 = _3815 <= 0.0;\n                bool _3886;\n                if (!_3879)\n                {\n                    _3886 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3886 = _3879;\n                }\n                float _3887;\n                if (_3886)\n                {\n                    _3887 = fa_mesh_fs_params[8].y * _3815;\n                }\n                else\n                {\n                    _3887 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _3815, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _3914;\n                if (abs(_3805) < 0.001000000047497451305389404296875)\n                {\n                    _3914 = _3826;\n                }\n                else\n                {\n                    _3914 = (_3887 - _3854) / _3805;\n                }\n                tau += (_3755 * max(_3914, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    vec3 _3952 = normalize(v_normal);\n    vec3 lit = fa_mesh_fs_params[1].xyz * fa_material[0].xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        vec3 param_1 = v_pos;\n        vec3 param_2 = _3952;\n        vec4 param_3 = v_shadow;\n        LightSample _3984 = fa_light(param, param_1, param_2, param_3);\n        lit += ((fa_material[0].xyz * _3984.color) * max(dot(_3952, _3984.direction), 0.0));\n    }\n    vec3 param_4 = lit;\n    vec3 param_5 = v_pos;\n    vec3 _4007 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = vec4(_4007, 1.0);\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    fa_user_main();\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_350",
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
            "inst_name": "_1349",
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
            "inst_name": "_3959",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_350",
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
            "inst_name": "_1349",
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
            "inst_name": "_3959",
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
          }
        ]
      },
      "fsFrom": "mesh"
    }
  }
}
