{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7409a7a44a19444c72eae37b014840233d29666d160a955fd5eefc798b7eb99b",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float4 base;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 v_pos [[user(locn0)]];\n    float3 v_normal [[user(locn1)]];\n    float4 v_shadow [[user(locn2)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(constant fa_mesh_fs_params& _343)\n{\n    return min(int(_343.fa_counts.x), 32);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _343)\n{\n    return li * ((_343.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp)\n{\n    return fa_full_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    return fa_full_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_full_light_atlas.get_width(), fa_full_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _505 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _518 = (c - (ru * hx)) - p;\n        float3 _524 = ru * (2.0 * hx);\n        float _530 = fast::max(dot(_524, _524), 9.9999999392252902907785028219223e-09);\n        float _534 = dot(_518, _524);\n        float t = fast::clamp((-_534) / _530, 0.0, 1.0);\n        if (_505)\n        {\n            float _549 = dot(r, _524);\n            float _555 = _530 - (_549 * _549);\n            if (abs(_555) > (9.9999997473787516355514526367188e-06 * _530))\n            {\n                t = fast::clamp(((dot(r, _518) * _549) - _534) / _555, 0.0, 1.0);\n            }\n        }\n        return (p + _518) + (_524 * t);\n    }\n    float3 q = p;\n    float _587 = dot(r, axis);\n    bool _595;\n    if (_505)\n    {\n        _595 = abs(_587) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _595 = _505;\n    }\n    if (_595)\n    {\n        float _605 = dot(c - p, axis) / _587;\n        if (_605 > 0.0)\n        {\n            q = p + (r * _605);\n        }\n    }\n    float3 _618 = q - c;\n    float2 xy = float2(dot(_618, ru), dot(_618, uu));\n    if (shape > 0.5)\n    {\n        float _633 = length(xy);\n        if (_633 > hx)\n        {\n            xy *= (hx / _633);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _210 = abs(d);\n    float _214 = _210.x;\n    float _217 = _210.y;\n    bool _218 = _214 >= _217;\n    bool _227;\n    if (_218)\n    {\n        _227 = _214 >= _210.z;\n    }\n    else\n    {\n        _227 = _218;\n    }\n    int _228;\n    if (_227)\n    {\n        _228 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _243;\n        if (_217 >= _210.z)\n        {\n            _243 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _243 = (d.z > 0.0) ? 4 : 5;\n        }\n        _228 = _243;\n    }\n    return _228;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float _423 = dot(d, right);\n    float _427 = dot(d, up);\n    float _438;\n    if (((_423 * _423) + (_427 * _427)) > 1.0000000133514319600180897396058e-10)\n    {\n        _438 = precise::atan2(_427, _423) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _438 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_438 - floor(_438)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _343, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _671 = fa_light_base(param, _343);\n    bool _675 = _343.fa_ambient.w > 4.5;\n    int param_1 = _671;\n    float4 _679 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _671 + 1;\n    float4 _684 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float _687 = _684.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _699 = _675 && (_687 > 2.5);\n    fa_light_is_area = _699;\n    bool _701 = _687 < 0.5;\n    float3 l;\n    if (_701)\n    {\n        l = fast::normalize(_679.xyz);\n        if (_675)\n        {\n            int param_3 = _671 + 6;\n            float4 _716 = fa_light_texel(param_3, fa_full_light_tex, fa_full_shadow_smp);\n            if (_716.z > 0.5)\n            {\n                int param_4 = _671 + 4;\n                float4 _726 = fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp);\n                int param_5 = _671 + 5;\n                float4 _731 = fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp);\n                float2 param_6 = _716.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _726.xyz) * _726.w, (-dot(world_pos, _731.xyz)) * _731.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _761 = _679.xyz;\n        float3 _763 = _761 - world_pos;\n        float3 to_light = _763;\n        float _766 = length(_763);\n        float reach = _766;\n        bool front = true;\n        if (_699)\n        {\n            int param_8 = _671 + 7;\n            reach = fast::max(_766 - fa_light_texel(param_8, fa_full_light_tex, fa_full_shadow_smp).w, 0.0);\n            int param_9 = _671 + 4;\n            float4 _790 = fa_light_texel(param_9, fa_full_light_tex, fa_full_shadow_smp);\n            int param_10 = _671 + 5;\n            float4 _795 = fa_light_texel(param_10, fa_full_light_tex, fa_full_shadow_smp);\n            int param_11 = _671 + 6;\n            float4 _800 = fa_light_texel(param_11, fa_full_light_tex, fa_full_shadow_smp);\n            float _801 = _800.w;\n            int param_12 = _671 + 2;\n            float3 _808 = fast::normalize(fa_light_texel(param_12, fa_full_light_tex, fa_full_shadow_smp).xyz);\n            bool _810 = _801 > 1.5;\n            bool _818;\n            if (!_810)\n            {\n                _818 = dot(_808, to_light) < 0.0;\n            }\n            else\n            {\n                _818 = _810;\n            }\n            front = _818;\n            float3 r = float3(0.0);\n            float3 _827 = _343.fa_camera_pos.xyz - world_pos;\n            bool _831 = dot(n, n) > 0.5;\n            bool _839;\n            if (_831)\n            {\n                _839 = dot(_827, _827) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _839 = _831;\n            }\n            if (_839)\n            {\n                r = reflect(-fast::normalize(_827), fast::normalize(n));\n            }\n            float3 param_13 = _761;\n            float3 param_14 = _808;\n            float3 param_15 = _790.xyz;\n            float3 param_16 = _795.xyz;\n            float param_17 = _790.w;\n            float param_18 = _795.w;\n            float param_19 = _801;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _875 = length(to_light);\n        dist = _875;\n        l = to_light / float3(fast::max(_875, 9.9999997473787516355514526367188e-05));\n        float _889 = reach / fast::max(_679.w, 0.001000000047497451305389404296875);\n        float _895 = fast::clamp(1.0 - (_889 * _889), 0.0, 1.0);\n        float _897;\n        if (front)\n        {\n            _897 = _895 * _895;\n        }\n        else\n        {\n            _897 = 0.0;\n        }\n        atten = _897;\n        bool _908 = _687 < 2.5;\n        if ((_687 > 1.5) && _908)\n        {\n            int param_22 = _671 + 2;\n            float4 _916 = fa_light_texel(param_22, fa_full_light_tex, fa_full_shadow_smp);\n            float _926 = _916.w;\n            int param_23 = _671 + 3;\n            float4 _931 = fa_light_texel(param_23, fa_full_light_tex, fa_full_shadow_smp);\n            float _932 = _931.x;\n            float cos_inner = _932;\n            if (_932 > 1.5)\n            {\n                cos_inner = mix(_926, 1.0, 0.25);\n            }\n            atten *= smoothstep(_926, cos_inner, dot(-l, fast::normalize(_916.xyz)));\n        }\n        if (_675 && (_687 < 1.5))\n        {\n            int param_24 = _671 + 6;\n            float4 _956 = fa_light_texel(param_24, fa_full_light_tex, fa_full_shadow_smp);\n            if (_956.z > 0.5)\n            {\n                float3 _964 = -to_light;\n                int param_25 = _671 + 4;\n                int param_26 = _671 + 5;\n                float3 _978 = fa_light_texel(param_25, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _982 = fa_light_texel(param_26, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _991 = float3(dot(_964, _978), dot(_964, _982), dot(_964, cross(_978, _982)));\n                float3 param_27 = _991;\n                int _995 = fa_cube_face(param_27);\n                int param_28 = _995;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1022 = float2(dot(_991, cross(param_29, param_30)), dot(_991, param_30)) / float2(fast::max(dot(_991, param_29), 9.9999997473787516355514526367188e-05));\n                int _1026 = _995 / 3;\n                float2 param_31 = _956.xy + (float2(float(_995 - (_1026 * 3)), float(_1026)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1022.x), 0.5 - (0.5 * _1022.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_full_light_atlas, fa_env_smp);\n            }\n            int param_33 = _671 + 7;\n            float4 _1056 = fa_light_texel(param_33, fa_full_light_tex, fa_full_shadow_smp);\n            if (_1056.z > 0.5)\n            {\n                int param_34 = _671 + 2;\n                int param_35 = _671 + 4;\n                int param_36 = _671 + 5;\n                float2 param_37 = _1056.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_full_light_tex, fa_full_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_675 && _908)\n            {\n                int param_42 = _671 + 6;\n                float4 _1103 = fa_light_texel(param_42, fa_full_light_tex, fa_full_shadow_smp);\n                int param_43 = _671 + 7;\n                float4 _1108 = fa_light_texel(param_43, fa_full_light_tex, fa_full_shadow_smp);\n                bool _1111 = _1103.z > 0.5;\n                bool _1118;\n                if (!_1111)\n                {\n                    _1118 = _1108.z > 0.5;\n                }\n                else\n                {\n                    _1118 = _1111;\n                }\n                if (_1118)\n                {\n                    int param_44 = _671 + 2;\n                    float4 _1125 = fa_light_texel(param_44, fa_full_light_tex, fa_full_shadow_smp);\n                    float3 _1129 = fast::normalize(_1125.xyz);\n                    int param_45 = _671 + 4;\n                    float4 _1134 = fa_light_texel(param_45, fa_full_light_tex, fa_full_shadow_smp);\n                    int param_46 = _671 + 5;\n                    float4 _1139 = fa_light_texel(param_46, fa_full_light_tex, fa_full_shadow_smp);\n                    if (_1111)\n                    {\n                        float3 _1147 = -to_light;\n                        float _1154 = _1125.w;\n                        float _1170 = 0.5 / fast::max(dot(_1147, _1129) * (sqrt(fast::max(1.0 - (_1154 * _1154), 0.0)) / fast::max(_1154, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1103.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1147, _1134.xyz) * _1170), 0.5 - (dot(_1147, _1139.xyz) * _1170));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_full_light_atlas, fa_env_smp);\n                    }\n                    if (_1108.z > 0.5)\n                    {\n                        float2 param_49 = _1108.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1129;\n                        float3 param_52 = _1134.xyz;\n                        float3 param_53 = _1139.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_full_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _3966 = _684.xyz * atten;\n    if (_675)\n    {\n        _3966 *= fa_light_tint;\n    }\n    int _1239;\n    if (_701)\n    {\n        _1239 = 0;\n    }\n    else\n    {\n        _1239 = ((_687 > 1.5) && (_687 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _3966, atten, 1.0, dist, _1239 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _1317)\n{\n    float _1305;\n    if (i == 0)\n    {\n        _1305 = _1317.fa_shadow_split.x;\n    }\n    else\n    {\n        float _1323;\n        if (i == 1)\n        {\n            _1323 = _1317.fa_shadow_split.y;\n        }\n        else\n        {\n            float _1331;\n            if (i == 2)\n            {\n                _1331 = _1317.fa_shadow_split.z;\n            }\n            else\n            {\n                _1331 = _1317.fa_shadow_split.w;\n            }\n            _1323 = _1331;\n        }\n        _1305 = _1323;\n    }\n    return _1305;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1317)\n{\n    int param = (int(_1317.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1317)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _1772 = fa_vsm_texel(param, fa_full_light_tex, fa_full_shadow_smp, _1317);\n    int _1775 = entry & 3;\n    float _1778;\n    if (_1775 == 0)\n    {\n        _1778 = _1772.x;\n    }\n    else\n    {\n        float _1786;\n        if (_1775 == 1)\n        {\n            _1786 = _1772.y;\n        }\n        else\n        {\n            float _1794;\n            if (_1775 == 2)\n            {\n                _1794 = _1772.z;\n            }\n            else\n            {\n                _1794 = _1772.w;\n            }\n            _1786 = _1794;\n        }\n        _1778 = _1786;\n    }\n    return _1778;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _1317)\n{\n    float _1821 = 0.125 * exp2(float(level0));\n    float _1827 = exp2(float(got - level0));\n    float _1850 = _1821 * _1827;\n    return float4(_1317.fa_vsm_win[got].xy + (floor((page + floor(((_1317.fa_vsm_win[level0].xy - _1317.fa_vsm_win[got].xy) / float2(_1821)) + float2(0.5))) / float2(_1827)) * _1850), _1850, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1317)\n{\n    float _1869 = 0.125 * exp2(float(level0));\n    float2 _1878 = floor((at - _1317.fa_vsm_win[level0].xy) / float2(_1869));\n    float _1880 = _1878.x;\n    bool _1881 = _1880 < 0.0;\n    bool _1888;\n    if (!_1881)\n    {\n        _1888 = _1878.y < 0.0;\n    }\n    else\n    {\n        _1888 = _1881;\n    }\n    bool _1895;\n    if (!_1888)\n    {\n        _1895 = _1880 >= 64.0;\n    }\n    else\n    {\n        _1895 = _1888;\n    }\n    bool _1902;\n    if (!_1895)\n    {\n        _1902 = _1878.y >= 64.0;\n    }\n    else\n    {\n        _1902 = _1895;\n    }\n    if (_1902)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _1919 = (int2(_1317.fa_vsm_win[level0].zw + float2(0.5)) + int2(_1878)) & int2(63);\n    int param = level0;\n    int param_1 = (_1919.y * 64) + _1919.x;\n    float _1931 = fa_vsm_entry(param, param_1, fa_full_light_tex, fa_full_shadow_smp, _1317);\n    if (_1931 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _1945 = (int(_1931 + 0.5) >> 14) & 15;\n    if (_1945 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _1945;\n        float2 param_4 = _1878;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _1317).xyz, _1931);\n    }\n    return float4(_1317.fa_vsm_win[level0].xy + (_1878 * _1869), _1869, _1931);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _1317)\n{\n    int _1982 = int(found.w + 0.5);\n    int _1990 = (_1982 & 16383) - 1;\n    int _1996 = int(_1317.fa_vsm_az.w + 0.5);\n    float _2000 = found.z * 0.0078125;\n    float _2005;\n    if (_1317.fa_shadow_bias.y > 0.0)\n    {\n        _2005 = _1317.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2005 = found.z * 0.01171875;\n    }\n    float _2018 = _2005 * b.z;\n    int _2044 = _1990 / _1996;\n    float2 _2055 = float2(float(_1990 - (_2044 * _1996)), float(_2044)) * 136.0;\n    uv = ((_2055 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _2018)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _1317.fa_vsm_atlas.xy;\n    rect = float4((_2055 + float2(0.5)) / _1317.fa_vsm_atlas.xy, (_2055 + float2(135.5)) / _1317.fa_vsm_atlas.xy);\n    float _2089 = fast::max(_1317.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _2094;\n    if (_1317.fa_shadow_bias.x > 0.0)\n    {\n        _2094 = _1317.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2094 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _2018)) - _1317.fa_vsm_ax.w) * _1317.fa_vsm_ay.w, 0.0, 1.0) - ((_2094 * (1.0 + (0.5 * b.w))) / _2089), _2000, _2089, ((_2000 * fast::min(b.w, 3.0)) * 0.5) / _2089);\n    fa_vsm_fresh = float(_1982 >> 18);\n    return (_1982 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _1317)\n{\n    float _1618 = fast::max(_1317.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _1623 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _1629 = sqrt(1.0 - (_1623 * _1623));\n    float _1637 = fast::min(_1629 / fast::max(_1623, 0.20000000298023223876953125), 4.0);\n    float _1642;\n    if (_1317.fa_shadow_bias.y > 0.0)\n    {\n        _1642 = _1317.fa_shadow_bias.y;\n    }\n    else\n    {\n        _1642 = 1.5 * _1317.fa_shadow_info[ci].x;\n    }\n    float4 _1667 = _1317.fa_shadow_mat[ci] * float4(world + (n * (_1642 * _1629)), 1.0);\n    rect = _1317.fa_shadow_rect[ci];\n    uv = _1667.xy;\n    z = float4(0.0);\n    float _1676 = _1667.x;\n    bool _1679 = _1676 < rect.x;\n    bool _1688;\n    if (!_1679)\n    {\n        _1688 = _1676 > rect.z;\n    }\n    else\n    {\n        _1688 = _1679;\n    }\n    bool _1697;\n    if (!_1688)\n    {\n        _1697 = _1667.y < rect.y;\n    }\n    else\n    {\n        _1697 = _1688;\n    }\n    bool _1706;\n    if (!_1697)\n    {\n        _1706 = _1667.y > rect.w;\n    }\n    else\n    {\n        _1706 = _1697;\n    }\n    bool _1713;\n    if (!_1706)\n    {\n        _1713 = _1667.z > 1.0;\n    }\n    else\n    {\n        _1713 = _1706;\n    }\n    if (_1713)\n    {\n        return false;\n    }\n    float _1722;\n    if (_1317.fa_shadow_bias.x > 0.0)\n    {\n        _1722 = _1317.fa_shadow_bias.x;\n    }\n    else\n    {\n        _1722 = 1.5 * _1317.fa_shadow_info[ci].x;\n    }\n    z = float4(_1667.z - ((_1722 * (1.0 + (0.5 * _1637))) / _1618), _1317.fa_shadow_info[ci].x, _1618, ((_1317.fa_shadow_info[ci].x * fast::min(_1637, 3.0)) * 0.5) / _1618);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.sample(fa_full_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1364 = fa_shadow_depth(param, param_1, fa_full_shadow_smp, fa_full_shadow_tex);\n    float _1368;\n    if (conv.x < 0.5)\n    {\n        _1368 = _1364;\n    }\n    else\n    {\n        _1368 = (conv.y * conv.z) / (conv.z - (_1364 * (conv.z - conv.y)));\n    }\n    return _1368;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _343, thread float4& gl_FragCoord)\n{\n    float _1266;\n    if (gl_FragCoord.x >= _343.fa_stereo_px.x)\n    {\n        _1266 = _343.fa_stereo_px.x;\n    }\n    else\n    {\n        _1266 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_1266, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _343, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1317, texture2d<float> fa_full_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_full_shadow_smp, fa_full_shadow_tex));\n    }\n    float _1414 = fa_shadow_noise(_343, gl_FragCoord) * 6.283185482025146484375;\n    float2 _1420 = float2(cos(_1414), sin(_1414));\n    float2 dir = _1420;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1429;\n        if (k < 0.0)\n        {\n            _1429 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1429 = k;\n        }\n        float _1453 = fast::clamp((_1429 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1472 = sqrt((float(i) + 0.5) * 0.0625) * _1453;\n            float2 param_3 = uv + (dir * (_1317.fa_shadow_bias.zw * _1472));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1486 = fa_shadow_fetch(param_3, param_4, param_5, fa_full_shadow_smp, fa_full_shadow_tex);\n            if (_1486 < (zr - (_1472 * plane)))\n            {\n                sum += _1486;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1514 = sum / cnt;\n        float _1524;\n        if (k < 0.0)\n        {\n            _1524 = (-k) / fast::max(_1514, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1524 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _1514, 0.0) * unit) * _1524) / texel_m;\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _1420;\n    }\n    float lit = 0.0;\n    int _1553 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1553; i_1++)\n    {\n        float _1572 = sqrt((float(i_1) + 0.5) / float(_1553)) * radius;\n        float2 param_7 = uv + (dir * (_1317.fa_shadow_bias.zw * _1572));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1572 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_full_shadow_smp, fa_full_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1553);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _343, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1317, texture2d<float> fa_full_shadow_tex)\n{\n    if (_343.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3076 = int(_1317.fa_shadow_cfg.x + 0.5);\n    if (_3076 < 1)\n    {\n        return 1.0;\n    }\n    bool _3085 = _1317.fa_shadow_lcfg.y > 0.5;\n    float _3095 = dot(world - _1317.fa_shadow_eye.xyz, _1317.fa_shadow_fwd.xyz);\n    float _3098;\n    if (_3085)\n    {\n        _3098 = _1317.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3076 - 1;\n        _3098 = fa_shadow_split_at(param, _1317);\n    }\n    if (_3095 > _3098)\n    {\n        return 1.0;\n    }\n    int _3120 = int(_1317.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3085)\n    {\n        int _3137 = int(_1317.fa_vsm_sel.w + 0.5);\n        float _3152 = log2(fast::max(((_1317.fa_vsm_sel.x * _3095) + _1317.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _1317.fa_vsm_sel.z;\n        int _3157 = clamp(int(floor(_3152)), 0, _3137);\n        own = _3157;\n        if (((_1317.fa_shadow_cfg.y > 0.0) && (_3152 > 0.0)) && (_3157 < _3137))\n        {\n            t = fast::clamp((fract(_3152) - (1.0 - _1317.fa_shadow_cfg.y)) / _1317.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _3182 = (_3120 == 2) && (own < _3137);\n        wide = _3182;\n        int _3184;\n        if (_3182)\n        {\n            _3184 = min((own + 2), _3137);\n        }\n        else\n        {\n            _3184 = own;\n        }\n        m = _3184;\n        end = _3137 + 1;\n        tries = _3137 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3200 = _3076 > 1;\n        bool _3207;\n        if (_3200)\n        {\n            _3207 = _3095 > _1317.fa_shadow_split.x;\n        }\n        else\n        {\n            _3207 = _3200;\n        }\n        if (_3207)\n        {\n            m = 1;\n        }\n        bool _3211 = _3076 > 2;\n        bool _3218;\n        if (_3211)\n        {\n            _3218 = _3095 > _1317.fa_shadow_split.y;\n        }\n        else\n        {\n            _3218 = _3211;\n        }\n        if (_3218)\n        {\n            m = 2;\n        }\n        bool _3222 = _3076 > 3;\n        bool _3229;\n        if (_3222)\n        {\n            _3229 = _3095 > _1317.fa_shadow_split.z;\n        }\n        else\n        {\n            _3229 = _3222;\n        }\n        if (_3229)\n        {\n            m = 3;\n        }\n        int _3233 = min(_3076, 4);\n        end = _3233;\n        tries = _3233;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_3085)\n    {\n        pa = float4(dot(world, _1317.fa_vsm_ax.xyz), dot(world, _1317.fa_vsm_ay.xyz), dot(n, _1317.fa_vsm_ax.xyz), dot(n, _1317.fa_vsm_ay.xyz));\n        float _3269 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _3275 = sqrt(1.0 - (_3269 * _3269));\n        pb = float4(dot(world, _1317.fa_vsm_az.xyz), dot(n, _1317.fa_vsm_az.xyz), _3275, fast::min(_3275 / fast::max(_3269, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _3437;\n    float _3465;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_3085)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3322 = fa_vsm_page_at(param_1, param_2, fa_full_light_tex, fa_full_shadow_smp, _1317);\n            float _3324 = _3322.w;\n            bool _3325 = _3324 >= 0.0;\n            has = _3325;\n            none = (_3324 > (-1.5)) && (!_3325);\n            if (_3325)\n            {\n                float4 param_3 = _3322;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3345 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _1317);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3345;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3361 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _1317);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3361;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _3120;\n            float param_25 = _1317.fa_shadow_cfg.w;\n            float _3395 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, fa_shadow_rmax, fa_shadow_want, _343, fa_full_shadow_smp, gl_FragCoord, _1317, fa_full_shadow_tex);\n            v = _3395;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3404 = (v >= 0.0) && (v < 1.0);\n            bool _3415;\n            if (_3404)\n            {\n                _3415 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _3415 = _3404;\n            }\n            if (!_3415)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _3437 = end;\n            }\n            else\n            {\n                _3437 = m + 1;\n            }\n            m = _3437;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3085)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_1317.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3465 = fa_shadow_split_at(param_26, _1317);\n                }\n                else\n                {\n                    _3465 = _1317.fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _3484 = _1317.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_27, _1317) - _3465, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = fast::clamp((_3095 - (fa_shadow_split_at(param_28, _1317) - _3484)) / _3484, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3085)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3085)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _3533 = fast::max(_1317.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _1317.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_3095 - (_1317.fa_shadow_split.x - _3533)) / _3533, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _3554;\n        if ((found + 1) < _3076)\n        {\n            _3554 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3554 = 1.0;\n        }\n        s = mix(s, _3554, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow(thread const float4& coord, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _343, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1317, texture2d<float> fa_full_shadow_tex)\n{\n    float3 param = coord.xyz / float3(coord.w);\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _3582 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _343, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1317, fa_full_shadow_tex);\n    return _3582;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1317)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _2154 = int(face.y + 0.5);\n    int _2165 = 32 >> _2154;\n    int _2168 = 32 >> ((want < _2154) ? _2154 : want);\n    int n = _2168;\n    float2 _2180 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _2192 = int2(fast::clamp(floor(_2180 * float(_2168)), float2(0.0), float2(float(_2168 - 1))));\n    int2 page = _2192;\n    int _2210 = (((((_2165 * _2165) - (_2168 * _2168)) * 4) / 3) + (_2192.y * _2168)) + _2192.x;\n    int param = int(face.x + 0.5) + (_2210 >> 2);\n    float4 _2220 = fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n    int _2223 = _2210 & 3;\n    float _2227;\n    if (_2223 == 0)\n    {\n        _2227 = _2220.x;\n    }\n    else\n    {\n        float _2235;\n        if (_2223 == 1)\n        {\n            _2235 = _2220.y;\n        }\n        else\n        {\n            float _2243;\n            if (_2223 == 2)\n            {\n                _2243 = _2220.z;\n            }\n            else\n            {\n                _2243 = _2220.w;\n            }\n            _2235 = _2243;\n        }\n        _2227 = _2235;\n    }\n    if (_2227 < 0.5)\n    {\n        return -1;\n    }\n    int _2262 = int(_2227 + 0.5);\n    int _2266 = (_2262 >> 14) & 15;\n    int _2268 = 32 >> _2266;\n    n = _2268;\n    float _2271 = float(_2268);\n    page = int2(fast::clamp(floor(_2180 * _2271), float2(0.0), float2(float(_2268 - 1))));\n    int _2283 = (_2262 & 16383) - 1;\n    int _2288 = int(_1317.fa_vsm_az.w + 0.5);\n    float _2299 = ((2.0 * face.z) * q.z) / (_2271 * 128.0);\n    float _2304;\n    if (biases.y > 0.0)\n    {\n        _2304 = biases.y;\n    }\n    else\n    {\n        _2304 = 1.5 * _2299;\n    }\n    float3 _2318 = q + (dq * _2304);\n    float _2326 = _2318.z;\n    int _2346 = _2283 / _2288;\n    float2 _2356 = float2(float(_2283 - (_2346 * _2288)), float(_2346)) * 136.0;\n    uv = ((_2356 + float2(4.0)) + fast::clamp(((((_2318.xy / float2((2.0 * face.z) * fast::max(_2326, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _1317.fa_vsm_atlas.xy;\n    rect = float4((_2356 + float2(0.5)) / _1317.fa_vsm_atlas.xy, (_2356 + float2(135.5)) / _1317.fa_vsm_atlas.xy);\n    float _2386;\n    if (biases.x > 0.0)\n    {\n        _2386 = biases.x;\n    }\n    else\n    {\n        _2386 = 1.5 * _2299;\n    }\n    z = float4(_2326 - (_2386 * (1.0 + (0.5 * biases.z))), _2299, (_2299 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_2262 >> 18);\n    return _2266;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _343, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1317, texture2d<float> fa_full_shadow_tex)\n{\n    bool _2420 = _343.fa_pbr.z < 0.5;\n    bool _2427;\n    if (!_2420)\n    {\n        _2427 = _1317.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2427 = _2420;\n    }\n    if (_2427)\n    {\n        return 1.0;\n    }\n    int param = (int(_1317.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2440 = fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n    float _2441 = _2440.x;\n    if (_2441 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2450 = int(_2441 + 0.5);\n    int param_1 = _2450;\n    float4 _2454 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _2450 + 1;\n    float4 _2459 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float fade = 1.0;\n    float _2462 = _2454.y;\n    if (_2462 > 0.0)\n    {\n        float _2479 = 1.0 - smoothstep(0.75 * _2462, _2462, length(world - _1317.fa_shadow_eye.xyz));\n        fade = _2479;\n        if (_2479 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _2487 = _2454.x;\n    bool _2488 = _2487 > 2.5;\n    int face = 0;\n    bool _2492 = _2487 > 3.5;\n    bool _2504;\n    if (!_2492)\n    {\n        bool _2497 = !_2488;\n        bool _2503;\n        if (_2497)\n        {\n            _2503 = _2487 > 1.5;\n        }\n        else\n        {\n            _2503 = _2497;\n        }\n        _2504 = _2503;\n    }\n    else\n    {\n        _2504 = _2492;\n    }\n    if (_2504)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2518 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2524 = sqrt(1.0 - (_2518 * _2518));\n    int _2529 = int(_2454.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2488)\n    {\n        int param_4 = _2450 + 2;\n        float4 _2548 = fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp);\n        int param_5 = (_2450 + 3) + face;\n        float4 _2555 = fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp);\n        if (_2555.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _2566 = world - lpos;\n        float3 axis;\n        if (_2492)\n        {\n            int param_6 = face;\n            float3 param_7 = _2566;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2524;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2450 + 4;\n            float3 _2596 = fa_light_texel(param_12, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            int param_13 = _2450 + 5;\n            float3 _2602 = fa_light_texel(param_13, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            int param_14 = _2450 + 6;\n            float3 _2608 = fa_light_texel(param_14, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            q = float3(dot(_2566, _2596), dot(_2566, _2602), dot(_2566, _2608));\n            float3 _2628 = float3(dot(n, _2596), dot(n, _2602), dot(n, _2608));\n            axis = _2628;\n            dq = _2628 * _2524;\n        }\n        planes = _2548.xy;\n        bool _2638 = q.z < _2548.x;\n        bool _2647;\n        if (!_2638)\n        {\n            _2647 = q.z > planes.y;\n        }\n        else\n        {\n            _2647 = _2638;\n        }\n        bool _2660;\n        if (!_2647)\n        {\n            _2660 = abs(q.x) > (_2548.w * q.z);\n        }\n        else\n        {\n            _2660 = _2647;\n        }\n        bool _2673;\n        if (!_2660)\n        {\n            _2673 = abs(q.y) > (_2548.w * q.z);\n        }\n        else\n        {\n            _2673 = _2660;\n        }\n        if (_2673)\n        {\n            return 1.0;\n        }\n        float _2680 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_2459.xy, fast::min(sqrt(1.0 - (_2680 * _2680)) / fast::max(abs(dot(n, _2566)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_2555.xy, _2548.w, 0.0);\n        int _2754 = clamp(int(floor(log2(fast::max(fast::max((_1317.fa_vsm_sel.x * dot(world - _1317.fa_shadow_eye.xyz, _1317.fa_shadow_fwd.xyz)) + _1317.fa_vsm_sel.y, 0.0) / fast::max(_2548.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _2459.z)), int(_2555.z + 0.5), 5);\n        own = _2754;\n        bool _2759 = (_2529 == 2) && (_2754 < 5);\n        wide = _2759;\n        tries = _2759 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _2768 = (_2450 + 2) + (face * 6);\n        int param_15 = _2768;\n        int param_16 = _2768 + 1;\n        int param_17 = _2768 + 3;\n        float4 _2782 = fa_light_texel(param_17, fa_full_light_tex, fa_full_shadow_smp);\n        int param_18 = _2768 + 4;\n        rect = fa_light_texel(param_18, fa_full_light_tex, fa_full_shadow_smp);\n        int param_19 = _2768 + 5;\n        float4 _2791 = fa_light_texel(param_19, fa_full_light_tex, fa_full_shadow_smp);\n        float _2803 = _2791.x * fast::max(dot(_2782, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _2820 = fast::clamp(dot(n, _2782.xyz), -1.0, 1.0);\n        float _2839 = fast::min(sqrt(1.0 - (_2820 * _2820)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2782, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _2842 = _2459.y;\n        float _2844;\n        if (_2842 > 0.0)\n        {\n            _2844 = _2842;\n        }\n        else\n        {\n            _2844 = 1.5 * _2803;\n        }\n        float4 _2864 = float4(world + (n * (_2844 * _2524)), 1.0);\n        float _2868 = dot(_2782, _2864);\n        if (_2868 < _2791.y)\n        {\n            return 1.0;\n        }\n        float2 _2885 = float2(dot(fa_light_texel(param_15, fa_full_light_tex, fa_full_shadow_smp), _2864), dot(fa_light_texel(param_16, fa_full_light_tex, fa_full_shadow_smp), _2864)) / float2(_2868);\n        uv = _2885;\n        bool _2890 = _2885.x < rect.x;\n        bool _2899;\n        if (!_2890)\n        {\n            _2899 = uv.x > rect.z;\n        }\n        else\n        {\n            _2899 = _2890;\n        }\n        bool _2908;\n        if (!_2899)\n        {\n            _2908 = uv.y < rect.y;\n        }\n        else\n        {\n            _2908 = _2899;\n        }\n        bool _2917;\n        if (!_2908)\n        {\n            _2917 = uv.y > rect.w;\n        }\n        else\n        {\n            _2917 = _2908;\n        }\n        if (_2917)\n        {\n            return 1.0;\n        }\n        float _2923 = _2459.x;\n        float _2925;\n        if (_2923 > 0.0)\n        {\n            _2925 = _2923;\n        }\n        else\n        {\n            _2925 = 1.5 * _2803;\n        }\n        z = float4(_2868 - (_2925 * (1.0 + (0.5 * _2839))), _2803, (_2803 * fast::min(_2839, 3.0)) * 0.5, 0.0);\n        planes = _2791.yz;\n    }\n    float s = -1.0;\n    int _2965;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2488)\n        {\n            if (wide)\n            {\n                _2965 = min((own + 2), 5);\n            }\n            else\n            {\n                _2965 = own;\n            }\n            int param_20 = _2965;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _2986 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_full_light_tex, fa_full_shadow_smp, _1317);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _2986;\n            if (_2986 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _2529;\n        float param_37 = _2454.w;\n        float _3025 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, fa_shadow_rmax, fa_shadow_want, _343, fa_full_shadow_smp, gl_FragCoord, _1317, fa_full_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            bool _3030 = _3025 < 1.0;\n            bool _3041;\n            if (_3030)\n            {\n                _3041 = (fa_shadow_want * exp2(float(got - own))) > 3.5;\n            }\n            else\n            {\n                _3041 = _3030;\n            }\n            if (!_3041)\n            {\n                continue;\n            }\n        }\n        s = _3025;\n        if (_2488)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _3056;\n    if (s < 0.0)\n    {\n        _3056 = 1.0;\n    }\n    else\n    {\n        _3056 = mix(1.0, s, fade);\n    }\n    return _3056;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float4& coord, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _343, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1317, texture2d<float> fa_full_shadow_tex)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _3598 = fa_light_sample_n(param, param_1, param_2, _343, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _3979 = _3598.color;\n    float _3981 = _3598.shadow;\n    if ((_3598.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _3598.direction;\n        float _3614 = fa_shadow(param_3, param_4, param_5, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _343, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1317, fa_full_shadow_tex);\n        _3981 = _3614;\n        _3979 *= _3614;\n    }\n    else\n    {\n        bool _3625 = _3598.type != 0;\n        bool _3631;\n        if (_3625)\n        {\n            _3631 = _3598.attenuation > 0.0;\n        }\n        else\n        {\n            _3631 = _3625;\n        }\n        if (_3631)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6, _343);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _3598.direction;\n            float _3650 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _343, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1317, fa_full_shadow_tex);\n            _3981 = _3650;\n            _3979 *= _3650;\n        }\n    }\n    return LightSample{ _3598.direction, _3979, _3598.attenuation, _3981, _3598._distance, _3598.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_apply_fog(thread float3& result, thread const float3& world_pos, constant fa_mesh_fs_params& _343)\n{\n    bool _3663 = _343.fa_fog.w > 0.0;\n    bool _3670;\n    if (!_3663)\n    {\n        _3670 = _343.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _3670 = _3663;\n    }\n    if (_3670)\n    {\n        float3 _3678 = world_pos - _343.fa_camera_pos.xyz;\n        float _3684 = dot(_3678, _343.fa_fog_c.xyz);\n        bool _3688 = _343.fa_fog_c.w > 0.5;\n        float _3689;\n        if (_3688)\n        {\n            _3689 = _3684;\n        }\n        else\n        {\n            _3689 = length(_3678);\n        }\n        float _3701 = _3689 - _343.fa_fog_b.x;\n        if (_3701 > 0.0)\n        {\n            float _3710 = _343.fa_fog.w * _3701;\n            float tau = _3710 * _3710;\n            if (_343.fa_fog_b.y > 0.0)\n            {\n                float _3726;\n                if (_3688)\n                {\n                    _3726 = world_pos.y - (_343.fa_fog_c.y * _3684);\n                }\n                else\n                {\n                    _3726 = _343.fa_camera_pos.y;\n                }\n                float _3747 = mix(_3726, world_pos.y, fast::clamp(_343.fa_fog_b.x / _3689, 0.0, 1.0));\n                float _3751 = world_pos.y - _3747;\n                float _3756 = _3747 - _343.fa_fog_b.z;\n                float _3761 = world_pos.y - _343.fa_fog_b.z;\n                bool _3764 = _3756 <= 0.0;\n                bool _3765 = !_3764;\n                bool _3771;\n                if (_3765)\n                {\n                    _3771 = _343.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3771 = _3764;\n                }\n                float _3772;\n                if (_3771)\n                {\n                    _3772 = _343.fa_fog_b.y;\n                }\n                else\n                {\n                    _3772 = _343.fa_fog_b.y * exp(-fast::min(_343.fa_fog_b.w * _3756, 80.0));\n                }\n                bool _3799;\n                if (_3765)\n                {\n                    _3799 = _343.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3799 = _3764;\n                }\n                float _3800;\n                if (_3799)\n                {\n                    _3800 = _343.fa_fog_b.y * _3756;\n                }\n                else\n                {\n                    _3800 = (_343.fa_fog_b.y * (1.0 - exp(-fast::min(_343.fa_fog_b.w * _3756, 80.0)))) / _343.fa_fog_b.w;\n                }\n                bool _3825 = _3761 <= 0.0;\n                bool _3832;\n                if (!_3825)\n                {\n                    _3832 = _343.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _3832 = _3825;\n                }\n                float _3833;\n                if (_3832)\n                {\n                    _3833 = _343.fa_fog_b.y * _3761;\n                }\n                else\n                {\n                    _3833 = (_343.fa_fog_b.y * (1.0 - exp(-fast::min(_343.fa_fog_b.w * _3761, 80.0)))) / _343.fa_fog_b.w;\n                }\n                float _3860;\n                if (abs(_3751) < 0.001000000047497451305389404296875)\n                {\n                    _3860 = _3772;\n                }\n                else\n                {\n                    _3860 = (_3833 - _3800) / _3751;\n                }\n                tau += (_3701 * fast::max(_3860, 0.0));\n            }\n            result = mix(result, _343.fa_fog.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_user_main(thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _343, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1317, texture2d<float> fa_full_shadow_tex, thread float3& v_normal, constant fa_material& _3905, thread float3& v_pos, thread float4& v_shadow, thread float4& fa_frag_color)\n{\n    float3 _3898 = fast::normalize(v_normal);\n    float3 lit = _343.fa_ambient.xyz * _3905.base.xyz;\n    for (int i = 0; i < fa_light_count(_343); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3898;\n        float4 param_3 = v_shadow;\n        LightSample _3930 = fa_light(param, param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _343, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1317, fa_full_shadow_tex);\n        lit += ((_3905.base.xyz * _3930.color) * fast::max(dot(_3898, _3930.direction), 0.0));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _3953 = fa_apply_fog(param_4, param_5, _343);\n    fa_frag_color = float4(_3953, 1.0);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _343 [[buffer(1)]], constant fa_material& _3905 [[buffer(5)]], constant fa_shadows& _1317 [[buffer(7)]], texture2d<float> fa_full_shadow_tex [[texture(0)]], texture2d<float> fa_full_light_tex [[texture(1)]], texture2d<float> fa_full_light_atlas [[texture(2)]], sampler fa_full_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    fa_user_main(fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _343, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1317, fa_full_shadow_tex, in.v_normal, _3905, in.v_pos, in.v_shadow, out.fa_frag_color);\n    return out;\n}\n\n",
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
            "inst_name": "_343",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1317",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3905",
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
            "inst_name": "_343",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1317",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3905",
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
