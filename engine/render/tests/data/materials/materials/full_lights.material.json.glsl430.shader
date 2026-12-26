{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "cd56ce8bc0fdc11a25642cf2036a9cf8d09a05337fca99554012887b7f535ab9",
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
      "fs": "#version 430\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_full_light_tex_fa_full_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_full_light_atlas_fa_env_smp;\nlayout(binding = 2) uniform sampler2D fa_full_shadow_tex_fa_full_shadow_smp;\n\nlayout(location = 1) in vec3 v_normal;\nlayout(location = 0) in vec3 v_pos;\nlayout(location = 2) in vec4 v_shadow;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nvec3 fa_light_tint;\nbool fa_light_is_area;\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(fa_mesh_fs_params[10].x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_full_light_tex_fa_full_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_full_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_full_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _414 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _427 = (c - (ru * hx)) - p;\n        vec3 _433 = ru * (2.0 * hx);\n        float _439 = max(dot(_433, _433), 9.9999999392252902907785028219223e-09);\n        float _443 = dot(_427, _433);\n        float t = clamp((-_443) / _439, 0.0, 1.0);\n        if (_414)\n        {\n            float _458 = dot(r, _433);\n            float _464 = _439 - (_458 * _458);\n            if (abs(_464) > (9.9999997473787516355514526367188e-06 * _439))\n            {\n                t = clamp(((dot(r, _427) * _458) - _443) / _464, 0.0, 1.0);\n            }\n        }\n        return (p + _427) + (_433 * t);\n    }\n    vec3 q = p;\n    float _496 = dot(r, axis);\n    bool _504;\n    if (_414)\n    {\n        _504 = abs(_496) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _504 = _414;\n    }\n    if (_504)\n    {\n        float _514 = dot(c - p, axis) / _496;\n        if (_514 > 0.0)\n        {\n            q = p + (r * _514);\n        }\n    }\n    vec3 _527 = q - c;\n    vec2 xy = vec2(dot(_527, ru), dot(_527, uu));\n    if (shape > 0.5)\n    {\n        float _542 = length(xy);\n        if (_542 > hx)\n        {\n            xy *= (hx / _542);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _194 = abs(d);\n    float _198 = _194.x;\n    float _201 = _194.y;\n    bool _202 = _198 >= _201;\n    bool _211;\n    if (_202)\n    {\n        _211 = _198 >= _194.z;\n    }\n    else\n    {\n        _211 = _202;\n    }\n    int _212;\n    if (_211)\n    {\n        _212 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _227;\n        if (_201 >= _194.z)\n        {\n            _227 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _227 = (d.z > 0.0) ? 4 : 5;\n        }\n        _212 = _227;\n    }\n    return _212;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _332 = dot(d, right);\n    float _336 = dot(d, up);\n    float _347;\n    if (((_332 * _332) + (_336 * _336)) > 1.0000000133514319600180897396058e-10)\n    {\n        _347 = atan(_336, _332) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _347 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_347 - floor(_347)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _580 = fa_light_base(param);\n    bool _584 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _580;\n    vec4 _588 = fa_light_texel(param_1);\n    int param_2 = _580 + 1;\n    vec4 _593 = fa_light_texel(param_2);\n    float _596 = _593.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _608 = _584 && (_596 > 2.5);\n    fa_light_is_area = _608;\n    bool _610 = _596 < 0.5;\n    vec3 l;\n    if (_610)\n    {\n        l = normalize(_588.xyz);\n        if (_584)\n        {\n            int param_3 = _580 + 6;\n            vec4 _625 = fa_light_texel(param_3);\n            if (_625.z > 0.5)\n            {\n                int param_4 = _580 + 4;\n                vec4 _635 = fa_light_texel(param_4);\n                int param_5 = _580 + 5;\n                vec4 _640 = fa_light_texel(param_5);\n                vec2 param_6 = _625.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _635.xyz) * _635.w, (-dot(world_pos, _640.xyz)) * _640.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _670 = _588.xyz;\n        vec3 _672 = _670 - world_pos;\n        vec3 to_light = _672;\n        float _675 = length(_672);\n        float reach = _675;\n        bool front = true;\n        if (_608)\n        {\n            int param_8 = _580 + 7;\n            reach = max(_675 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _580 + 4;\n            vec4 _699 = fa_light_texel(param_9);\n            int param_10 = _580 + 5;\n            vec4 _704 = fa_light_texel(param_10);\n            int param_11 = _580 + 6;\n            vec4 _709 = fa_light_texel(param_11);\n            float _710 = _709.w;\n            int param_12 = _580 + 2;\n            vec3 _717 = normalize(fa_light_texel(param_12).xyz);\n            bool _719 = _710 > 1.5;\n            bool _727;\n            if (!_719)\n            {\n                _727 = dot(_717, to_light) < 0.0;\n            }\n            else\n            {\n                _727 = _719;\n            }\n            front = _727;\n            vec3 r = vec3(0.0);\n            vec3 _736 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _740 = dot(n, n) > 0.5;\n            bool _748;\n            if (_740)\n            {\n                _748 = dot(_736, _736) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _748 = _740;\n            }\n            if (_748)\n            {\n                r = reflect(-normalize(_736), normalize(n));\n            }\n            vec3 param_13 = _670;\n            vec3 param_14 = _717;\n            vec3 param_15 = _699.xyz;\n            vec3 param_16 = _704.xyz;\n            float param_17 = _699.w;\n            float param_18 = _704.w;\n            float param_19 = _710;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _784 = length(to_light);\n        dist = _784;\n        l = to_light / vec3(max(_784, 9.9999997473787516355514526367188e-05));\n        float _798 = reach / max(_588.w, 0.001000000047497451305389404296875);\n        float _804 = clamp(1.0 - (_798 * _798), 0.0, 1.0);\n        float _806;\n        if (front)\n        {\n            _806 = _804 * _804;\n        }\n        else\n        {\n            _806 = 0.0;\n        }\n        atten = _806;\n        bool _817 = _596 < 2.5;\n        if ((_596 > 1.5) && _817)\n        {\n            int param_22 = _580 + 2;\n            vec4 _825 = fa_light_texel(param_22);\n            float _835 = _825.w;\n            int param_23 = _580 + 3;\n            vec4 _840 = fa_light_texel(param_23);\n            float _841 = _840.x;\n            float cos_inner = _841;\n            if (_841 > 1.5)\n            {\n                cos_inner = mix(_835, 1.0, 0.25);\n            }\n            atten *= smoothstep(_835, cos_inner, dot(-l, normalize(_825.xyz)));\n        }\n        if (_584 && (_596 < 1.5))\n        {\n            int param_24 = _580 + 6;\n            vec4 _865 = fa_light_texel(param_24);\n            if (_865.z > 0.5)\n            {\n                vec3 _873 = -to_light;\n                int param_25 = _580 + 4;\n                int param_26 = _580 + 5;\n                vec3 _887 = fa_light_texel(param_25).xyz;\n                vec3 _891 = fa_light_texel(param_26).xyz;\n                vec3 _900 = vec3(dot(_873, _887), dot(_873, _891), dot(_873, cross(_887, _891)));\n                vec3 param_27 = _900;\n                int _904 = fa_cube_face(param_27);\n                int param_28 = _904;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _931 = vec2(dot(_900, cross(param_29, param_30)), dot(_900, param_30)) / vec2(max(dot(_900, param_29), 9.9999997473787516355514526367188e-05));\n                int _935 = _904 / 3;\n                vec2 param_31 = _865.xy + (vec2(float(_904 - (_935 * 3)), float(_935)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _931.x), 0.5 - (0.5 * _931.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _580 + 7;\n            vec4 _965 = fa_light_texel(param_33);\n            if (_965.z > 0.5)\n            {\n                int param_34 = _580 + 2;\n                int param_35 = _580 + 4;\n                int param_36 = _580 + 5;\n                vec2 param_37 = _965.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_584 && _817)\n            {\n                int param_42 = _580 + 6;\n                vec4 _1012 = fa_light_texel(param_42);\n                int param_43 = _580 + 7;\n                vec4 _1017 = fa_light_texel(param_43);\n                bool _1020 = _1012.z > 0.5;\n                bool _1027;\n                if (!_1020)\n                {\n                    _1027 = _1017.z > 0.5;\n                }\n                else\n                {\n                    _1027 = _1020;\n                }\n                if (_1027)\n                {\n                    int param_44 = _580 + 2;\n                    vec4 _1034 = fa_light_texel(param_44);\n                    vec3 _1038 = normalize(_1034.xyz);\n                    int param_45 = _580 + 4;\n                    vec4 _1043 = fa_light_texel(param_45);\n                    int param_46 = _580 + 5;\n                    vec4 _1048 = fa_light_texel(param_46);\n                    if (_1020)\n                    {\n                        vec3 _1056 = -to_light;\n                        float _1063 = _1034.w;\n                        float _1079 = 0.5 / max(dot(_1056, _1038) * (sqrt(max(1.0 - (_1063 * _1063), 0.0)) / max(_1063, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1012.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1056, _1043.xyz) * _1079), 0.5 - (dot(_1056, _1048.xyz) * _1079));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1017.z > 0.5)\n                    {\n                        vec2 param_49 = _1017.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1038;\n                        vec3 param_52 = _1043.xyz;\n                        vec3 param_53 = _1048.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _3277 = _593.xyz * atten;\n    if (_584)\n    {\n        _3277 *= fa_light_tint;\n    }\n    int _1148;\n    if (_610)\n    {\n        _1148 = 0;\n    }\n    else\n    {\n        _1148 = ((_596 > 1.5) && (_596 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _3277, atten, 1.0, dist, _1148);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1214;\n    if (i == 0)\n    {\n        _1214 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _1232;\n        if (i == 1)\n        {\n            _1232 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _1240;\n            if (i == 2)\n            {\n                _1240 = fa_shadows[24].z;\n            }\n            else\n            {\n                _1240 = fa_shadows[24].w;\n            }\n            _1232 = _1240;\n        }\n        _1214 = _1232;\n    }\n    return _1214;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _1681 = fa_vsm_texel(param);\n    int _1684 = entry & 3;\n    float _1687;\n    if (_1684 == 0)\n    {\n        _1687 = _1681.x;\n    }\n    else\n    {\n        float _1695;\n        if (_1684 == 1)\n        {\n            _1695 = _1681.y;\n        }\n        else\n        {\n            float _1703;\n            if (_1684 == 2)\n            {\n                _1703 = _1681.z;\n            }\n            else\n            {\n                _1703 = _1681.w;\n            }\n            _1695 = _1703;\n        }\n        _1687 = _1695;\n    }\n    return _1687;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _1730 = 0.125 * exp2(float(level));\n    float _1736 = exp2(float(got - level));\n    float _1759 = _1730 * _1736;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_1730)) + vec2(0.5))) / vec2(_1736)) * _1759), _1759, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _1778 = 0.125 * exp2(float(level));\n    vec2 _1787 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_1778));\n    float _1789 = _1787.x;\n    bool _1790 = _1789 < 0.0;\n    bool _1797;\n    if (!_1790)\n    {\n        _1797 = _1787.y < 0.0;\n    }\n    else\n    {\n        _1797 = _1790;\n    }\n    bool _1804;\n    if (!_1797)\n    {\n        _1804 = _1789 >= 64.0;\n    }\n    else\n    {\n        _1804 = _1797;\n    }\n    bool _1811;\n    if (!_1804)\n    {\n        _1811 = _1787.y >= 64.0;\n    }\n    else\n    {\n        _1811 = _1804;\n    }\n    if (_1811)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _1828 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_1787)) & ivec2(63);\n    int param = level;\n    int param_1 = (_1828.y * 64) + _1828.x;\n    float _1840 = fa_vsm_entry(param, param_1);\n    if (_1840 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _1854 = (int(_1840 + 0.5) >> 14) & 15;\n    if (_1854 != level)\n    {\n        int param_2 = level;\n        int param_3 = _1854;\n        vec2 param_4 = _1787;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _1840);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_1787 * _1778), _1778, _1840);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _1891 = int(found.w + 0.5);\n    int _1899 = (_1891 & 16383) - 1;\n    int _1905 = int(fa_shadows[44].w + 0.5);\n    float _1909 = found.z * 0.0078125;\n    float _1914;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _1914 = fa_shadows[26].y;\n    }\n    else\n    {\n        _1914 = found.z * 0.01171875;\n    }\n    float _1927 = _1914 * b.z;\n    int _1953 = _1899 / _1905;\n    vec2 _1969 = (vec2(float(_1899 - (_1953 * _1905)), float(_1953)) * 136.0) + vec2(4.0, 4.0 + fa_shadows[46].w);\n    uv = (_1969 + clamp((((a.xy + (a.zw * _1927)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_1969 - vec2(3.5)) / fa_shadows[46].xy, (_1969 + vec2(131.5)) / fa_shadows[46].xy);\n    float _2001 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _2006;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2006 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2006 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _1927)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_2006 * (1.0 + (0.5 * b.w))) / _2001), _1909, _2001, ((_1909 * min(b.w, 3.0)) * 0.5) / _2001);\n    fa_vsm_fresh = float(_1891 >> 18);\n    return (_1891 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _1527 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _1532 = clamp(dot(n, l), 0.0, 1.0);\n    float _1538 = sqrt(1.0 - (_1532 * _1532));\n    float _1546 = min(_1538 / max(_1532, 0.20000000298023223876953125), 4.0);\n    float _1551;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _1551 = fa_shadows[26].y;\n    }\n    else\n    {\n        _1551 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _1576 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_1551 * _1538)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _1576.xy;\n    z = vec4(0.0);\n    float _1585 = _1576.x;\n    bool _1588 = _1585 < rect.x;\n    bool _1597;\n    if (!_1588)\n    {\n        _1597 = _1585 > rect.z;\n    }\n    else\n    {\n        _1597 = _1588;\n    }\n    bool _1606;\n    if (!_1597)\n    {\n        _1606 = _1576.y < rect.y;\n    }\n    else\n    {\n        _1606 = _1597;\n    }\n    bool _1615;\n    if (!_1606)\n    {\n        _1615 = _1576.y > rect.w;\n    }\n    else\n    {\n        _1615 = _1606;\n    }\n    bool _1622;\n    if (!_1615)\n    {\n        _1622 = _1576.z > 1.0;\n    }\n    else\n    {\n        _1622 = _1615;\n    }\n    if (_1622)\n    {\n        return false;\n    }\n    float _1631;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _1631 = fa_shadows[26].x;\n    }\n    else\n    {\n        _1631 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_1576.z - ((_1631 * (1.0 + (0.5 * _1546))) / _1527), fa_shadows[ci * 1 + 20].x, _1527, ((fa_shadows[ci * 1 + 20].x * min(_1546, 3.0)) * 0.5) / _1527);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_full_shadow_tex_fa_full_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _1273 = fa_shadow_depth(param, param_1);\n    float _1277;\n    if (conv.x < 0.5)\n    {\n        _1277 = _1273;\n    }\n    else\n    {\n        _1277 = (conv.y * conv.z) / (conv.z - (_1273 * (conv.z - conv.y)));\n    }\n    return _1277;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1175;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _1175 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _1175 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_1175, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1323 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _1329 = vec2(cos(_1323), sin(_1323));\n    vec2 dir = _1329;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1338;\n        if (k < 0.0)\n        {\n            _1338 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1338 = k;\n        }\n        float _1362 = clamp((_1338 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1381 = sqrt((float(i) + 0.5) * 0.0625) * _1362;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _1381));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _1395 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1395 < (zr - (_1381 * plane)))\n            {\n                sum += _1395;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1423 = sum / cnt;\n        float _1433;\n        if (k < 0.0)\n        {\n            _1433 = (-k) / max(_1423, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1433 = k;\n        }\n        fa_shadow_want = ((max(zr - _1423, 0.0) * unit) * _1433) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _1329;\n    }\n    float lit = 0.0;\n    int _1462 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1462; i_1++)\n    {\n        float _1481 = sqrt((float(i_1) + 0.5) / float(_1462)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _1481));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_1481 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1462);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2383 = int(fa_shadows[25].x + 0.5);\n    if (_2383 < 1)\n    {\n        return 1.0;\n    }\n    bool _2392 = fa_shadows[29].y > 0.5;\n    float _2402 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _2405;\n    if (_2392)\n    {\n        _2405 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _2383 - 1;\n        _2405 = fa_shadow_split_at(param);\n    }\n    if (_2402 > _2405)\n    {\n        return 1.0;\n    }\n    int _2427 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_2392)\n    {\n        int _2445 = int(fa_shadows[45].w + 0.5);\n        float _2461 = log2(max(((fa_shadows[45].x * _2402) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _2466 = clamp(int(floor(_2461)), 0, _2445);\n        own = _2466;\n        if (((fa_shadows[25].y > 0.0) && (_2461 > 0.0)) && (_2466 < _2445))\n        {\n            t = clamp((fract(_2461) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _2491 = (_2427 == 2) && (own < _2445);\n        wide = _2491;\n        int _2493;\n        if (_2491)\n        {\n            _2493 = min((own + 2), _2445);\n        }\n        else\n        {\n            _2493 = own;\n        }\n        m = _2493;\n        end = _2445 + 1;\n        tries = _2445 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _2509 = _2383 > 1;\n        bool _2516;\n        if (_2509)\n        {\n            _2516 = _2402 > fa_shadows[24].x;\n        }\n        else\n        {\n            _2516 = _2509;\n        }\n        if (_2516)\n        {\n            m = 1;\n        }\n        bool _2520 = _2383 > 2;\n        bool _2527;\n        if (_2520)\n        {\n            _2527 = _2402 > fa_shadows[24].y;\n        }\n        else\n        {\n            _2527 = _2520;\n        }\n        if (_2527)\n        {\n            m = 2;\n        }\n        bool _2531 = _2383 > 3;\n        bool _2538;\n        if (_2531)\n        {\n            _2538 = _2402 > fa_shadows[24].z;\n        }\n        else\n        {\n            _2538 = _2531;\n        }\n        if (_2538)\n        {\n            m = 3;\n        }\n        int _2542 = min(_2383, 4);\n        end = _2542;\n        tries = _2542;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_2392)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _2578 = clamp(dot(n, l), 0.0, 1.0);\n        float _2584 = sqrt(1.0 - (_2578 * _2578));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _2584, min(_2584 / max(_2578, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    int _2747;\n    float _2775;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_2392)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _2632 = fa_vsm_page_at(param_1, param_2);\n            float _2634 = _2632.w;\n            bool _2635 = _2634 >= 0.0;\n            has = _2635;\n            none = (_2634 > (-1.5)) && (!_2635);\n            if (_2635)\n            {\n                vec4 param_3 = _2632;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _2655 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _2655;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _2671 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _2671;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _2427;\n            float param_25 = fa_shadows[25].w;\n            float _2705 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _2705;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _2714 = (v >= 0.0) && (v < 1.0);\n            bool _2725;\n            if (_2714)\n            {\n                _2725 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _2725 = _2714;\n            }\n            if (!_2725)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _2747 = end;\n            }\n            else\n            {\n                _2747 = m + 1;\n            }\n            m = _2747;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_2392)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _2775 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _2775 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _2794 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _2775, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_2402 - (fa_shadow_split_at(param_28) - _2794)) / _2794, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_2392)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_2392)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _2843 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_2402 - (fa_shadows[24].x - _2843)) / _2843, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _2864;\n        if ((found + 1) < _2383)\n        {\n            _2864 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _2864 = 1.0;\n        }\n        s = mix(s, _2864, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(vec4 coord, vec3 n, vec3 l)\n{\n    vec3 param = coord.xyz / vec3(coord.w);\n    vec3 param_1 = n;\n    vec3 param_2 = l;\n    float _2892 = fa_shadow_sun(param, param_1, param_2);\n    return _2892;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2063 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2070;\n    if (!_2063)\n    {\n        _2070 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2070 = _2063;\n    }\n    if (_2070)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2083 = fa_light_texel(param);\n    float _2084 = _2083.x;\n    if (_2084 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2093 = int(_2084 + 0.5);\n    int param_1 = _2093;\n    vec4 _2097 = fa_light_texel(param_1);\n    int param_2 = _2093 + 1;\n    vec4 _2102 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2105 = _2097.y;\n    if (_2105 > 0.0)\n    {\n        float _2122 = 1.0 - smoothstep(0.75 * _2105, _2105, length(world - fa_shadows[27].xyz));\n        fade = _2122;\n        if (_2122 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2097.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2146 = (_2093 + 2) + (face * 6);\n    int param_4 = _2146;\n    int param_5 = _2146 + 1;\n    int param_6 = _2146 + 3;\n    vec4 _2160 = fa_light_texel(param_6);\n    int param_7 = _2146 + 4;\n    vec4 _2165 = fa_light_texel(param_7);\n    int param_8 = _2146 + 5;\n    vec4 _2170 = fa_light_texel(param_8);\n    float _2182 = _2170.x * max(dot(_2160, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2187 = clamp(dot(n, l), 0.0, 1.0);\n    float _2210 = clamp(dot(n, _2160.xyz), -1.0, 1.0);\n    float _2229 = min(sqrt(1.0 - (_2210 * _2210)) / max(abs(dot(n, world - lpos)) / max(dot(_2160, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2232 = _2102.y;\n    float _2234;\n    if (_2232 > 0.0)\n    {\n        _2234 = _2232;\n    }\n    else\n    {\n        _2234 = 1.5 * _2182;\n    }\n    vec4 _2254 = vec4(world + (n * (_2234 * sqrt(1.0 - (_2187 * _2187)))), 1.0);\n    float _2258 = dot(_2160, _2254);\n    float _2261 = _2170.y;\n    if (_2258 < _2261)\n    {\n        return 1.0;\n    }\n    vec2 _2276 = vec2(dot(fa_light_texel(param_4), _2254), dot(fa_light_texel(param_5), _2254)) / vec2(_2258);\n    float _2278 = _2276.x;\n    bool _2281 = _2278 < _2165.x;\n    bool _2290;\n    if (!_2281)\n    {\n        _2290 = _2278 > _2165.z;\n    }\n    else\n    {\n        _2290 = _2281;\n    }\n    bool _2299;\n    if (!_2290)\n    {\n        _2299 = _2276.y < _2165.y;\n    }\n    else\n    {\n        _2299 = _2290;\n    }\n    bool _2308;\n    if (!_2299)\n    {\n        _2308 = _2276.y > _2165.w;\n    }\n    else\n    {\n        _2308 = _2299;\n    }\n    if (_2308)\n    {\n        return 1.0;\n    }\n    float _2314 = _2102.x;\n    float _2316;\n    if (_2314 > 0.0)\n    {\n        _2316 = _2314;\n    }\n    else\n    {\n        _2316 = 1.5 * _2182;\n    }\n    vec2 param_9 = _2276;\n    vec4 param_10 = _2165;\n    float param_11 = _2258 - (_2316 * (1.0 + (0.5 * _2229)));\n    float param_12 = _2182;\n    float param_13 = 1.0;\n    float param_14 = _2170.z * 0.25;\n    float param_15 = (_2182 * min(_2229, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2261, _2170.z);\n    int param_17 = int(_2097.z + 0.5);\n    float param_18 = _2097.w;\n    float _2367 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _2367, fade);\n}\n\nLightSample fa_light(int li, vec3 world_pos, vec3 gn, vec4 coord)\n{\n    int param = li;\n    vec3 param_1 = world_pos;\n    vec3 param_2 = gn;\n    LightSample _2909 = fa_light_sample_n(param, param_1, param_2);\n    vec3 _3290 = _2909.color;\n    float _3292 = _2909.shadow;\n    if ((_2909.type == 0) && (li == 0))\n    {\n        vec4 param_3 = coord;\n        vec3 param_4 = gn;\n        vec3 param_5 = _2909.direction;\n        float _2925 = fa_shadow(param_3, param_4, param_5);\n        _3292 = _2925;\n        _3290 *= _2925;\n    }\n    else\n    {\n        bool _2936 = _2909.type != 0;\n        bool _2942;\n        if (_2936)\n        {\n            _2942 = _2909.attenuation > 0.0;\n        }\n        else\n        {\n            _2942 = _2936;\n        }\n        if (_2942)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            vec3 param_9 = fa_light_texel(param_7).xyz;\n            vec3 param_10 = world_pos;\n            vec3 param_11 = gn;\n            vec3 param_12 = _2909.direction;\n            float _2961 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _3292 = _2961;\n            _3290 *= _2961;\n        }\n    }\n    return LightSample(_2909.direction, _3290, _2909.attenuation, _3292, _2909._distance, _2909.type);\n}\n\nvec3 fa_apply_fog(inout vec3 result, vec3 world_pos)\n{\n    bool _2974 = fa_mesh_fs_params[7].w > 0.0;\n    bool _2981;\n    if (!_2974)\n    {\n        _2981 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _2981 = _2974;\n    }\n    if (_2981)\n    {\n        vec3 _2989 = world_pos - fa_mesh_fs_params[0].xyz;\n        float _2995 = dot(_2989, fa_mesh_fs_params[9].xyz);\n        bool _2999 = fa_mesh_fs_params[9].w > 0.5;\n        float _3000;\n        if (_2999)\n        {\n            _3000 = _2995;\n        }\n        else\n        {\n            _3000 = length(_2989);\n        }\n        float _3012 = _3000 - fa_mesh_fs_params[8].x;\n        if (_3012 > 0.0)\n        {\n            float _3021 = fa_mesh_fs_params[7].w * _3012;\n            float tau = _3021 * _3021;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _3037;\n                if (_2999)\n                {\n                    _3037 = world_pos.y - (fa_mesh_fs_params[9].y * _2995);\n                }\n                else\n                {\n                    _3037 = fa_mesh_fs_params[0].y;\n                }\n                float _3058 = mix(_3037, world_pos.y, clamp(fa_mesh_fs_params[8].x / _3000, 0.0, 1.0));\n                float _3062 = world_pos.y - _3058;\n                float _3067 = _3058 - fa_mesh_fs_params[8].z;\n                float _3072 = world_pos.y - fa_mesh_fs_params[8].z;\n                bool _3075 = _3067 <= 0.0;\n                bool _3076 = !_3075;\n                bool _3082;\n                if (_3076)\n                {\n                    _3082 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3082 = _3075;\n                }\n                float _3083;\n                if (_3082)\n                {\n                    _3083 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _3083 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _3067, 80.0));\n                }\n                bool _3110;\n                if (_3076)\n                {\n                    _3110 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3110 = _3075;\n                }\n                float _3111;\n                if (_3110)\n                {\n                    _3111 = fa_mesh_fs_params[8].y * _3067;\n                }\n                else\n                {\n                    _3111 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _3067, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _3136 = _3072 <= 0.0;\n                bool _3143;\n                if (!_3136)\n                {\n                    _3143 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3143 = _3136;\n                }\n                float _3144;\n                if (_3143)\n                {\n                    _3144 = fa_mesh_fs_params[8].y * _3072;\n                }\n                else\n                {\n                    _3144 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _3072, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _3171;\n                if (abs(_3062) < 0.001000000047497451305389404296875)\n                {\n                    _3171 = _3083;\n                }\n                else\n                {\n                    _3171 = (_3144 - _3111) / _3062;\n                }\n                tau += (_3012 * max(_3171, 0.0));\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    vec3 _3209 = normalize(v_normal);\n    vec3 lit = fa_mesh_fs_params[1].xyz * fa_material[0].xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        vec3 param_1 = v_pos;\n        vec3 param_2 = _3209;\n        vec4 param_3 = v_shadow;\n        LightSample _3241 = fa_light(param, param_1, param_2, param_3);\n        lit += ((fa_material[0].xyz * _3241.color) * max(dot(_3209, _3241.direction), 0.0));\n    }\n    vec3 param_4 = lit;\n    vec3 param_5 = v_pos;\n    vec3 _3264 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = vec4(_3264, 1.0);\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    fa_user_main();\n}\n\n",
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
            "inst_name": "_252",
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
            "inst_name": "_1226",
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
            "inst_name": "_3216",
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
            "inst_name": "_252",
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
            "inst_name": "_1226",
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
            "inst_name": "_3216",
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
