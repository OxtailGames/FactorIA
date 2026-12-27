{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "99a5abcaf84ff015cb295f1d99c493177264df5a6e599849ac94531a9a5e55f2",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float4 base;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 v_pos [[user(locn0)]];\n    float3 v_normal [[user(locn1)]];\n    float4 v_shadow [[user(locn2)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(constant fa_mesh_fs_params& _344)\n{\n    return min(int(_344.fa_counts.x), 32);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _344)\n{\n    return li * ((_344.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp)\n{\n    return fa_full_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    return fa_full_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_full_light_atlas.get_width(), fa_full_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _506 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _519 = (c - (ru * hx)) - p;\n        float3 _525 = ru * (2.0 * hx);\n        float _531 = fast::max(dot(_525, _525), 9.9999999392252902907785028219223e-09);\n        float _535 = dot(_519, _525);\n        float t = fast::clamp((-_535) / _531, 0.0, 1.0);\n        if (_506)\n        {\n            float _550 = dot(r, _525);\n            float _556 = _531 - (_550 * _550);\n            if (abs(_556) > (9.9999997473787516355514526367188e-06 * _531))\n            {\n                t = fast::clamp(((dot(r, _519) * _550) - _535) / _556, 0.0, 1.0);\n            }\n        }\n        return (p + _519) + (_525 * t);\n    }\n    float3 q = p;\n    float _588 = dot(r, axis);\n    bool _596;\n    if (_506)\n    {\n        _596 = abs(_588) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _596 = _506;\n    }\n    if (_596)\n    {\n        float _606 = dot(c - p, axis) / _588;\n        if (_606 > 0.0)\n        {\n            q = p + (r * _606);\n        }\n    }\n    float3 _619 = q - c;\n    float2 xy = float2(dot(_619, ru), dot(_619, uu));\n    if (shape > 0.5)\n    {\n        float _634 = length(xy);\n        if (_634 > hx)\n        {\n            xy *= (hx / _634);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _211 = abs(d);\n    float _215 = _211.x;\n    float _218 = _211.y;\n    bool _219 = _215 >= _218;\n    bool _228;\n    if (_219)\n    {\n        _228 = _215 >= _211.z;\n    }\n    else\n    {\n        _228 = _219;\n    }\n    int _229;\n    if (_228)\n    {\n        _229 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _244;\n        if (_218 >= _211.z)\n        {\n            _244 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _244 = (d.z > 0.0) ? 4 : 5;\n        }\n        _229 = _244;\n    }\n    return _229;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float _424 = dot(d, right);\n    float _428 = dot(d, up);\n    float _439;\n    if (((_424 * _424) + (_428 * _428)) > 1.0000000133514319600180897396058e-10)\n    {\n        _439 = precise::atan2(_428, _424) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _439 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_439 - floor(_439)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _344, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _672 = fa_light_base(param, _344);\n    bool _676 = _344.fa_ambient.w > 4.5;\n    int param_1 = _672;\n    float4 _680 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _672 + 1;\n    float4 _685 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float _688 = _685.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _700 = _676 && (_688 > 2.5);\n    fa_light_is_area = _700;\n    bool _702 = _688 < 0.5;\n    float3 l;\n    if (_702)\n    {\n        l = fast::normalize(_680.xyz);\n        if (_676)\n        {\n            int param_3 = _672 + 6;\n            float4 _717 = fa_light_texel(param_3, fa_full_light_tex, fa_full_shadow_smp);\n            if (_717.z > 0.5)\n            {\n                int param_4 = _672 + 4;\n                float4 _727 = fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp);\n                int param_5 = _672 + 5;\n                float4 _732 = fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp);\n                float2 param_6 = _717.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _727.xyz) * _727.w, (-dot(world_pos, _732.xyz)) * _732.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _762 = _680.xyz;\n        float3 _764 = _762 - world_pos;\n        float3 to_light = _764;\n        float _767 = length(_764);\n        float reach = _767;\n        bool front = true;\n        if (_700)\n        {\n            int param_8 = _672 + 7;\n            reach = fast::max(_767 - fa_light_texel(param_8, fa_full_light_tex, fa_full_shadow_smp).w, 0.0);\n            int param_9 = _672 + 4;\n            float4 _791 = fa_light_texel(param_9, fa_full_light_tex, fa_full_shadow_smp);\n            int param_10 = _672 + 5;\n            float4 _796 = fa_light_texel(param_10, fa_full_light_tex, fa_full_shadow_smp);\n            int param_11 = _672 + 6;\n            float4 _801 = fa_light_texel(param_11, fa_full_light_tex, fa_full_shadow_smp);\n            float _802 = _801.w;\n            int param_12 = _672 + 2;\n            float3 _809 = fast::normalize(fa_light_texel(param_12, fa_full_light_tex, fa_full_shadow_smp).xyz);\n            bool _811 = _802 > 1.5;\n            bool _819;\n            if (!_811)\n            {\n                _819 = dot(_809, to_light) < 0.0;\n            }\n            else\n            {\n                _819 = _811;\n            }\n            front = _819;\n            float3 r = float3(0.0);\n            float3 _828 = _344.fa_camera_pos.xyz - world_pos;\n            bool _832 = dot(n, n) > 0.5;\n            bool _840;\n            if (_832)\n            {\n                _840 = dot(_828, _828) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _840 = _832;\n            }\n            if (_840)\n            {\n                r = reflect(-fast::normalize(_828), fast::normalize(n));\n            }\n            float3 param_13 = _762;\n            float3 param_14 = _809;\n            float3 param_15 = _791.xyz;\n            float3 param_16 = _796.xyz;\n            float param_17 = _791.w;\n            float param_18 = _796.w;\n            float param_19 = _802;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _876 = length(to_light);\n        dist = _876;\n        l = to_light / float3(fast::max(_876, 9.9999997473787516355514526367188e-05));\n        float _890 = reach / fast::max(_680.w, 0.001000000047497451305389404296875);\n        float _896 = fast::clamp(1.0 - (_890 * _890), 0.0, 1.0);\n        float _898;\n        if (front)\n        {\n            _898 = _896 * _896;\n        }\n        else\n        {\n            _898 = 0.0;\n        }\n        atten = _898;\n        bool _909 = _688 < 2.5;\n        if ((_688 > 1.5) && _909)\n        {\n            int param_22 = _672 + 2;\n            float4 _917 = fa_light_texel(param_22, fa_full_light_tex, fa_full_shadow_smp);\n            float _927 = _917.w;\n            int param_23 = _672 + 3;\n            float4 _932 = fa_light_texel(param_23, fa_full_light_tex, fa_full_shadow_smp);\n            float _933 = _932.x;\n            float cos_inner = _933;\n            if (_933 > 1.5)\n            {\n                cos_inner = mix(_927, 1.0, 0.25);\n            }\n            atten *= smoothstep(_927, cos_inner, dot(-l, fast::normalize(_917.xyz)));\n        }\n        if (_676 && (_688 < 1.5))\n        {\n            int param_24 = _672 + 6;\n            float4 _957 = fa_light_texel(param_24, fa_full_light_tex, fa_full_shadow_smp);\n            if (_957.z > 0.5)\n            {\n                float3 _965 = -to_light;\n                int param_25 = _672 + 4;\n                int param_26 = _672 + 5;\n                float3 _979 = fa_light_texel(param_25, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _983 = fa_light_texel(param_26, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _992 = float3(dot(_965, _979), dot(_965, _983), dot(_965, cross(_979, _983)));\n                float3 param_27 = _992;\n                int _996 = fa_cube_face(param_27);\n                int param_28 = _996;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1023 = float2(dot(_992, cross(param_29, param_30)), dot(_992, param_30)) / float2(fast::max(dot(_992, param_29), 9.9999997473787516355514526367188e-05));\n                int _1027 = _996 / 3;\n                float2 param_31 = _957.xy + (float2(float(_996 - (_1027 * 3)), float(_1027)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1023.x), 0.5 - (0.5 * _1023.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_full_light_atlas, fa_env_smp);\n            }\n            int param_33 = _672 + 7;\n            float4 _1057 = fa_light_texel(param_33, fa_full_light_tex, fa_full_shadow_smp);\n            if (_1057.z > 0.5)\n            {\n                int param_34 = _672 + 2;\n                int param_35 = _672 + 4;\n                int param_36 = _672 + 5;\n                float2 param_37 = _1057.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_full_light_tex, fa_full_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_676 && _909)\n            {\n                int param_42 = _672 + 6;\n                float4 _1104 = fa_light_texel(param_42, fa_full_light_tex, fa_full_shadow_smp);\n                int param_43 = _672 + 7;\n                float4 _1109 = fa_light_texel(param_43, fa_full_light_tex, fa_full_shadow_smp);\n                bool _1112 = _1104.z > 0.5;\n                bool _1119;\n                if (!_1112)\n                {\n                    _1119 = _1109.z > 0.5;\n                }\n                else\n                {\n                    _1119 = _1112;\n                }\n                if (_1119)\n                {\n                    int param_44 = _672 + 2;\n                    float4 _1126 = fa_light_texel(param_44, fa_full_light_tex, fa_full_shadow_smp);\n                    float3 _1130 = fast::normalize(_1126.xyz);\n                    int param_45 = _672 + 4;\n                    float4 _1135 = fa_light_texel(param_45, fa_full_light_tex, fa_full_shadow_smp);\n                    int param_46 = _672 + 5;\n                    float4 _1140 = fa_light_texel(param_46, fa_full_light_tex, fa_full_shadow_smp);\n                    if (_1112)\n                    {\n                        float3 _1148 = -to_light;\n                        float _1155 = _1126.w;\n                        float _1171 = 0.5 / fast::max(dot(_1148, _1130) * (sqrt(fast::max(1.0 - (_1155 * _1155), 0.0)) / fast::max(_1155, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1104.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1148, _1135.xyz) * _1171), 0.5 - (dot(_1148, _1140.xyz) * _1171));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_full_light_atlas, fa_env_smp);\n                    }\n                    if (_1109.z > 0.5)\n                    {\n                        float2 param_49 = _1109.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1130;\n                        float3 param_52 = _1135.xyz;\n                        float3 param_53 = _1140.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_full_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _3979 = _685.xyz * atten;\n    if (_676)\n    {\n        _3979 *= fa_light_tint;\n    }\n    int _1240;\n    if (_702)\n    {\n        _1240 = 0;\n    }\n    else\n    {\n        _1240 = ((_688 > 1.5) && (_688 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _3979, atten, 1.0, dist, _1240 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _1318)\n{\n    float _1306;\n    if (i == 0)\n    {\n        _1306 = _1318.fa_shadow_split.x;\n    }\n    else\n    {\n        float _1324;\n        if (i == 1)\n        {\n            _1324 = _1318.fa_shadow_split.y;\n        }\n        else\n        {\n            float _1332;\n            if (i == 2)\n            {\n                _1332 = _1318.fa_shadow_split.z;\n            }\n            else\n            {\n                _1332 = _1318.fa_shadow_split.w;\n            }\n            _1324 = _1332;\n        }\n        _1306 = _1324;\n    }\n    return _1306;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1318)\n{\n    int param = (int(_1318.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1318)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _1779 = fa_vsm_texel(param, fa_full_light_tex, fa_full_shadow_smp, _1318);\n    int _1782 = entry & 3;\n    float _1785;\n    if (_1782 == 0)\n    {\n        _1785 = _1779.x;\n    }\n    else\n    {\n        float _1793;\n        if (_1782 == 1)\n        {\n            _1793 = _1779.y;\n        }\n        else\n        {\n            float _1801;\n            if (_1782 == 2)\n            {\n                _1801 = _1779.z;\n            }\n            else\n            {\n                _1801 = _1779.w;\n            }\n            _1793 = _1801;\n        }\n        _1785 = _1793;\n    }\n    return _1785;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _1318)\n{\n    float _1828 = 0.125 * exp2(float(level0));\n    float _1834 = exp2(float(got - level0));\n    float _1857 = _1828 * _1834;\n    return float4(_1318.fa_vsm_win[got].xy + (floor((page + floor(((_1318.fa_vsm_win[level0].xy - _1318.fa_vsm_win[got].xy) / float2(_1828)) + float2(0.5))) / float2(_1834)) * _1857), _1857, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1318)\n{\n    float _1876 = 0.125 * exp2(float(level0));\n    float2 _1885 = floor((at - _1318.fa_vsm_win[level0].xy) / float2(_1876));\n    float _1887 = _1885.x;\n    bool _1888 = _1887 < 0.0;\n    bool _1895;\n    if (!_1888)\n    {\n        _1895 = _1885.y < 0.0;\n    }\n    else\n    {\n        _1895 = _1888;\n    }\n    bool _1902;\n    if (!_1895)\n    {\n        _1902 = _1887 >= 64.0;\n    }\n    else\n    {\n        _1902 = _1895;\n    }\n    bool _1909;\n    if (!_1902)\n    {\n        _1909 = _1885.y >= 64.0;\n    }\n    else\n    {\n        _1909 = _1902;\n    }\n    if (_1909)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _1926 = (int2(_1318.fa_vsm_win[level0].zw + float2(0.5)) + int2(_1885)) & int2(63);\n    int param = level0;\n    int param_1 = (_1926.y * 64) + _1926.x;\n    float _1938 = fa_vsm_entry(param, param_1, fa_full_light_tex, fa_full_shadow_smp, _1318);\n    if (_1938 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _1952 = (int(_1938 + 0.5) >> 14) & 15;\n    if (_1952 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _1952;\n        float2 param_4 = _1885;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _1318).xyz, _1938);\n    }\n    return float4(_1318.fa_vsm_win[level0].xy + (_1885 * _1876), _1876, _1938);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _1318)\n{\n    int _1989 = int(found.w + 0.5);\n    int _1997 = (_1989 & 16383) - 1;\n    int _2003 = int(_1318.fa_vsm_az.w + 0.5);\n    float _2007 = found.z * 0.0078125;\n    float _2012;\n    if (_1318.fa_shadow_bias.y > 0.0)\n    {\n        _2012 = _1318.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2012 = found.z * 0.01171875;\n    }\n    float _2025 = _2012 * b.z;\n    int _2051 = _1997 / _2003;\n    float2 _2062 = float2(float(_1997 - (_2051 * _2003)), float(_2051)) * 136.0;\n    uv = ((_2062 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _2025)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _1318.fa_vsm_atlas.xy;\n    rect = float4((_2062 + float2(0.5)) / _1318.fa_vsm_atlas.xy, (_2062 + float2(135.5)) / _1318.fa_vsm_atlas.xy);\n    float _2096 = fast::max(_1318.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _2101;\n    if (_1318.fa_shadow_bias.x > 0.0)\n    {\n        _2101 = _1318.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2101 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _2025)) - _1318.fa_vsm_ax.w) * _1318.fa_vsm_ay.w, 0.0, 1.0) - ((_2101 * (1.0 + (0.5 * b.w))) / _2096), _2007, _2096, ((_2007 * fast::min(b.w, 3.0)) * 0.5) / _2096);\n    fa_vsm_fresh = float(_1989 >> 18);\n    return (_1989 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _1318)\n{\n    float _1625 = fast::max(_1318.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _1630 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _1636 = sqrt(1.0 - (_1630 * _1630));\n    float _1644 = fast::min(_1636 / fast::max(_1630, 0.20000000298023223876953125), 4.0);\n    float _1649;\n    if (_1318.fa_shadow_bias.y > 0.0)\n    {\n        _1649 = _1318.fa_shadow_bias.y;\n    }\n    else\n    {\n        _1649 = 1.5 * _1318.fa_shadow_info[ci].x;\n    }\n    float4 _1674 = _1318.fa_shadow_mat[ci] * float4(world + (n * (_1649 * _1636)), 1.0);\n    rect = _1318.fa_shadow_rect[ci];\n    uv = _1674.xy;\n    z = float4(0.0);\n    float _1683 = _1674.x;\n    bool _1686 = _1683 < rect.x;\n    bool _1695;\n    if (!_1686)\n    {\n        _1695 = _1683 > rect.z;\n    }\n    else\n    {\n        _1695 = _1686;\n    }\n    bool _1704;\n    if (!_1695)\n    {\n        _1704 = _1674.y < rect.y;\n    }\n    else\n    {\n        _1704 = _1695;\n    }\n    bool _1713;\n    if (!_1704)\n    {\n        _1713 = _1674.y > rect.w;\n    }\n    else\n    {\n        _1713 = _1704;\n    }\n    bool _1720;\n    if (!_1713)\n    {\n        _1720 = _1674.z > 1.0;\n    }\n    else\n    {\n        _1720 = _1713;\n    }\n    if (_1720)\n    {\n        return false;\n    }\n    float _1729;\n    if (_1318.fa_shadow_bias.x > 0.0)\n    {\n        _1729 = _1318.fa_shadow_bias.x;\n    }\n    else\n    {\n        _1729 = 1.5 * _1318.fa_shadow_info[ci].x;\n    }\n    z = float4(_1674.z - ((_1729 * (1.0 + (0.5 * _1644))) / _1625), _1318.fa_shadow_info[ci].x, _1625, ((_1318.fa_shadow_info[ci].x * fast::min(_1644, 3.0)) * 0.5) / _1625);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.sample(fa_full_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1365 = fa_shadow_depth(param, param_1, fa_full_shadow_smp, fa_full_shadow_tex);\n    float _1369;\n    if (conv.x < 0.5)\n    {\n        _1369 = _1365;\n    }\n    else\n    {\n        _1369 = (conv.y * conv.z) / (conv.z - (_1365 * (conv.z - conv.y)));\n    }\n    return _1369;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _344, thread float4& gl_FragCoord)\n{\n    float _1267;\n    if (gl_FragCoord.x >= _344.fa_stereo_px.x)\n    {\n        _1267 = _344.fa_stereo_px.x;\n    }\n    else\n    {\n        _1267 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_1267, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _344, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1318, texture2d<float> fa_full_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_full_shadow_smp, fa_full_shadow_tex));\n    }\n    float _1415 = fa_shadow_noise(_344, gl_FragCoord) * 6.283185482025146484375;\n    float2 _1421 = float2(cos(_1415), sin(_1415));\n    float2 dir = _1421;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1430;\n        if (k < 0.0)\n        {\n            _1430 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1430 = k;\n        }\n        float _1454 = fast::clamp((_1430 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1473 = sqrt((float(i) + 0.5) * 0.0625) * _1454;\n            float2 param_3 = uv + (dir * (_1318.fa_shadow_bias.zw * _1473));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1487 = fa_shadow_fetch(param_3, param_4, param_5, fa_full_shadow_smp, fa_full_shadow_tex);\n            if (_1487 < (zr - (_1473 * plane)))\n            {\n                sum += _1487;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1515 = sum / cnt;\n        float _1525;\n        if (k < 0.0)\n        {\n            _1525 = (-k) / fast::max(_1515, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1525 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _1515, 0.0) * unit) * _1525) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _1421;\n    }\n    float lit = 0.0;\n    int _1560 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1560; i_1++)\n    {\n        float _1579 = sqrt((float(i_1) + 0.5) / float(_1560)) * radius;\n        float2 param_7 = uv + (dir * (_1318.fa_shadow_bias.zw * _1579));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1579 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_full_shadow_smp, fa_full_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1560);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _344, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1318, texture2d<float> fa_full_shadow_tex)\n{\n    if (_344.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3087 = int(_1318.fa_shadow_cfg.x + 0.5);\n    if (_3087 < 1)\n    {\n        return 1.0;\n    }\n    bool _3096 = _1318.fa_shadow_lcfg.y > 0.5;\n    float _3106 = dot(world - _1318.fa_shadow_eye.xyz, _1318.fa_shadow_fwd.xyz);\n    float _3109;\n    if (_3096)\n    {\n        _3109 = _1318.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3087 - 1;\n        _3109 = fa_shadow_split_at(param, _1318);\n    }\n    if (_3106 > _3109)\n    {\n        return 1.0;\n    }\n    int _3131 = int(_1318.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3096)\n    {\n        int _3148 = int(_1318.fa_vsm_sel.w + 0.5);\n        float _3163 = log2(fast::max(((_1318.fa_vsm_sel.x * _3106) + _1318.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _1318.fa_vsm_sel.z;\n        int _3168 = clamp(int(floor(_3163)), 0, _3148);\n        own = _3168;\n        if (((_1318.fa_shadow_cfg.y > 0.0) && (_3163 > 0.0)) && (_3168 < _3148))\n        {\n            t = fast::clamp((fract(_3163) - (1.0 - _1318.fa_shadow_cfg.y)) / _1318.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _3193 = (_3131 == 2) && (own < _3148);\n        wide = _3193;\n        int _3195;\n        if (_3193)\n        {\n            _3195 = min((own + 2), _3148);\n        }\n        else\n        {\n            _3195 = own;\n        }\n        m = _3195;\n        end = _3148 + 1;\n        tries = _3148 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3211 = _3087 > 1;\n        bool _3218;\n        if (_3211)\n        {\n            _3218 = _3106 > _1318.fa_shadow_split.x;\n        }\n        else\n        {\n            _3218 = _3211;\n        }\n        if (_3218)\n        {\n            m = 1;\n        }\n        bool _3222 = _3087 > 2;\n        bool _3229;\n        if (_3222)\n        {\n            _3229 = _3106 > _1318.fa_shadow_split.y;\n        }\n        else\n        {\n            _3229 = _3222;\n        }\n        if (_3229)\n        {\n            m = 2;\n        }\n        bool _3233 = _3087 > 3;\n        bool _3240;\n        if (_3233)\n        {\n            _3240 = _3106 > _1318.fa_shadow_split.z;\n        }\n        else\n        {\n            _3240 = _3233;\n        }\n        if (_3240)\n        {\n            m = 3;\n        }\n        int _3244 = min(_3087, 4);\n        end = _3244;\n        tries = _3244;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_3096)\n    {\n        pa = float4(dot(world, _1318.fa_vsm_ax.xyz), dot(world, _1318.fa_vsm_ay.xyz), dot(n, _1318.fa_vsm_ax.xyz), dot(n, _1318.fa_vsm_ay.xyz));\n        float _3280 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _3286 = sqrt(1.0 - (_3280 * _3280));\n        pb = float4(dot(world, _1318.fa_vsm_az.xyz), dot(n, _1318.fa_vsm_az.xyz), _3286, fast::min(_3286 / fast::max(_3280, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _3379;\n    int _3450;\n    float _3478;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_3096)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3333 = fa_vsm_page_at(param_1, param_2, fa_full_light_tex, fa_full_shadow_smp, _1318);\n            float _3335 = _3333.w;\n            bool _3336 = _3335 >= 0.0;\n            has = _3336;\n            none = (_3335 > (-1.5)) && (!_3336);\n            if (_3336)\n            {\n                float4 param_3 = _3333;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3356 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _1318);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3356;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3372 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _1318);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3372;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _3379 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _3379 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _3131;\n            float param_25 = _1318.fa_shadow_cfg.w;\n            float param_26 = _3379;\n            float _3421 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _344, fa_full_shadow_smp, gl_FragCoord, _1318, fa_full_shadow_tex);\n            v = _3421;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _3450 = end;\n            }\n            else\n            {\n                _3450 = m + 1;\n            }\n            m = _3450;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3096)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_1318.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _3478 = fa_shadow_split_at(param_27, _1318);\n                }\n                else\n                {\n                    _3478 = _1318.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _3497 = _1318.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _1318) - _3478, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_3106 - (fa_shadow_split_at(param_29, _1318) - _3497)) / _3497, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3096)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3096)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _3546 = fast::max(_1318.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _1318.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_3106 - (_1318.fa_shadow_split.x - _3546)) / _3546, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _3567;\n        if ((found + 1) < _3087)\n        {\n            _3567 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3567 = 1.0;\n        }\n        s = mix(s, _3567, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow(thread const float4& coord, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _344, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1318, texture2d<float> fa_full_shadow_tex)\n{\n    float3 param = coord.xyz / float3(coord.w);\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _3595 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _344, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1318, fa_full_shadow_tex);\n    return _3595;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1318)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _2161 = int(face.y + 0.5);\n    int _2172 = 32 >> _2161;\n    int _2175 = 32 >> ((want < _2161) ? _2161 : want);\n    int n = _2175;\n    float2 _2187 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _2199 = int2(fast::clamp(floor(_2187 * float(_2175)), float2(0.0), float2(float(_2175 - 1))));\n    int2 page = _2199;\n    int _2217 = (((((_2172 * _2172) - (_2175 * _2175)) * 4) / 3) + (_2199.y * _2175)) + _2199.x;\n    int param = int(face.x + 0.5) + (_2217 >> 2);\n    float4 _2227 = fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n    int _2230 = _2217 & 3;\n    float _2234;\n    if (_2230 == 0)\n    {\n        _2234 = _2227.x;\n    }\n    else\n    {\n        float _2242;\n        if (_2230 == 1)\n        {\n            _2242 = _2227.y;\n        }\n        else\n        {\n            float _2250;\n            if (_2230 == 2)\n            {\n                _2250 = _2227.z;\n            }\n            else\n            {\n                _2250 = _2227.w;\n            }\n            _2242 = _2250;\n        }\n        _2234 = _2242;\n    }\n    if (_2234 < 0.5)\n    {\n        return -1;\n    }\n    int _2269 = int(_2234 + 0.5);\n    int _2273 = (_2269 >> 14) & 15;\n    int _2275 = 32 >> _2273;\n    n = _2275;\n    float _2278 = float(_2275);\n    page = int2(fast::clamp(floor(_2187 * _2278), float2(0.0), float2(float(_2275 - 1))));\n    int _2290 = (_2269 & 16383) - 1;\n    int _2295 = int(_1318.fa_vsm_az.w + 0.5);\n    float _2306 = ((2.0 * face.z) * q.z) / (_2278 * 128.0);\n    float _2311;\n    if (biases.y > 0.0)\n    {\n        _2311 = biases.y;\n    }\n    else\n    {\n        _2311 = 1.5 * _2306;\n    }\n    float3 _2325 = q + (dq * _2311);\n    float _2333 = _2325.z;\n    int _2353 = _2290 / _2295;\n    float2 _2363 = float2(float(_2290 - (_2353 * _2295)), float(_2353)) * 136.0;\n    uv = ((_2363 + float2(4.0)) + fast::clamp(((((_2325.xy / float2((2.0 * face.z) * fast::max(_2333, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _1318.fa_vsm_atlas.xy;\n    rect = float4((_2363 + float2(0.5)) / _1318.fa_vsm_atlas.xy, (_2363 + float2(135.5)) / _1318.fa_vsm_atlas.xy);\n    float _2393;\n    if (biases.x > 0.0)\n    {\n        _2393 = biases.x;\n    }\n    else\n    {\n        _2393 = 1.5 * _2306;\n    }\n    z = float4(_2333 - (_2393 * (1.0 + (0.5 * biases.z))), _2306, (_2306 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_2269 >> 18);\n    return _2273;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _344, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1318, texture2d<float> fa_full_shadow_tex)\n{\n    bool _2427 = _344.fa_pbr.z < 0.5;\n    bool _2434;\n    if (!_2427)\n    {\n        _2434 = _1318.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2434 = _2427;\n    }\n    if (_2434)\n    {\n        return 1.0;\n    }\n    int param = (int(_1318.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2447 = fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n    float _2448 = _2447.x;\n    if (_2448 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2457 = int(_2448 + 0.5);\n    int param_1 = _2457;\n    float4 _2461 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _2457 + 1;\n    float4 _2466 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float fade = 1.0;\n    float _2469 = _2461.y;\n    if (_2469 > 0.0)\n    {\n        float _2486 = 1.0 - smoothstep(0.75 * _2469, _2469, length(world - _1318.fa_shadow_eye.xyz));\n        fade = _2486;\n        if (_2486 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _2494 = _2461.x;\n    bool _2495 = _2494 > 2.5;\n    int face = 0;\n    bool _2499 = _2494 > 3.5;\n    bool _2511;\n    if (!_2499)\n    {\n        bool _2504 = !_2495;\n        bool _2510;\n        if (_2504)\n        {\n            _2510 = _2494 > 1.5;\n        }\n        else\n        {\n            _2510 = _2504;\n        }\n        _2511 = _2510;\n    }\n    else\n    {\n        _2511 = _2499;\n    }\n    if (_2511)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2525 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2531 = sqrt(1.0 - (_2525 * _2525));\n    int _2536 = int(_2461.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2495)\n    {\n        int param_4 = _2457 + 2;\n        float4 _2555 = fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp);\n        int param_5 = (_2457 + 3) + face;\n        float4 _2562 = fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp);\n        if (_2562.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _2573 = world - lpos;\n        float3 axis;\n        if (_2499)\n        {\n            int param_6 = face;\n            float3 param_7 = _2573;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2531;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2457 + 4;\n            float3 _2603 = fa_light_texel(param_12, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            int param_13 = _2457 + 5;\n            float3 _2609 = fa_light_texel(param_13, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            int param_14 = _2457 + 6;\n            float3 _2615 = fa_light_texel(param_14, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            q = float3(dot(_2573, _2603), dot(_2573, _2609), dot(_2573, _2615));\n            float3 _2635 = float3(dot(n, _2603), dot(n, _2609), dot(n, _2615));\n            axis = _2635;\n            dq = _2635 * _2531;\n        }\n        planes = _2555.xy;\n        bool _2645 = q.z < _2555.x;\n        bool _2654;\n        if (!_2645)\n        {\n            _2654 = q.z > planes.y;\n        }\n        else\n        {\n            _2654 = _2645;\n        }\n        bool _2667;\n        if (!_2654)\n        {\n            _2667 = abs(q.x) > (_2555.w * q.z);\n        }\n        else\n        {\n            _2667 = _2654;\n        }\n        bool _2680;\n        if (!_2667)\n        {\n            _2680 = abs(q.y) > (_2555.w * q.z);\n        }\n        else\n        {\n            _2680 = _2667;\n        }\n        if (_2680)\n        {\n            return 1.0;\n        }\n        float _2687 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_2466.xy, fast::min(sqrt(1.0 - (_2687 * _2687)) / fast::max(abs(dot(n, _2573)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_2562.xy, _2555.w, 0.0);\n        int _2761 = clamp(int(floor(log2(fast::max(fast::max((_1318.fa_vsm_sel.x * dot(world - _1318.fa_shadow_eye.xyz, _1318.fa_shadow_fwd.xyz)) + _1318.fa_vsm_sel.y, 0.0) / fast::max(_2555.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _2466.z)), int(_2562.z + 0.5), 5);\n        own = _2761;\n        bool _2766 = (_2536 == 2) && (_2761 < 5);\n        wide = _2766;\n        tries = _2766 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _2775 = (_2457 + 2) + (face * 6);\n        int param_15 = _2775;\n        int param_16 = _2775 + 1;\n        int param_17 = _2775 + 3;\n        float4 _2789 = fa_light_texel(param_17, fa_full_light_tex, fa_full_shadow_smp);\n        int param_18 = _2775 + 4;\n        rect = fa_light_texel(param_18, fa_full_light_tex, fa_full_shadow_smp);\n        int param_19 = _2775 + 5;\n        float4 _2798 = fa_light_texel(param_19, fa_full_light_tex, fa_full_shadow_smp);\n        float _2810 = _2798.x * fast::max(dot(_2789, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _2827 = fast::clamp(dot(n, _2789.xyz), -1.0, 1.0);\n        float _2846 = fast::min(sqrt(1.0 - (_2827 * _2827)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2789, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _2849 = _2466.y;\n        float _2851;\n        if (_2849 > 0.0)\n        {\n            _2851 = _2849;\n        }\n        else\n        {\n            _2851 = 1.5 * _2810;\n        }\n        float4 _2871 = float4(world + (n * (_2851 * _2531)), 1.0);\n        float _2875 = dot(_2789, _2871);\n        if (_2875 < _2798.y)\n        {\n            return 1.0;\n        }\n        float2 _2892 = float2(dot(fa_light_texel(param_15, fa_full_light_tex, fa_full_shadow_smp), _2871), dot(fa_light_texel(param_16, fa_full_light_tex, fa_full_shadow_smp), _2871)) / float2(_2875);\n        uv = _2892;\n        bool _2897 = _2892.x < rect.x;\n        bool _2906;\n        if (!_2897)\n        {\n            _2906 = uv.x > rect.z;\n        }\n        else\n        {\n            _2906 = _2897;\n        }\n        bool _2915;\n        if (!_2906)\n        {\n            _2915 = uv.y < rect.y;\n        }\n        else\n        {\n            _2915 = _2906;\n        }\n        bool _2924;\n        if (!_2915)\n        {\n            _2924 = uv.y > rect.w;\n        }\n        else\n        {\n            _2924 = _2915;\n        }\n        if (_2924)\n        {\n            return 1.0;\n        }\n        float _2930 = _2466.x;\n        float _2932;\n        if (_2930 > 0.0)\n        {\n            _2932 = _2930;\n        }\n        else\n        {\n            _2932 = 1.5 * _2810;\n        }\n        z = float4(_2875 - (_2932 * (1.0 + (0.5 * _2846))), _2810, (_2810 * fast::min(_2846, 3.0)) * 0.5, 0.0);\n        planes = _2798.yz;\n    }\n    float s = -1.0;\n    int _2972;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _3004;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2495)\n        {\n            if (wide)\n            {\n                _2972 = min((own + 2), 5);\n            }\n            else\n            {\n                _2972 = own;\n            }\n            int param_20 = _2972;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _2993 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_full_light_tex, fa_full_shadow_smp, _1318);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _2993;\n            if (_2993 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3004 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _3004 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _2536;\n        float param_37 = _2461.w;\n        float param_38 = _3004;\n        float _3047 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _344, fa_full_shadow_smp, gl_FragCoord, _1318, fa_full_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_3047 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _3047;\n        if (_2495)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _3067;\n    if (s < 0.0)\n    {\n        _3067 = 1.0;\n    }\n    else\n    {\n        _3067 = mix(1.0, s, fade);\n    }\n    return _3067;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float4& coord, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _344, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1318, texture2d<float> fa_full_shadow_tex)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _3611 = fa_light_sample_n(param, param_1, param_2, _344, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _3992 = _3611.color;\n    float _3994 = _3611.shadow;\n    if ((_3611.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _3611.direction;\n        float _3627 = fa_shadow(param_3, param_4, param_5, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _344, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1318, fa_full_shadow_tex);\n        _3994 = _3627;\n        _3992 *= _3627;\n    }\n    else\n    {\n        bool _3638 = _3611.type != 0;\n        bool _3644;\n        if (_3638)\n        {\n            _3644 = _3611.attenuation > 0.0;\n        }\n        else\n        {\n            _3644 = _3638;\n        }\n        if (_3644)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6, _344);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _3611.direction;\n            float _3663 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _344, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1318, fa_full_shadow_tex);\n            _3994 = _3663;\n            _3992 *= _3663;\n        }\n    }\n    return LightSample{ _3611.direction, _3992, _3611.attenuation, _3994, _3611._distance, _3611.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_apply_fog(thread float3& result, thread const float3& world_pos, constant fa_mesh_fs_params& _344)\n{\n    bool _3676 = _344.fa_fog.w > 0.0;\n    bool _3683;\n    if (!_3676)\n    {\n        _3683 = _344.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _3683 = _3676;\n    }\n    if (_3683)\n    {\n        float3 _3691 = world_pos - _344.fa_camera_pos.xyz;\n        float _3697 = dot(_3691, _344.fa_fog_c.xyz);\n        bool _3701 = _344.fa_fog_c.w > 0.5;\n        float _3702;\n        if (_3701)\n        {\n            _3702 = _3697;\n        }\n        else\n        {\n            _3702 = length(_3691);\n        }\n        float _3714 = _3702 - _344.fa_fog_b.x;\n        if (_3714 > 0.0)\n        {\n            float _3723 = _344.fa_fog.w * _3714;\n            float tau = _3723 * _3723;\n            if (_344.fa_fog_b.y > 0.0)\n            {\n                float _3739;\n                if (_3701)\n                {\n                    _3739 = world_pos.y - (_344.fa_fog_c.y * _3697);\n                }\n                else\n                {\n                    _3739 = _344.fa_camera_pos.y;\n                }\n                float _3760 = mix(_3739, world_pos.y, fast::clamp(_344.fa_fog_b.x / _3702, 0.0, 1.0));\n                float _3764 = world_pos.y - _3760;\n                float _3769 = _3760 - _344.fa_fog_b.z;\n                float _3774 = world_pos.y - _344.fa_fog_b.z;\n                bool _3777 = _3769 <= 0.0;\n                bool _3778 = !_3777;\n                bool _3784;\n                if (_3778)\n                {\n                    _3784 = _344.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3784 = _3777;\n                }\n                float _3785;\n                if (_3784)\n                {\n                    _3785 = _344.fa_fog_b.y;\n                }\n                else\n                {\n                    _3785 = _344.fa_fog_b.y * exp(-fast::min(_344.fa_fog_b.w * _3769, 80.0));\n                }\n                bool _3812;\n                if (_3778)\n                {\n                    _3812 = _344.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3812 = _3777;\n                }\n                float _3813;\n                if (_3812)\n                {\n                    _3813 = _344.fa_fog_b.y * _3769;\n                }\n                else\n                {\n                    _3813 = (_344.fa_fog_b.y * (1.0 - exp(-fast::min(_344.fa_fog_b.w * _3769, 80.0)))) / _344.fa_fog_b.w;\n                }\n                bool _3838 = _3774 <= 0.0;\n                bool _3845;\n                if (!_3838)\n                {\n                    _3845 = _344.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3845 = _3838;\n                }\n                float _3846;\n                if (_3845)\n                {\n                    _3846 = _344.fa_fog_b.y * _3774;\n                }\n                else\n                {\n                    _3846 = (_344.fa_fog_b.y * (1.0 - exp(-fast::min(_344.fa_fog_b.w * _3774, 80.0)))) / _344.fa_fog_b.w;\n                }\n                float _3873;\n                if (abs(_3764) < 0.001000000047497451305389404296875)\n                {\n                    _3873 = _3785;\n                }\n                else\n                {\n                    _3873 = (_3846 - _3813) / _3764;\n                }\n                tau += (_3714 * fast::max(_3873, 0.0));\n            }\n            result = mix(result, _344.fa_fog.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_user_main(thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _344, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1318, texture2d<float> fa_full_shadow_tex, thread float3& v_normal, constant fa_material& _3918, thread float3& v_pos, thread float4& v_shadow, thread float4& fa_frag_color)\n{\n    float3 _3911 = fast::normalize(v_normal);\n    float3 lit = _344.fa_ambient.xyz * _3918.base.xyz;\n    for (int i = 0; i < fa_light_count(_344); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3911;\n        float4 param_3 = v_shadow;\n        LightSample _3943 = fa_light(param, param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _344, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1318, fa_full_shadow_tex);\n        lit += ((_3918.base.xyz * _3943.color) * fast::max(dot(_3911, _3943.direction), 0.0));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _3966 = fa_apply_fog(param_4, param_5, _344);\n    fa_frag_color = float4(_3966, 1.0);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _344 [[buffer(1)]], constant fa_material& _3918 [[buffer(5)]], constant fa_shadows& _1318 [[buffer(7)]], texture2d<float> fa_full_shadow_tex [[texture(0)]], texture2d<float> fa_full_light_tex [[texture(1)]], texture2d<float> fa_full_light_atlas [[texture(2)]], sampler fa_full_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    fa_user_main(fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _344, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1318, fa_full_shadow_tex, in.v_normal, _3918, in.v_pos, in.v_shadow, out.fa_frag_color);\n    return out;\n}\n\n",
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
            "inst_name": "_344",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1318",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3918",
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
            "inst_name": "_344",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1318",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3918",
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
