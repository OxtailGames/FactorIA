{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "cd56ce8bc0fdc11a25642cf2036a9cf8d09a05337fca99554012887b7f535ab9",
  "slang": "metal_macos",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 v_pos [[user(locn0)]];\n    float3 v_normal [[user(locn1)]];\n    float4 v_shadow [[user(locn2)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _49 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_49 >> 16) & 255), float((_49 >> 8) & 255), float(_49 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_world_position(thread const float3& p, thread float4x4& fa_model)\n{\n    return (fa_model * float4(p, 1.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_world_direction(thread const float3& n, thread float4x4& fa_model)\n{\n    float3 _111 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return fast::normalize((((_111 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _111) < 0.0) ? (-1.0) : 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_shadow_coord(thread const float3& world)\n{\n    return float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_user_main(thread float4x4& fa_model, thread float3& fa_position, thread float3& v_pos, thread float3& v_normal, thread float3& fa_normal, thread float4& v_shadow, thread float4& gl_Position, constant fa_mesh_vs_params& _177)\n{\n    float3 param = fa_position;\n    float3 _157 = fa_world_position(param, fa_model);\n    v_pos = _157;\n    float3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1, fa_model);\n    float3 param_2 = _157;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = _177.fa_view_proj * float4(_157, 1.0);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _177 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 fa_model = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    fa_user_main(fa_model, in.fa_position, out.v_pos, out.v_normal, in.fa_normal, out.v_shadow, out.gl_Position, _177);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float4 base;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 v_pos [[user(locn0)]];\n    float3 v_normal [[user(locn1)]];\n    float4 v_shadow [[user(locn2)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(constant fa_mesh_fs_params& _252)\n{\n    return min(int(_252.fa_counts.x), 32);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _252)\n{\n    return li * ((_252.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp)\n{\n    return fa_full_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    return fa_full_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_full_light_atlas.get_width(), fa_full_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _414 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _427 = (c - (ru * hx)) - p;\n        float3 _433 = ru * (2.0 * hx);\n        float _439 = fast::max(dot(_433, _433), 9.9999999392252902907785028219223e-09);\n        float _443 = dot(_427, _433);\n        float t = fast::clamp((-_443) / _439, 0.0, 1.0);\n        if (_414)\n        {\n            float _458 = dot(r, _433);\n            float _464 = _439 - (_458 * _458);\n            if (abs(_464) > (9.9999997473787516355514526367188e-06 * _439))\n            {\n                t = fast::clamp(((dot(r, _427) * _458) - _443) / _464, 0.0, 1.0);\n            }\n        }\n        return (p + _427) + (_433 * t);\n    }\n    float3 q = p;\n    float _496 = dot(r, axis);\n    bool _504;\n    if (_414)\n    {\n        _504 = abs(_496) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _504 = _414;\n    }\n    if (_504)\n    {\n        float _514 = dot(c - p, axis) / _496;\n        if (_514 > 0.0)\n        {\n            q = p + (r * _514);\n        }\n    }\n    float3 _527 = q - c;\n    float2 xy = float2(dot(_527, ru), dot(_527, uu));\n    if (shape > 0.5)\n    {\n        float _542 = length(xy);\n        if (_542 > hx)\n        {\n            xy *= (hx / _542);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _194 = abs(d);\n    float _198 = _194.x;\n    float _201 = _194.y;\n    bool _202 = _198 >= _201;\n    bool _211;\n    if (_202)\n    {\n        _211 = _198 >= _194.z;\n    }\n    else\n    {\n        _211 = _202;\n    }\n    int _212;\n    if (_211)\n    {\n        _212 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _227;\n        if (_201 >= _194.z)\n        {\n            _227 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _227 = (d.z > 0.0) ? 4 : 5;\n        }\n        _212 = _227;\n    }\n    return _212;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float _332 = dot(d, right);\n    float _336 = dot(d, up);\n    float _347;\n    if (((_332 * _332) + (_336 * _336)) > 1.0000000133514319600180897396058e-10)\n    {\n        _347 = precise::atan2(_336, _332) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _347 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_347 - floor(_347)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _252, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _580 = fa_light_base(param, _252);\n    bool _584 = _252.fa_ambient.w > 4.5;\n    int param_1 = _580;\n    float4 _588 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _580 + 1;\n    float4 _593 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float _596 = _593.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _608 = _584 && (_596 > 2.5);\n    fa_light_is_area = _608;\n    bool _610 = _596 < 0.5;\n    float3 l;\n    if (_610)\n    {\n        l = fast::normalize(_588.xyz);\n        if (_584)\n        {\n            int param_3 = _580 + 6;\n            float4 _625 = fa_light_texel(param_3, fa_full_light_tex, fa_full_shadow_smp);\n            if (_625.z > 0.5)\n            {\n                int param_4 = _580 + 4;\n                float4 _635 = fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp);\n                int param_5 = _580 + 5;\n                float4 _640 = fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp);\n                float2 param_6 = _625.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _635.xyz) * _635.w, (-dot(world_pos, _640.xyz)) * _640.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _670 = _588.xyz;\n        float3 _672 = _670 - world_pos;\n        float3 to_light = _672;\n        float _675 = length(_672);\n        float reach = _675;\n        bool front = true;\n        if (_608)\n        {\n            int param_8 = _580 + 7;\n            reach = fast::max(_675 - fa_light_texel(param_8, fa_full_light_tex, fa_full_shadow_smp).w, 0.0);\n            int param_9 = _580 + 4;\n            float4 _699 = fa_light_texel(param_9, fa_full_light_tex, fa_full_shadow_smp);\n            int param_10 = _580 + 5;\n            float4 _704 = fa_light_texel(param_10, fa_full_light_tex, fa_full_shadow_smp);\n            int param_11 = _580 + 6;\n            float4 _709 = fa_light_texel(param_11, fa_full_light_tex, fa_full_shadow_smp);\n            float _710 = _709.w;\n            int param_12 = _580 + 2;\n            float3 _717 = fast::normalize(fa_light_texel(param_12, fa_full_light_tex, fa_full_shadow_smp).xyz);\n            bool _719 = _710 > 1.5;\n            bool _727;\n            if (!_719)\n            {\n                _727 = dot(_717, to_light) < 0.0;\n            }\n            else\n            {\n                _727 = _719;\n            }\n            front = _727;\n            float3 r = float3(0.0);\n            float3 _736 = _252.fa_camera_pos.xyz - world_pos;\n            bool _740 = dot(n, n) > 0.5;\n            bool _748;\n            if (_740)\n            {\n                _748 = dot(_736, _736) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _748 = _740;\n            }\n            if (_748)\n            {\n                r = reflect(-fast::normalize(_736), fast::normalize(n));\n            }\n            float3 param_13 = _670;\n            float3 param_14 = _717;\n            float3 param_15 = _699.xyz;\n            float3 param_16 = _704.xyz;\n            float param_17 = _699.w;\n            float param_18 = _704.w;\n            float param_19 = _710;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _784 = length(to_light);\n        dist = _784;\n        l = to_light / float3(fast::max(_784, 9.9999997473787516355514526367188e-05));\n        float _798 = reach / fast::max(_588.w, 0.001000000047497451305389404296875);\n        float _804 = fast::clamp(1.0 - (_798 * _798), 0.0, 1.0);\n        float _806;\n        if (front)\n        {\n            _806 = _804 * _804;\n        }\n        else\n        {\n            _806 = 0.0;\n        }\n        atten = _806;\n        bool _817 = _596 < 2.5;\n        if ((_596 > 1.5) && _817)\n        {\n            int param_22 = _580 + 2;\n            float4 _825 = fa_light_texel(param_22, fa_full_light_tex, fa_full_shadow_smp);\n            float _835 = _825.w;\n            int param_23 = _580 + 3;\n            float4 _840 = fa_light_texel(param_23, fa_full_light_tex, fa_full_shadow_smp);\n            float _841 = _840.x;\n            float cos_inner = _841;\n            if (_841 > 1.5)\n            {\n                cos_inner = mix(_835, 1.0, 0.25);\n            }\n            atten *= smoothstep(_835, cos_inner, dot(-l, fast::normalize(_825.xyz)));\n        }\n        if (_584 && (_596 < 1.5))\n        {\n            int param_24 = _580 + 6;\n            float4 _865 = fa_light_texel(param_24, fa_full_light_tex, fa_full_shadow_smp);\n            if (_865.z > 0.5)\n            {\n                float3 _873 = -to_light;\n                int param_25 = _580 + 4;\n                int param_26 = _580 + 5;\n                float3 _887 = fa_light_texel(param_25, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _891 = fa_light_texel(param_26, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _900 = float3(dot(_873, _887), dot(_873, _891), dot(_873, cross(_887, _891)));\n                float3 param_27 = _900;\n                int _904 = fa_cube_face(param_27);\n                int param_28 = _904;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _931 = float2(dot(_900, cross(param_29, param_30)), dot(_900, param_30)) / float2(fast::max(dot(_900, param_29), 9.9999997473787516355514526367188e-05));\n                int _935 = _904 / 3;\n                float2 param_31 = _865.xy + (float2(float(_904 - (_935 * 3)), float(_935)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _931.x), 0.5 - (0.5 * _931.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_full_light_atlas, fa_env_smp);\n            }\n            int param_33 = _580 + 7;\n            float4 _965 = fa_light_texel(param_33, fa_full_light_tex, fa_full_shadow_smp);\n            if (_965.z > 0.5)\n            {\n                int param_34 = _580 + 2;\n                int param_35 = _580 + 4;\n                int param_36 = _580 + 5;\n                float2 param_37 = _965.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_full_light_tex, fa_full_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_584 && _817)\n            {\n                int param_42 = _580 + 6;\n                float4 _1012 = fa_light_texel(param_42, fa_full_light_tex, fa_full_shadow_smp);\n                int param_43 = _580 + 7;\n                float4 _1017 = fa_light_texel(param_43, fa_full_light_tex, fa_full_shadow_smp);\n                bool _1020 = _1012.z > 0.5;\n                bool _1027;\n                if (!_1020)\n                {\n                    _1027 = _1017.z > 0.5;\n                }\n                else\n                {\n                    _1027 = _1020;\n                }\n                if (_1027)\n                {\n                    int param_44 = _580 + 2;\n                    float4 _1034 = fa_light_texel(param_44, fa_full_light_tex, fa_full_shadow_smp);\n                    float3 _1038 = fast::normalize(_1034.xyz);\n                    int param_45 = _580 + 4;\n                    float4 _1043 = fa_light_texel(param_45, fa_full_light_tex, fa_full_shadow_smp);\n                    int param_46 = _580 + 5;\n                    float4 _1048 = fa_light_texel(param_46, fa_full_light_tex, fa_full_shadow_smp);\n                    if (_1020)\n                    {\n                        float3 _1056 = -to_light;\n                        float _1063 = _1034.w;\n                        float _1079 = 0.5 / fast::max(dot(_1056, _1038) * (sqrt(fast::max(1.0 - (_1063 * _1063), 0.0)) / fast::max(_1063, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1012.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1056, _1043.xyz) * _1079), 0.5 - (dot(_1056, _1048.xyz) * _1079));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_full_light_atlas, fa_env_smp);\n                    }\n                    if (_1017.z > 0.5)\n                    {\n                        float2 param_49 = _1017.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1038;\n                        float3 param_52 = _1043.xyz;\n                        float3 param_53 = _1048.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_full_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _3277 = _593.xyz * atten;\n    if (_584)\n    {\n        _3277 *= fa_light_tint;\n    }\n    int _1148;\n    if (_610)\n    {\n        _1148 = 0;\n    }\n    else\n    {\n        _1148 = ((_596 > 1.5) && (_596 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _3277, atten, 1.0, dist, _1148 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _1226)\n{\n    float _1214;\n    if (i == 0)\n    {\n        _1214 = _1226.fa_shadow_split.x;\n    }\n    else\n    {\n        float _1232;\n        if (i == 1)\n        {\n            _1232 = _1226.fa_shadow_split.y;\n        }\n        else\n        {\n            float _1240;\n            if (i == 2)\n            {\n                _1240 = _1226.fa_shadow_split.z;\n            }\n            else\n            {\n                _1240 = _1226.fa_shadow_split.w;\n            }\n            _1232 = _1240;\n        }\n        _1214 = _1232;\n    }\n    return _1214;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1226)\n{\n    int param = (int(_1226.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1226)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _1681 = fa_vsm_texel(param, fa_full_light_tex, fa_full_shadow_smp, _1226);\n    int _1684 = entry & 3;\n    float _1687;\n    if (_1684 == 0)\n    {\n        _1687 = _1681.x;\n    }\n    else\n    {\n        float _1695;\n        if (_1684 == 1)\n        {\n            _1695 = _1681.y;\n        }\n        else\n        {\n            float _1703;\n            if (_1684 == 2)\n            {\n                _1703 = _1681.z;\n            }\n            else\n            {\n                _1703 = _1681.w;\n            }\n            _1695 = _1703;\n        }\n        _1687 = _1695;\n    }\n    return _1687;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _1226)\n{\n    float _1730 = 0.125 * exp2(float(level0));\n    float _1736 = exp2(float(got - level0));\n    float _1759 = _1730 * _1736;\n    return float4(_1226.fa_vsm_win[got].xy + (floor((page + floor(((_1226.fa_vsm_win[level0].xy - _1226.fa_vsm_win[got].xy) / float2(_1730)) + float2(0.5))) / float2(_1736)) * _1759), _1759, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1226)\n{\n    float _1778 = 0.125 * exp2(float(level0));\n    float2 _1787 = floor((at - _1226.fa_vsm_win[level0].xy) / float2(_1778));\n    float _1789 = _1787.x;\n    bool _1790 = _1789 < 0.0;\n    bool _1797;\n    if (!_1790)\n    {\n        _1797 = _1787.y < 0.0;\n    }\n    else\n    {\n        _1797 = _1790;\n    }\n    bool _1804;\n    if (!_1797)\n    {\n        _1804 = _1789 >= 64.0;\n    }\n    else\n    {\n        _1804 = _1797;\n    }\n    bool _1811;\n    if (!_1804)\n    {\n        _1811 = _1787.y >= 64.0;\n    }\n    else\n    {\n        _1811 = _1804;\n    }\n    if (_1811)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _1828 = (int2(_1226.fa_vsm_win[level0].zw + float2(0.5)) + int2(_1787)) & int2(63);\n    int param = level0;\n    int param_1 = (_1828.y * 64) + _1828.x;\n    float _1840 = fa_vsm_entry(param, param_1, fa_full_light_tex, fa_full_shadow_smp, _1226);\n    if (_1840 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _1854 = (int(_1840 + 0.5) >> 14) & 15;\n    if (_1854 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _1854;\n        float2 param_4 = _1787;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _1226).xyz, _1840);\n    }\n    return float4(_1226.fa_vsm_win[level0].xy + (_1787 * _1778), _1778, _1840);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _1226)\n{\n    int _1891 = int(found.w + 0.5);\n    int _1899 = (_1891 & 16383) - 1;\n    int _1905 = int(_1226.fa_vsm_az.w + 0.5);\n    float _1909 = found.z * 0.0078125;\n    float _1914;\n    if (_1226.fa_shadow_bias.y > 0.0)\n    {\n        _1914 = _1226.fa_shadow_bias.y;\n    }\n    else\n    {\n        _1914 = found.z * 0.01171875;\n    }\n    float _1927 = _1914 * b.z;\n    int _1953 = _1899 / _1905;\n    float2 _1969 = (float2(float(_1899 - (_1953 * _1905)), float(_1953)) * 136.0) + float2(4.0, 4.0 + _1226.fa_vsm_atlas.w);\n    uv = (_1969 + fast::clamp((((a.xy + (a.zw * _1927)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _1226.fa_vsm_atlas.xy;\n    rect = float4((_1969 - float2(3.5)) / _1226.fa_vsm_atlas.xy, (_1969 + float2(131.5)) / _1226.fa_vsm_atlas.xy);\n    float _2001 = fast::max(_1226.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _2006;\n    if (_1226.fa_shadow_bias.x > 0.0)\n    {\n        _2006 = _1226.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2006 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _1927)) - _1226.fa_vsm_ax.w) * _1226.fa_vsm_ay.w, 0.0, 1.0) - ((_2006 * (1.0 + (0.5 * b.w))) / _2001), _1909, _2001, ((_1909 * fast::min(b.w, 3.0)) * 0.5) / _2001);\n    fa_vsm_fresh = float(_1891 >> 18);\n    return (_1891 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _1226)\n{\n    float _1527 = fast::max(_1226.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _1532 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _1538 = sqrt(1.0 - (_1532 * _1532));\n    float _1546 = fast::min(_1538 / fast::max(_1532, 0.20000000298023223876953125), 4.0);\n    float _1551;\n    if (_1226.fa_shadow_bias.y > 0.0)\n    {\n        _1551 = _1226.fa_shadow_bias.y;\n    }\n    else\n    {\n        _1551 = 1.5 * _1226.fa_shadow_info[ci].x;\n    }\n    float4 _1576 = _1226.fa_shadow_mat[ci] * float4(world + (n * (_1551 * _1538)), 1.0);\n    rect = _1226.fa_shadow_rect[ci];\n    uv = _1576.xy;\n    z = float4(0.0);\n    float _1585 = _1576.x;\n    bool _1588 = _1585 < rect.x;\n    bool _1597;\n    if (!_1588)\n    {\n        _1597 = _1585 > rect.z;\n    }\n    else\n    {\n        _1597 = _1588;\n    }\n    bool _1606;\n    if (!_1597)\n    {\n        _1606 = _1576.y < rect.y;\n    }\n    else\n    {\n        _1606 = _1597;\n    }\n    bool _1615;\n    if (!_1606)\n    {\n        _1615 = _1576.y > rect.w;\n    }\n    else\n    {\n        _1615 = _1606;\n    }\n    bool _1622;\n    if (!_1615)\n    {\n        _1622 = _1576.z > 1.0;\n    }\n    else\n    {\n        _1622 = _1615;\n    }\n    if (_1622)\n    {\n        return false;\n    }\n    float _1631;\n    if (_1226.fa_shadow_bias.x > 0.0)\n    {\n        _1631 = _1226.fa_shadow_bias.x;\n    }\n    else\n    {\n        _1631 = 1.5 * _1226.fa_shadow_info[ci].x;\n    }\n    z = float4(_1576.z - ((_1631 * (1.0 + (0.5 * _1546))) / _1527), _1226.fa_shadow_info[ci].x, _1527, ((_1226.fa_shadow_info[ci].x * fast::min(_1546, 3.0)) * 0.5) / _1527);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.sample(fa_full_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1273 = fa_shadow_depth(param, param_1, fa_full_shadow_smp, fa_full_shadow_tex);\n    float _1277;\n    if (conv.x < 0.5)\n    {\n        _1277 = _1273;\n    }\n    else\n    {\n        _1277 = (conv.y * conv.z) / (conv.z - (_1273 * (conv.z - conv.y)));\n    }\n    return _1277;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _252, thread float4& gl_FragCoord)\n{\n    float _1175;\n    if (gl_FragCoord.x >= _252.fa_stereo_px.x)\n    {\n        _1175 = _252.fa_stereo_px.x;\n    }\n    else\n    {\n        _1175 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_1175, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _252, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1226, texture2d<float> fa_full_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_full_shadow_smp, fa_full_shadow_tex));\n    }\n    float _1323 = fa_shadow_noise(_252, gl_FragCoord) * 6.283185482025146484375;\n    float2 _1329 = float2(cos(_1323), sin(_1323));\n    float2 dir = _1329;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1338;\n        if (k < 0.0)\n        {\n            _1338 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1338 = k;\n        }\n        float _1362 = fast::clamp((_1338 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1381 = sqrt((float(i) + 0.5) * 0.0625) * _1362;\n            float2 param_3 = uv + (dir * (_1226.fa_shadow_bias.zw * _1381));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1395 = fa_shadow_fetch(param_3, param_4, param_5, fa_full_shadow_smp, fa_full_shadow_tex);\n            if (_1395 < (zr - (_1381 * plane)))\n            {\n                sum += _1395;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1423 = sum / cnt;\n        float _1433;\n        if (k < 0.0)\n        {\n            _1433 = (-k) / fast::max(_1423, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1433 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _1423, 0.0) * unit) * _1433) / texel_m;\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _1329;\n    }\n    float lit = 0.0;\n    int _1462 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1462; i_1++)\n    {\n        float _1481 = sqrt((float(i_1) + 0.5) / float(_1462)) * radius;\n        float2 param_7 = uv + (dir * (_1226.fa_shadow_bias.zw * _1481));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1481 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_full_shadow_smp, fa_full_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1462);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _252, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1226, texture2d<float> fa_full_shadow_tex)\n{\n    if (_252.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2383 = int(_1226.fa_shadow_cfg.x + 0.5);\n    if (_2383 < 1)\n    {\n        return 1.0;\n    }\n    bool _2392 = _1226.fa_shadow_lcfg.y > 0.5;\n    float _2402 = dot(world - _1226.fa_shadow_eye.xyz, _1226.fa_shadow_fwd.xyz);\n    float _2405;\n    if (_2392)\n    {\n        _2405 = _1226.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _2383 - 1;\n        _2405 = fa_shadow_split_at(param, _1226);\n    }\n    if (_2402 > _2405)\n    {\n        return 1.0;\n    }\n    int _2427 = int(_1226.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_2392)\n    {\n        int _2445 = int(_1226.fa_vsm_sel.w + 0.5);\n        float _2461 = log2(fast::max(((_1226.fa_vsm_sel.x * _2402) + _1226.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _1226.fa_vsm_sel.z;\n        int _2466 = clamp(int(floor(_2461)), 0, _2445);\n        own = _2466;\n        if (((_1226.fa_shadow_cfg.y > 0.0) && (_2461 > 0.0)) && (_2466 < _2445))\n        {\n            t = fast::clamp((fract(_2461) - (1.0 - _1226.fa_shadow_cfg.y)) / _1226.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _2491 = (_2427 == 2) && (own < _2445);\n        wide = _2491;\n        int _2493;\n        if (_2491)\n        {\n            _2493 = min((own + 2), _2445);\n        }\n        else\n        {\n            _2493 = own;\n        }\n        m = _2493;\n        end = _2445 + 1;\n        tries = _2445 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _2509 = _2383 > 1;\n        bool _2516;\n        if (_2509)\n        {\n            _2516 = _2402 > _1226.fa_shadow_split.x;\n        }\n        else\n        {\n            _2516 = _2509;\n        }\n        if (_2516)\n        {\n            m = 1;\n        }\n        bool _2520 = _2383 > 2;\n        bool _2527;\n        if (_2520)\n        {\n            _2527 = _2402 > _1226.fa_shadow_split.y;\n        }\n        else\n        {\n            _2527 = _2520;\n        }\n        if (_2527)\n        {\n            m = 2;\n        }\n        bool _2531 = _2383 > 3;\n        bool _2538;\n        if (_2531)\n        {\n            _2538 = _2402 > _1226.fa_shadow_split.z;\n        }\n        else\n        {\n            _2538 = _2531;\n        }\n        if (_2538)\n        {\n            m = 3;\n        }\n        int _2542 = min(_2383, 4);\n        end = _2542;\n        tries = _2542;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_2392)\n    {\n        pa = float4(dot(world, _1226.fa_vsm_ax.xyz), dot(world, _1226.fa_vsm_ay.xyz), dot(n, _1226.fa_vsm_ax.xyz), dot(n, _1226.fa_vsm_ay.xyz));\n        float _2578 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _2584 = sqrt(1.0 - (_2578 * _2578));\n        pb = float4(dot(world, _1226.fa_vsm_az.xyz), dot(n, _1226.fa_vsm_az.xyz), _2584, fast::min(_2584 / fast::max(_2578, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _2747;\n    float _2775;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_2392)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _2632 = fa_vsm_page_at(param_1, param_2, fa_full_light_tex, fa_full_shadow_smp, _1226);\n            float _2634 = _2632.w;\n            bool _2635 = _2634 >= 0.0;\n            has = _2635;\n            none = (_2634 > (-1.5)) && (!_2635);\n            if (_2635)\n            {\n                float4 param_3 = _2632;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _2655 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _1226);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _2655;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _2671 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _1226);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _2671;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _2427;\n            float param_25 = _1226.fa_shadow_cfg.w;\n            float _2705 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, fa_shadow_rmax, fa_shadow_want, _252, fa_full_shadow_smp, gl_FragCoord, _1226, fa_full_shadow_tex);\n            v = _2705;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _2714 = (v >= 0.0) && (v < 1.0);\n            bool _2725;\n            if (_2714)\n            {\n                _2725 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _2725 = _2714;\n            }\n            if (!_2725)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _2747 = end;\n            }\n            else\n            {\n                _2747 = m + 1;\n            }\n            m = _2747;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_2392)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_1226.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _2775 = fa_shadow_split_at(param_26, _1226);\n                }\n                else\n                {\n                    _2775 = _1226.fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _2794 = _1226.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_27, _1226) - _2775, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = fast::clamp((_2402 - (fa_shadow_split_at(param_28, _1226) - _2794)) / _2794, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_2392)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_2392)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _2843 = fast::max(_1226.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _1226.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_2402 - (_1226.fa_shadow_split.x - _2843)) / _2843, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _2864;\n        if ((found + 1) < _2383)\n        {\n            _2864 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _2864 = 1.0;\n        }\n        s = mix(s, _2864, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow(thread const float4& coord, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _252, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1226, texture2d<float> fa_full_shadow_tex)\n{\n    float3 param = coord.xyz / float3(coord.w);\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _2892 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _252, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1226, fa_full_shadow_tex);\n    return _2892;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _252, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1226, texture2d<float> fa_full_shadow_tex)\n{\n    bool _2063 = _252.fa_pbr.z < 0.5;\n    bool _2070;\n    if (!_2063)\n    {\n        _2070 = _1226.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2070 = _2063;\n    }\n    if (_2070)\n    {\n        return 1.0;\n    }\n    int param = (int(_1226.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2083 = fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n    float _2084 = _2083.x;\n    if (_2084 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2093 = int(_2084 + 0.5);\n    int param_1 = _2093;\n    float4 _2097 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _2093 + 1;\n    float4 _2102 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float fade = 1.0;\n    float _2105 = _2097.y;\n    if (_2105 > 0.0)\n    {\n        float _2122 = 1.0 - smoothstep(0.75 * _2105, _2105, length(world - _1226.fa_shadow_eye.xyz));\n        fade = _2122;\n        if (_2122 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2097.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2146 = (_2093 + 2) + (face * 6);\n    int param_4 = _2146;\n    int param_5 = _2146 + 1;\n    int param_6 = _2146 + 3;\n    float4 _2160 = fa_light_texel(param_6, fa_full_light_tex, fa_full_shadow_smp);\n    int param_7 = _2146 + 4;\n    float4 _2165 = fa_light_texel(param_7, fa_full_light_tex, fa_full_shadow_smp);\n    int param_8 = _2146 + 5;\n    float4 _2170 = fa_light_texel(param_8, fa_full_light_tex, fa_full_shadow_smp);\n    float _2182 = _2170.x * fast::max(dot(_2160, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2187 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2210 = fast::clamp(dot(n, _2160.xyz), -1.0, 1.0);\n    float _2229 = fast::min(sqrt(1.0 - (_2210 * _2210)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2160, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2232 = _2102.y;\n    float _2234;\n    if (_2232 > 0.0)\n    {\n        _2234 = _2232;\n    }\n    else\n    {\n        _2234 = 1.5 * _2182;\n    }\n    float4 _2254 = float4(world + (n * (_2234 * sqrt(1.0 - (_2187 * _2187)))), 1.0);\n    float _2258 = dot(_2160, _2254);\n    float _2261 = _2170.y;\n    if (_2258 < _2261)\n    {\n        return 1.0;\n    }\n    float2 _2276 = float2(dot(fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp), _2254), dot(fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp), _2254)) / float2(_2258);\n    float _2278 = _2276.x;\n    bool _2281 = _2278 < _2165.x;\n    bool _2290;\n    if (!_2281)\n    {\n        _2290 = _2278 > _2165.z;\n    }\n    else\n    {\n        _2290 = _2281;\n    }\n    bool _2299;\n    if (!_2290)\n    {\n        _2299 = _2276.y < _2165.y;\n    }\n    else\n    {\n        _2299 = _2290;\n    }\n    bool _2308;\n    if (!_2299)\n    {\n        _2308 = _2276.y > _2165.w;\n    }\n    else\n    {\n        _2308 = _2299;\n    }\n    if (_2308)\n    {\n        return 1.0;\n    }\n    float _2314 = _2102.x;\n    float _2316;\n    if (_2314 > 0.0)\n    {\n        _2316 = _2314;\n    }\n    else\n    {\n        _2316 = 1.5 * _2182;\n    }\n    float2 param_9 = _2276;\n    float4 param_10 = _2165;\n    float param_11 = _2258 - (_2316 * (1.0 + (0.5 * _2229)));\n    float param_12 = _2182;\n    float param_13 = 1.0;\n    float param_14 = _2170.z * 0.25;\n    float param_15 = (_2182 * fast::min(_2229, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2261, _2170.z);\n    int param_17 = int(_2097.z + 0.5);\n    float param_18 = _2097.w;\n    float _2367 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_rmax, fa_shadow_want, _252, fa_full_shadow_smp, gl_FragCoord, _1226, fa_full_shadow_tex);\n    return mix(1.0, _2367, fade);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float4& coord, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _252, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1226, texture2d<float> fa_full_shadow_tex)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _2909 = fa_light_sample_n(param, param_1, param_2, _252, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _3290 = _2909.color;\n    float _3292 = _2909.shadow;\n    if ((_2909.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _2909.direction;\n        float _2925 = fa_shadow(param_3, param_4, param_5, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _252, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1226, fa_full_shadow_tex);\n        _3292 = _2925;\n        _3290 *= _2925;\n    }\n    else\n    {\n        bool _2936 = _2909.type != 0;\n        bool _2942;\n        if (_2936)\n        {\n            _2942 = _2909.attenuation > 0.0;\n        }\n        else\n        {\n            _2942 = _2936;\n        }\n        if (_2942)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6, _252);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _2909.direction;\n            float _2961 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12, fa_shadow_rmax, fa_shadow_want, _252, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1226, fa_full_shadow_tex);\n            _3292 = _2961;\n            _3290 *= _2961;\n        }\n    }\n    return LightSample{ _2909.direction, _3290, _2909.attenuation, _3292, _2909._distance, _2909.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_apply_fog(thread float3& result, thread const float3& world_pos, constant fa_mesh_fs_params& _252)\n{\n    bool _2974 = _252.fa_fog.w > 0.0;\n    bool _2981;\n    if (!_2974)\n    {\n        _2981 = _252.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _2981 = _2974;\n    }\n    if (_2981)\n    {\n        float3 _2989 = world_pos - _252.fa_camera_pos.xyz;\n        float _2995 = dot(_2989, _252.fa_fog_c.xyz);\n        bool _2999 = _252.fa_fog_c.w > 0.5;\n        float _3000;\n        if (_2999)\n        {\n            _3000 = _2995;\n        }\n        else\n        {\n            _3000 = length(_2989);\n        }\n        float _3012 = _3000 - _252.fa_fog_b.x;\n        if (_3012 > 0.0)\n        {\n            float _3021 = _252.fa_fog.w * _3012;\n            float tau = _3021 * _3021;\n            if (_252.fa_fog_b.y > 0.0)\n            {\n                float _3037;\n                if (_2999)\n                {\n                    _3037 = world_pos.y - (_252.fa_fog_c.y * _2995);\n                }\n                else\n                {\n                    _3037 = _252.fa_camera_pos.y;\n                }\n                float _3058 = mix(_3037, world_pos.y, fast::clamp(_252.fa_fog_b.x / _3000, 0.0, 1.0));\n                float _3062 = world_pos.y - _3058;\n                float _3067 = _3058 - _252.fa_fog_b.z;\n                float _3072 = world_pos.y - _252.fa_fog_b.z;\n                bool _3075 = _3067 <= 0.0;\n                bool _3076 = !_3075;\n                bool _3082;\n                if (_3076)\n                {\n                    _3082 = _252.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3082 = _3075;\n                }\n                float _3083;\n                if (_3082)\n                {\n                    _3083 = _252.fa_fog_b.y;\n                }\n                else\n                {\n                    _3083 = _252.fa_fog_b.y * exp(-fast::min(_252.fa_fog_b.w * _3067, 80.0));\n                }\n                bool _3110;\n                if (_3076)\n                {\n                    _3110 = _252.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3110 = _3075;\n                }\n                float _3111;\n                if (_3110)\n                {\n                    _3111 = _252.fa_fog_b.y * _3067;\n                }\n                else\n                {\n                    _3111 = (_252.fa_fog_b.y * (1.0 - exp(-fast::min(_252.fa_fog_b.w * _3067, 80.0)))) / _252.fa_fog_b.w;\n                }\n                bool _3136 = _3072 <= 0.0;\n                bool _3143;\n                if (!_3136)\n                {\n                    _3143 = _252.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3143 = _3136;\n                }\n                float _3144;\n                if (_3143)\n                {\n                    _3144 = _252.fa_fog_b.y * _3072;\n                }\n                else\n                {\n                    _3144 = (_252.fa_fog_b.y * (1.0 - exp(-fast::min(_252.fa_fog_b.w * _3072, 80.0)))) / _252.fa_fog_b.w;\n                }\n                float _3171;\n                if (abs(_3062) < 0.001000000047497451305389404296875)\n                {\n                    _3171 = _3083;\n                }\n                else\n                {\n                    _3171 = (_3144 - _3111) / _3062;\n                }\n                tau += (_3012 * fast::max(_3171, 0.0));\n            }\n            result = mix(result, _252.fa_fog.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_user_main(thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _252, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1226, texture2d<float> fa_full_shadow_tex, thread float3& v_normal, constant fa_material& _3216, thread float3& v_pos, thread float4& v_shadow, thread float4& fa_frag_color)\n{\n    float3 _3209 = fast::normalize(v_normal);\n    float3 lit = _252.fa_ambient.xyz * _3216.base.xyz;\n    for (int i = 0; i < fa_light_count(_252); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3209;\n        float4 param_3 = v_shadow;\n        LightSample _3241 = fa_light(param, param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _252, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1226, fa_full_shadow_tex);\n        lit += ((_3216.base.xyz * _3241.color) * fast::max(dot(_3209, _3241.direction), 0.0));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _3264 = fa_apply_fog(param_4, param_5, _252);\n    fa_frag_color = float4(_3264, 1.0);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _252 [[buffer(1)]], constant fa_material& _3216 [[buffer(5)]], constant fa_shadows& _1226 [[buffer(7)]], texture2d<float> fa_full_shadow_tex [[texture(0)]], texture2d<float> fa_full_light_tex [[texture(1)]], texture2d<float> fa_full_light_atlas [[texture(2)]], sampler fa_full_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    fa_user_main(fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _252, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1226, fa_full_shadow_tex, in.v_normal, _3216, in.v_pos, in.v_shadow, out.fa_frag_color);\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_177",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_252",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1226",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3216",
            "msl_buffer_n": 5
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
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_full_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_full_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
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
            "sampler_slot": 1
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_light_atlas_fa_env_smp",
            "view_name": "fa_full_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_full_shadow_tex_fa_full_shadow_smp",
            "view_name": "fa_full_shadow_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      }
    },
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 v_pos [[user(locn0)]];\n    float3 v_normal [[user(locn1)]];\n    float4 v_shadow [[user(locn2)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _70 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_70 >> 16) & 255), float((_70 >> 8) & 255), float(_70 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _120 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _120) & 65535u);\n    return float((weights[i >> 1] >> _120) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _155)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_155.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _171 = int(_155.fa_skin_layout.x);\n    if (_171 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _189 = as_type<float>(weights[i]);\n            int _203 = base + ((int(joints[i]) + ((_189 < 0.0) ? 256 : 0)) * 3);\n            float _206 = abs(_189);\n            int param = _203;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _206);\n            int param_1 = _203 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _206);\n            int param_2 = _203 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _206);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _171)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _258 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_258 == 0.0)\n            {\n                break;\n            }\n            int _269 = base + (param_6 * 3);\n            total += _258;\n            int param_7 = _269;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _258);\n            int param_8 = _269 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _258);\n            int param_9 = _269 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _258);\n        }\n        if ((_171 < 8) && (total > 0.0))\n        {\n            float4 _307 = float4(total);\n            r0 /= _307;\n            r1 /= _307;\n            r2 /= _307;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_world_position(thread const float3& p, thread float4x4& fa_model)\n{\n    return (fa_model * float4(p, 1.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_world_direction(thread const float3& n, thread float4x4& fa_model)\n{\n    float3 _407 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return fast::normalize((((_407 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _407) < 0.0) ? (-1.0) : 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_shadow_coord(thread const float3& world)\n{\n    return float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_user_main(thread float4x4& fa_model, thread float3& fa_position, thread float3& v_pos, thread float3& v_normal, thread float3& fa_normal, thread float4& v_shadow, thread float4& gl_Position, constant fa_mesh_vs_params& _469)\n{\n    float3 param = fa_position;\n    float3 _449 = fa_world_position(param, fa_model);\n    v_pos = _449;\n    float3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1, fa_model);\n    float3 param_2 = _449;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = _469.fa_view_proj * float4(_449, 1.0);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _469 [[buffer(0)]], constant fa_skin& _155 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _540 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _155);\n    float4x4 fa_model = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _540;\n    fa_user_main(fa_model, in.fa_position, out.v_pos, out.v_normal, in.fa_normal, out.v_shadow, out.gl_Position, _469);\n    return out;\n}\n\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main0"
        },
        "fragment_func": {
          "entry_point": "main0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_155",
            "msl_buffer_n": 3
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_469",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_252",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1226",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3216",
            "msl_buffer_n": 5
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
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_full_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_full_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "vertex",
              "name": "fa_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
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
            "sampler_slot": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_light_tex_fa_full_shadow_smp",
            "view_name": "fa_full_light_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_full_light_atlas_fa_env_smp",
            "view_name": "fa_full_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_full_shadow_tex_fa_full_shadow_smp",
            "view_name": "fa_full_shadow_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      },
      "fsFrom": "mesh"
    }
  }
}
