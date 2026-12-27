{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7409a7a44a19444c72eae37b014840233d29666d160a955fd5eefc798b7eb99b",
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
      "fs": "#version 430\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_full_light_tex_fa_full_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_full_light_atlas_fa_env_smp;\nlayout(binding = 2) uniform sampler2D fa_full_shadow_tex_fa_full_shadow_smp;\n\nlayout(location = 1) in vec3 v_normal;\nlayout(location = 0) in vec3 v_pos;\nlayout(location = 2) in vec4 v_shadow;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nvec3 fa_light_tint;\nbool fa_light_is_area;\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(fa_mesh_fs_params[10].x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_full_light_tex_fa_full_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_full_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_full_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _505 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _518 = (c - (ru * hx)) - p;\n        vec3 _524 = ru * (2.0 * hx);\n        float _530 = max(dot(_524, _524), 9.9999999392252902907785028219223e-09);\n        float _534 = dot(_518, _524);\n        float t = clamp((-_534) / _530, 0.0, 1.0);\n        if (_505)\n        {\n            float _549 = dot(r, _524);\n            float _555 = _530 - (_549 * _549);\n            if (abs(_555) > (9.9999997473787516355514526367188e-06 * _530))\n            {\n                t = clamp(((dot(r, _518) * _549) - _534) / _555, 0.0, 1.0);\n            }\n        }\n        return (p + _518) + (_524 * t);\n    }\n    vec3 q = p;\n    float _587 = dot(r, axis);\n    bool _595;\n    if (_505)\n    {\n        _595 = abs(_587) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _595 = _505;\n    }\n    if (_595)\n    {\n        float _605 = dot(c - p, axis) / _587;\n        if (_605 > 0.0)\n        {\n            q = p + (r * _605);\n        }\n    }\n    vec3 _618 = q - c;\n    vec2 xy = vec2(dot(_618, ru), dot(_618, uu));\n    if (shape > 0.5)\n    {\n        float _633 = length(xy);\n        if (_633 > hx)\n        {\n            xy *= (hx / _633);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _210 = abs(d);\n    float _214 = _210.x;\n    float _217 = _210.y;\n    bool _218 = _214 >= _217;\n    bool _227;\n    if (_218)\n    {\n        _227 = _214 >= _210.z;\n    }\n    else\n    {\n        _227 = _218;\n    }\n    int _228;\n    if (_227)\n    {\n        _228 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _243;\n        if (_217 >= _210.z)\n        {\n            _243 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _243 = (d.z > 0.0) ? 4 : 5;\n        }\n        _228 = _243;\n    }\n    return _228;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _423 = dot(d, right);\n    float _427 = dot(d, up);\n    float _438;\n    if (((_423 * _423) + (_427 * _427)) > 1.0000000133514319600180897396058e-10)\n    {\n        _438 = atan(_427, _423) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _438 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_438 - floor(_438)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _671 = fa_light_base(param);\n    bool _675 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _671;\n    vec4 _679 = fa_light_texel(param_1);\n    int param_2 = _671 + 1;\n    vec4 _684 = fa_light_texel(param_2);\n    float _687 = _684.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _699 = _675 && (_687 > 2.5);\n    fa_light_is_area = _699;\n    bool _701 = _687 < 0.5;\n    vec3 l;\n    if (_701)\n    {\n        l = normalize(_679.xyz);\n        if (_675)\n        {\n            int param_3 = _671 + 6;\n            vec4 _716 = fa_light_texel(param_3);\n            if (_716.z > 0.5)\n            {\n                int param_4 = _671 + 4;\n                vec4 _726 = fa_light_texel(param_4);\n                int param_5 = _671 + 5;\n                vec4 _731 = fa_light_texel(param_5);\n                vec2 param_6 = _716.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _726.xyz) * _726.w, (-dot(world_pos, _731.xyz)) * _731.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _761 = _679.xyz;\n        vec3 _763 = _761 - world_pos;\n        vec3 to_light = _763;\n        float _766 = length(_763);\n        float reach = _766;\n        bool front = true;\n        if (_699)\n        {\n            int param_8 = _671 + 7;\n            reach = max(_766 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _671 + 4;\n            vec4 _790 = fa_light_texel(param_9);\n            int param_10 = _671 + 5;\n            vec4 _795 = fa_light_texel(param_10);\n            int param_11 = _671 + 6;\n            vec4 _800 = fa_light_texel(param_11);\n            float _801 = _800.w;\n            int param_12 = _671 + 2;\n            vec3 _808 = normalize(fa_light_texel(param_12).xyz);\n            bool _810 = _801 > 1.5;\n            bool _818;\n            if (!_810)\n            {\n                _818 = dot(_808, to_light) < 0.0;\n            }\n            else\n            {\n                _818 = _810;\n            }\n            front = _818;\n            vec3 r = vec3(0.0);\n            vec3 _827 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _831 = dot(n, n) > 0.5;\n            bool _839;\n            if (_831)\n            {\n                _839 = dot(_827, _827) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _839 = _831;\n            }\n            if (_839)\n            {\n                r = reflect(-normalize(_827), normalize(n));\n            }\n            vec3 param_13 = _761;\n            vec3 param_14 = _808;\n            vec3 param_15 = _790.xyz;\n            vec3 param_16 = _795.xyz;\n            float param_17 = _790.w;\n            float param_18 = _795.w;\n            float param_19 = _801;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _875 = length(to_light);\n        dist = _875;\n        l = to_light / vec3(max(_875, 9.9999997473787516355514526367188e-05));\n        float _889 = reach / max(_679.w, 0.001000000047497451305389404296875);\n        float _895 = clamp(1.0 - (_889 * _889), 0.0, 1.0);\n        float _897;\n        if (front)\n        {\n            _897 = _895 * _895;\n        }\n        else\n        {\n            _897 = 0.0;\n        }\n        atten = _897;\n        bool _908 = _687 < 2.5;\n        if ((_687 > 1.5) && _908)\n        {\n            int param_22 = _671 + 2;\n            vec4 _916 = fa_light_texel(param_22);\n            float _926 = _916.w;\n            int param_23 = _671 + 3;\n            vec4 _931 = fa_light_texel(param_23);\n            float _932 = _931.x;\n            float cos_inner = _932;\n            if (_932 > 1.5)\n            {\n                cos_inner = mix(_926, 1.0, 0.25);\n            }\n            atten *= smoothstep(_926, cos_inner, dot(-l, normalize(_916.xyz)));\n        }\n        if (_675 && (_687 < 1.5))\n        {\n            int param_24 = _671 + 6;\n            vec4 _956 = fa_light_texel(param_24);\n            if (_956.z > 0.5)\n            {\n                vec3 _964 = -to_light;\n                int param_25 = _671 + 4;\n                int param_26 = _671 + 5;\n                vec3 _978 = fa_light_texel(param_25).xyz;\n                vec3 _982 = fa_light_texel(param_26).xyz;\n                vec3 _991 = vec3(dot(_964, _978), dot(_964, _982), dot(_964, cross(_978, _982)));\n                vec3 param_27 = _991;\n                int _995 = fa_cube_face(param_27);\n                int param_28 = _995;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1022 = vec2(dot(_991, cross(param_29, param_30)), dot(_991, param_30)) / vec2(max(dot(_991, param_29), 9.9999997473787516355514526367188e-05));\n                int _1026 = _995 / 3;\n                vec2 param_31 = _956.xy + (vec2(float(_995 - (_1026 * 3)), float(_1026)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1022.x), 0.5 - (0.5 * _1022.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _671 + 7;\n            vec4 _1056 = fa_light_texel(param_33);\n            if (_1056.z > 0.5)\n            {\n                int param_34 = _671 + 2;\n                int param_35 = _671 + 4;\n                int param_36 = _671 + 5;\n                vec2 param_37 = _1056.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_675 && _908)\n            {\n                int param_42 = _671 + 6;\n                vec4 _1103 = fa_light_texel(param_42);\n                int param_43 = _671 + 7;\n                vec4 _1108 = fa_light_texel(param_43);\n                bool _1111 = _1103.z > 0.5;\n                bool _1118;\n                if (!_1111)\n                {\n                    _1118 = _1108.z > 0.5;\n                }\n                else\n                {\n                    _1118 = _1111;\n                }\n                if (_1118)\n                {\n                    int param_44 = _671 + 2;\n                    vec4 _1125 = fa_light_texel(param_44);\n                    vec3 _1129 = normalize(_1125.xyz);\n                    int param_45 = _671 + 4;\n                    vec4 _1134 = fa_light_texel(param_45);\n                    int param_46 = _671 + 5;\n                    vec4 _1139 = fa_light_texel(param_46);\n                    if (_1111)\n                    {\n                        vec3 _1147 = -to_light;\n                        float _1154 = _1125.w;\n                        float _1170 = 0.5 / max(dot(_1147, _1129) * (sqrt(max(1.0 - (_1154 * _1154), 0.0)) / max(_1154, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1103.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1147, _1134.xyz) * _1170), 0.5 - (dot(_1147, _1139.xyz) * _1170));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1108.z > 0.5)\n                    {\n                        vec2 param_49 = _1108.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1129;\n                        vec3 param_52 = _1134.xyz;\n                        vec3 param_53 = _1139.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _3966 = _684.xyz * atten;\n    if (_675)\n    {\n        _3966 *= fa_light_tint;\n    }\n    int _1239;\n    if (_701)\n    {\n        _1239 = 0;\n    }\n    else\n    {\n        _1239 = ((_687 > 1.5) && (_687 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _3966, atten, 1.0, dist, _1239);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1305;\n    if (i == 0)\n    {\n        _1305 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _1323;\n        if (i == 1)\n        {\n            _1323 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _1331;\n            if (i == 2)\n            {\n                _1331 = fa_shadows[24].z;\n            }\n            else\n            {\n                _1331 = fa_shadows[24].w;\n            }\n            _1323 = _1331;\n        }\n        _1305 = _1323;\n    }\n    return _1305;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _1772 = fa_vsm_texel(param);\n    int _1775 = entry & 3;\n    float _1778;\n    if (_1775 == 0)\n    {\n        _1778 = _1772.x;\n    }\n    else\n    {\n        float _1786;\n        if (_1775 == 1)\n        {\n            _1786 = _1772.y;\n        }\n        else\n        {\n            float _1794;\n            if (_1775 == 2)\n            {\n                _1794 = _1772.z;\n            }\n            else\n            {\n                _1794 = _1772.w;\n            }\n            _1786 = _1794;\n        }\n        _1778 = _1786;\n    }\n    return _1778;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _1821 = 0.125 * exp2(float(level));\n    float _1827 = exp2(float(got - level));\n    float _1850 = _1821 * _1827;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_1821)) + vec2(0.5))) / vec2(_1827)) * _1850), _1850, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _1869 = 0.125 * exp2(float(level));\n    vec2 _1878 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_1869));\n    float _1880 = _1878.x;\n    bool _1881 = _1880 < 0.0;\n    bool _1888;\n    if (!_1881)\n    {\n        _1888 = _1878.y < 0.0;\n    }\n    else\n    {\n        _1888 = _1881;\n    }\n    bool _1895;\n    if (!_1888)\n    {\n        _1895 = _1880 >= 64.0;\n    }\n    else\n    {\n        _1895 = _1888;\n    }\n    bool _1902;\n    if (!_1895)\n    {\n        _1902 = _1878.y >= 64.0;\n    }\n    else\n    {\n        _1902 = _1895;\n    }\n    if (_1902)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _1919 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_1878)) & ivec2(63);\n    int param = level;\n    int param_1 = (_1919.y * 64) + _1919.x;\n    float _1931 = fa_vsm_entry(param, param_1);\n    if (_1931 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _1945 = (int(_1931 + 0.5) >> 14) & 15;\n    if (_1945 != level)\n    {\n        int param_2 = level;\n        int param_3 = _1945;\n        vec2 param_4 = _1878;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _1931);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_1878 * _1869), _1869, _1931);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _1982 = int(found.w + 0.5);\n    int _1990 = (_1982 & 16383) - 1;\n    int _1996 = int(fa_shadows[44].w + 0.5);\n    float _2000 = found.z * 0.0078125;\n    float _2005;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2005 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2005 = found.z * 0.01171875;\n    }\n    float _2018 = _2005 * b.z;\n    int _2044 = _1990 / _1996;\n    vec2 _2055 = vec2(float(_1990 - (_2044 * _1996)), float(_2044)) * 136.0;\n    uv = ((_2055 + vec2(4.0)) + clamp((((a.xy + (a.zw * _2018)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_2055 + vec2(0.5)) / fa_shadows[46].xy, (_2055 + vec2(135.5)) / fa_shadows[46].xy);\n    float _2089 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _2094;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2094 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2094 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _2018)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_2094 * (1.0 + (0.5 * b.w))) / _2089), _2000, _2089, ((_2000 * min(b.w, 3.0)) * 0.5) / _2089);\n    fa_vsm_fresh = float(_1982 >> 18);\n    return (_1982 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _1618 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _1623 = clamp(dot(n, l), 0.0, 1.0);\n    float _1629 = sqrt(1.0 - (_1623 * _1623));\n    float _1637 = min(_1629 / max(_1623, 0.20000000298023223876953125), 4.0);\n    float _1642;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _1642 = fa_shadows[26].y;\n    }\n    else\n    {\n        _1642 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _1667 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_1642 * _1629)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _1667.xy;\n    z = vec4(0.0);\n    float _1676 = _1667.x;\n    bool _1679 = _1676 < rect.x;\n    bool _1688;\n    if (!_1679)\n    {\n        _1688 = _1676 > rect.z;\n    }\n    else\n    {\n        _1688 = _1679;\n    }\n    bool _1697;\n    if (!_1688)\n    {\n        _1697 = _1667.y < rect.y;\n    }\n    else\n    {\n        _1697 = _1688;\n    }\n    bool _1706;\n    if (!_1697)\n    {\n        _1706 = _1667.y > rect.w;\n    }\n    else\n    {\n        _1706 = _1697;\n    }\n    bool _1713;\n    if (!_1706)\n    {\n        _1713 = _1667.z > 1.0;\n    }\n    else\n    {\n        _1713 = _1706;\n    }\n    if (_1713)\n    {\n        return false;\n    }\n    float _1722;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _1722 = fa_shadows[26].x;\n    }\n    else\n    {\n        _1722 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_1667.z - ((_1722 * (1.0 + (0.5 * _1637))) / _1618), fa_shadows[ci * 1 + 20].x, _1618, ((fa_shadows[ci * 1 + 20].x * min(_1637, 3.0)) * 0.5) / _1618);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_full_shadow_tex_fa_full_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _1364 = fa_shadow_depth(param, param_1);\n    float _1368;\n    if (conv.x < 0.5)\n    {\n        _1368 = _1364;\n    }\n    else\n    {\n        _1368 = (conv.y * conv.z) / (conv.z - (_1364 * (conv.z - conv.y)));\n    }\n    return _1368;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1266;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _1266 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _1266 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_1266, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1414 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _1420 = vec2(cos(_1414), sin(_1414));\n    vec2 dir = _1420;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1429;\n        if (k < 0.0)\n        {\n            _1429 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1429 = k;\n        }\n        float _1453 = clamp((_1429 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1472 = sqrt((float(i) + 0.5) * 0.0625) * _1453;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _1472));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _1486 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1486 < (zr - (_1472 * plane)))\n            {\n                sum += _1486;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1514 = sum / cnt;\n        float _1524;\n        if (k < 0.0)\n        {\n            _1524 = (-k) / max(_1514, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1524 = k;\n        }\n        fa_shadow_want = ((max(zr - _1514, 0.0) * unit) * _1524) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _1420;\n    }\n    float lit = 0.0;\n    int _1553 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1553; i_1++)\n    {\n        float _1572 = sqrt((float(i_1) + 0.5) / float(_1553)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _1572));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_1572 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1553);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3076 = int(fa_shadows[25].x + 0.5);\n    if (_3076 < 1)\n    {\n        return 1.0;\n    }\n    bool _3085 = fa_shadows[29].y > 0.5;\n    float _3095 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _3098;\n    if (_3085)\n    {\n        _3098 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _3076 - 1;\n        _3098 = fa_shadow_split_at(param);\n    }\n    if (_3095 > _3098)\n    {\n        return 1.0;\n    }\n    int _3120 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3085)\n    {\n        int _3137 = int(fa_shadows[45].w + 0.5);\n        float _3152 = log2(max(((fa_shadows[45].x * _3095) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _3157 = clamp(int(floor(_3152)), 0, _3137);\n        own = _3157;\n        if (((fa_shadows[25].y > 0.0) && (_3152 > 0.0)) && (_3157 < _3137))\n        {\n            t = clamp((fract(_3152) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _3182 = (_3120 == 2) && (own < _3137);\n        wide = _3182;\n        int _3184;\n        if (_3182)\n        {\n            _3184 = min((own + 2), _3137);\n        }\n        else\n        {\n            _3184 = own;\n        }\n        m = _3184;\n        end = _3137 + 1;\n        tries = _3137 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3200 = _3076 > 1;\n        bool _3207;\n        if (_3200)\n        {\n            _3207 = _3095 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3207 = _3200;\n        }\n        if (_3207)\n        {\n            m = 1;\n        }\n        bool _3211 = _3076 > 2;\n        bool _3218;\n        if (_3211)\n        {\n            _3218 = _3095 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3218 = _3211;\n        }\n        if (_3218)\n        {\n            m = 2;\n        }\n        bool _3222 = _3076 > 3;\n        bool _3229;\n        if (_3222)\n        {\n            _3229 = _3095 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3229 = _3222;\n        }\n        if (_3229)\n        {\n            m = 3;\n        }\n        int _3233 = min(_3076, 4);\n        end = _3233;\n        tries = _3233;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_3085)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _3269 = clamp(dot(n, l), 0.0, 1.0);\n        float _3275 = sqrt(1.0 - (_3269 * _3269));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _3275, min(_3275 / max(_3269, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    int _3437;\n    float _3465;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_3085)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _3322 = fa_vsm_page_at(param_1, param_2);\n            float _3324 = _3322.w;\n            bool _3325 = _3324 >= 0.0;\n            has = _3325;\n            none = (_3324 > (-1.5)) && (!_3325);\n            if (_3325)\n            {\n                vec4 param_3 = _3322;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _3345 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3345;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _3361 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3361;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _3120;\n            float param_25 = fa_shadows[25].w;\n            float _3395 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3395;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3404 = (v >= 0.0) && (v < 1.0);\n            bool _3415;\n            if (_3404)\n            {\n                _3415 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _3415 = _3404;\n            }\n            if (!_3415)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _3437 = end;\n            }\n            else\n            {\n                _3437 = m + 1;\n            }\n            m = _3437;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3085)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3465 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3465 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _3484 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _3465, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_3095 - (fa_shadow_split_at(param_28) - _3484)) / _3484, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3085)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3085)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _3533 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_3095 - (fa_shadows[24].x - _3533)) / _3533, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _3554;\n        if ((found + 1) < _3076)\n        {\n            _3554 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3554 = 1.0;\n        }\n        s = mix(s, _3554, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(vec4 coord, vec3 n, vec3 l)\n{\n    vec3 param = coord.xyz / vec3(coord.w);\n    vec3 param_1 = n;\n    vec3 param_2 = l;\n    float _3582 = fa_shadow_sun(param, param_1, param_2);\n    return _3582;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _2154 = int(face.y + 0.5);\n    int _2165 = 32 >> _2154;\n    int _2168 = 32 >> ((want < _2154) ? _2154 : want);\n    int n = _2168;\n    vec2 _2180 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _2192 = ivec2(clamp(floor(_2180 * float(_2168)), vec2(0.0), vec2(float(_2168 - 1))));\n    ivec2 page = _2192;\n    int _2210 = (((((_2165 * _2165) - (_2168 * _2168)) * 4) / 3) + (_2192.y * _2168)) + _2192.x;\n    int param = int(face.x + 0.5) + (_2210 >> 2);\n    vec4 _2220 = fa_light_texel(param);\n    int _2223 = _2210 & 3;\n    float _2227;\n    if (_2223 == 0)\n    {\n        _2227 = _2220.x;\n    }\n    else\n    {\n        float _2235;\n        if (_2223 == 1)\n        {\n            _2235 = _2220.y;\n        }\n        else\n        {\n            float _2243;\n            if (_2223 == 2)\n            {\n                _2243 = _2220.z;\n            }\n            else\n            {\n                _2243 = _2220.w;\n            }\n            _2235 = _2243;\n        }\n        _2227 = _2235;\n    }\n    if (_2227 < 0.5)\n    {\n        return -1;\n    }\n    int _2262 = int(_2227 + 0.5);\n    int _2266 = (_2262 >> 14) & 15;\n    int _2268 = 32 >> _2266;\n    n = _2268;\n    float _2271 = float(_2268);\n    page = ivec2(clamp(floor(_2180 * _2271), vec2(0.0), vec2(float(_2268 - 1))));\n    int _2283 = (_2262 & 16383) - 1;\n    int _2288 = int(fa_shadows[44].w + 0.5);\n    float _2299 = ((2.0 * face.z) * q.z) / (_2271 * 128.0);\n    float _2304;\n    if (biases.y > 0.0)\n    {\n        _2304 = biases.y;\n    }\n    else\n    {\n        _2304 = 1.5 * _2299;\n    }\n    vec3 _2318 = q + (dq * _2304);\n    float _2326 = _2318.z;\n    int _2346 = _2283 / _2288;\n    vec2 _2356 = vec2(float(_2283 - (_2346 * _2288)), float(_2346)) * 136.0;\n    uv = ((_2356 + vec2(4.0)) + clamp(((((_2318.xy / vec2((2.0 * face.z) * max(_2326, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_2356 + vec2(0.5)) / fa_shadows[46].xy, (_2356 + vec2(135.5)) / fa_shadows[46].xy);\n    float _2386;\n    if (biases.x > 0.0)\n    {\n        _2386 = biases.x;\n    }\n    else\n    {\n        _2386 = 1.5 * _2299;\n    }\n    z = vec4(_2326 - (_2386 * (1.0 + (0.5 * biases.z))), _2299, (_2299 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_2262 >> 18);\n    return _2266;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2420 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2427;\n    if (!_2420)\n    {\n        _2427 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2427 = _2420;\n    }\n    if (_2427)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2440 = fa_light_texel(param);\n    float _2441 = _2440.x;\n    if (_2441 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2450 = int(_2441 + 0.5);\n    int param_1 = _2450;\n    vec4 _2454 = fa_light_texel(param_1);\n    int param_2 = _2450 + 1;\n    vec4 _2459 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2462 = _2454.y;\n    if (_2462 > 0.0)\n    {\n        float _2479 = 1.0 - smoothstep(0.75 * _2462, _2462, length(world - fa_shadows[27].xyz));\n        fade = _2479;\n        if (_2479 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _2487 = _2454.x;\n    bool _2488 = _2487 > 2.5;\n    int face = 0;\n    bool _2492 = _2487 > 3.5;\n    bool _2504;\n    if (!_2492)\n    {\n        bool _2497 = !_2488;\n        bool _2503;\n        if (_2497)\n        {\n            _2503 = _2487 > 1.5;\n        }\n        else\n        {\n            _2503 = _2497;\n        }\n        _2504 = _2503;\n    }\n    else\n    {\n        _2504 = _2492;\n    }\n    if (_2504)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2518 = clamp(dot(n, l), 0.0, 1.0);\n    float _2524 = sqrt(1.0 - (_2518 * _2518));\n    int _2529 = int(_2454.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2488)\n    {\n        int param_4 = _2450 + 2;\n        vec4 _2548 = fa_light_texel(param_4);\n        int param_5 = (_2450 + 3) + face;\n        vec4 _2555 = fa_light_texel(param_5);\n        if (_2555.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _2566 = world - lpos;\n        vec3 axis;\n        if (_2492)\n        {\n            int param_6 = face;\n            vec3 param_7 = _2566;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2524;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2450 + 4;\n            vec3 _2596 = fa_light_texel(param_12).xyz;\n            int param_13 = _2450 + 5;\n            vec3 _2602 = fa_light_texel(param_13).xyz;\n            int param_14 = _2450 + 6;\n            vec3 _2608 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_2566, _2596), dot(_2566, _2602), dot(_2566, _2608));\n            vec3 _2628 = vec3(dot(n, _2596), dot(n, _2602), dot(n, _2608));\n            axis = _2628;\n            dq = _2628 * _2524;\n        }\n        planes = _2548.xy;\n        bool _2638 = q.z < _2548.x;\n        bool _2647;\n        if (!_2638)\n        {\n            _2647 = q.z > planes.y;\n        }\n        else\n        {\n            _2647 = _2638;\n        }\n        bool _2660;\n        if (!_2647)\n        {\n            _2660 = abs(q.x) > (_2548.w * q.z);\n        }\n        else\n        {\n            _2660 = _2647;\n        }\n        bool _2673;\n        if (!_2660)\n        {\n            _2673 = abs(q.y) > (_2548.w * q.z);\n        }\n        else\n        {\n            _2673 = _2660;\n        }\n        if (_2673)\n        {\n            return 1.0;\n        }\n        float _2680 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_2459.xy, min(sqrt(1.0 - (_2680 * _2680)) / max(abs(dot(n, _2566)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_2555.xy, _2548.w, 0.0);\n        int _2754 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_2548.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _2459.z)), int(_2555.z + 0.5), 5);\n        own = _2754;\n        bool _2759 = (_2529 == 2) && (_2754 < 5);\n        wide = _2759;\n        tries = _2759 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _2768 = (_2450 + 2) + (face * 6);\n        int param_15 = _2768;\n        int param_16 = _2768 + 1;\n        int param_17 = _2768 + 3;\n        vec4 _2782 = fa_light_texel(param_17);\n        int param_18 = _2768 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _2768 + 5;\n        vec4 _2791 = fa_light_texel(param_19);\n        float _2803 = _2791.x * max(dot(_2782, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _2820 = clamp(dot(n, _2782.xyz), -1.0, 1.0);\n        float _2839 = min(sqrt(1.0 - (_2820 * _2820)) / max(abs(dot(n, world - lpos)) / max(dot(_2782, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _2842 = _2459.y;\n        float _2844;\n        if (_2842 > 0.0)\n        {\n            _2844 = _2842;\n        }\n        else\n        {\n            _2844 = 1.5 * _2803;\n        }\n        vec4 _2864 = vec4(world + (n * (_2844 * _2524)), 1.0);\n        float _2868 = dot(_2782, _2864);\n        if (_2868 < _2791.y)\n        {\n            return 1.0;\n        }\n        vec2 _2885 = vec2(dot(fa_light_texel(param_15), _2864), dot(fa_light_texel(param_16), _2864)) / vec2(_2868);\n        uv = _2885;\n        bool _2890 = _2885.x < rect.x;\n        bool _2899;\n        if (!_2890)\n        {\n            _2899 = uv.x > rect.z;\n        }\n        else\n        {\n            _2899 = _2890;\n        }\n        bool _2908;\n        if (!_2899)\n        {\n            _2908 = uv.y < rect.y;\n        }\n        else\n        {\n            _2908 = _2899;\n        }\n        bool _2917;\n        if (!_2908)\n        {\n            _2917 = uv.y > rect.w;\n        }\n        else\n        {\n            _2917 = _2908;\n        }\n        if (_2917)\n        {\n            return 1.0;\n        }\n        float _2923 = _2459.x;\n        float _2925;\n        if (_2923 > 0.0)\n        {\n            _2925 = _2923;\n        }\n        else\n        {\n            _2925 = 1.5 * _2803;\n        }\n        z = vec4(_2868 - (_2925 * (1.0 + (0.5 * _2839))), _2803, (_2803 * min(_2839, 3.0)) * 0.5, 0.0);\n        planes = _2791.yz;\n    }\n    float s = -1.0;\n    int _2965;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2488)\n        {\n            if (wide)\n            {\n                _2965 = min((own + 2), 5);\n            }\n            else\n            {\n                _2965 = own;\n            }\n            int param_20 = _2965;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _2986 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _2986;\n            if (_2986 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _2529;\n        float param_37 = _2454.w;\n        float _3025 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n        if (wide)\n        {\n            wide = false;\n            bool _3030 = _3025 < 1.0;\n            bool _3041;\n            if (_3030)\n            {\n                _3041 = (fa_shadow_want * exp2(float(got - own))) > 3.5;\n            }\n            else\n            {\n                _3041 = _3030;\n            }\n            if (!_3041)\n            {\n                continue;\n            }\n        }\n        s = _3025;\n        if (_2488)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _3056;\n    if (s < 0.0)\n    {\n        _3056 = 1.0;\n    }\n    else\n    {\n        _3056 = mix(1.0, s, fade);\n    }\n    return _3056;\n}\n\nLightSample fa_light(int li, vec3 world_pos, vec3 gn, vec4 coord)\n{\n    int param = li;\n    vec3 param_1 = world_pos;\n    vec3 param_2 = gn;\n    LightSample _3598 = fa_light_sample_n(param, param_1, param_2);\n    vec3 _3979 = _3598.color;\n    float _3981 = _3598.shadow;\n    if ((_3598.type == 0) && (li == 0))\n    {\n        vec4 param_3 = coord;\n        vec3 param_4 = gn;\n        vec3 param_5 = _3598.direction;\n        float _3614 = fa_shadow(param_3, param_4, param_5);\n        _3981 = _3614;\n        _3979 *= _3614;\n    }\n    else\n    {\n        bool _3625 = _3598.type != 0;\n        bool _3631;\n        if (_3625)\n        {\n            _3631 = _3598.attenuation > 0.0;\n        }\n        else\n        {\n            _3631 = _3625;\n        }\n        if (_3631)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            vec3 param_9 = fa_light_texel(param_7).xyz;\n            vec3 param_10 = world_pos;\n            vec3 param_11 = gn;\n            vec3 param_12 = _3598.direction;\n            float _3650 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _3981 = _3650;\n            _3979 *= _3650;\n        }\n    }\n    return LightSample(_3598.direction, _3979, _3598.attenuation, _3981, _3598._distance, _3598.type);\n}\n\nvec3 fa_apply_fog(inout vec3 result, vec3 world_pos)\n{\n    bool _3663 = fa_mesh_fs_params[7].w > 0.0;\n    bool _3670;\n    if (!_3663)\n    {\n        _3670 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _3670 = _3663;\n    }\n    if (_3670)\n    {\n        vec3 _3678 = world_pos - fa_mesh_fs_params[0].xyz;\n        float _3684 = dot(_3678, fa_mesh_fs_params[9].xyz);\n        bool _3688 = fa_mesh_fs_params[9].w > 0.5;\n        float _3689;\n        if (_3688)\n        {\n            _3689 = _3684;\n        }\n        else\n        {\n            _3689 = length(_3678);\n        }\n        float _3701 = _3689 - fa_mesh_fs_params[8].x;\n        if (_3701 > 0.0)\n        {\n            float _3710 = fa_mesh_fs_params[7].w * _3701;\n            float tau = _3710 * _3710;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _3726;\n                if (_3688)\n                {\n                    _3726 = world_pos.y - (fa_mesh_fs_params[9].y * _3684);\n                }\n                else\n                {\n                    _3726 = fa_mesh_fs_params[0].y;\n                }\n                float _3747 = mix(_3726, world_pos.y, clamp(fa_mesh_fs_params[8].x / _3689, 0.0, 1.0));\n                float _3751 = world_pos.y - _3747;\n                float _3756 = _3747 - fa_mesh_fs_params[8].z;\n                float _3761 = world_pos.y - fa_mesh_fs_params[8].z;\n                bool _3764 = _3756 <= 0.0;\n                bool _3765 = !_3764;\n                bool _3771;\n                if (_3765)\n                {\n                    _3771 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3771 = _3764;\n                }\n                float _3772;\n                if (_3771)\n                {\n                    _3772 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _3772 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _3756, 80.0));\n                }\n                bool _3799;\n                if (_3765)\n                {\n                    _3799 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3799 = _3764;\n                }\n                float _3800;\n                if (_3799)\n                {\n                    _3800 = fa_mesh_fs_params[8].y * _3756;\n                }\n                else\n                {\n                    _3800 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _3756, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _3825 = _3761 <= 0.0;\n                bool _3832;\n                if (!_3825)\n                {\n                    _3832 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3832 = _3825;\n                }\n                float _3833;\n                if (_3832)\n                {\n                    _3833 = fa_mesh_fs_params[8].y * _3761;\n                }\n                else\n                {\n                    _3833 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _3761, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _3860;\n                if (abs(_3751) < 0.001000000047497451305389404296875)\n                {\n                    _3860 = _3772;\n                }\n                else\n                {\n                    _3860 = (_3833 - _3800) / _3751;\n                }\n                tau += (_3701 * max(_3860, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    vec3 _3898 = normalize(v_normal);\n    vec3 lit = fa_mesh_fs_params[1].xyz * fa_material[0].xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        vec3 param_1 = v_pos;\n        vec3 param_2 = _3898;\n        vec4 param_3 = v_shadow;\n        LightSample _3930 = fa_light(param, param_1, param_2, param_3);\n        lit += ((fa_material[0].xyz * _3930.color) * max(dot(_3898, _3930.direction), 0.0));\n    }\n    vec3 param_4 = lit;\n    vec3 param_5 = v_pos;\n    vec3 _3953 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = vec4(_3953, 1.0);\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    fa_user_main();\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_343",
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
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1317",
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
            "inst_name": "_3905",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_343",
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
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1317",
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
            "inst_name": "_3905",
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
