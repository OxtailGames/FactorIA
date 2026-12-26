{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "df2c8e38290c4b0ee55359b3bb1022fcf7d0aeba45b027fa11a39c716dd4c9cd",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float4 base;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 v_pos [[user(locn0)]];\n    float3 v_normal [[user(locn1)]];\n    float4 v_shadow [[user(locn2)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(constant fa_mesh_fs_params& _236)\n{\n    return min(int(_236.fa_counts.x), 32);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _236)\n{\n    return li * ((_236.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp)\n{\n    return fa_full_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    return fa_full_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_full_light_atlas.get_width(), fa_full_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _398 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _411 = (c - (ru * hx)) - p;\n        float3 _417 = ru * (2.0 * hx);\n        float _423 = fast::max(dot(_417, _417), 9.9999999392252902907785028219223e-09);\n        float _427 = dot(_411, _417);\n        float t = fast::clamp((-_427) / _423, 0.0, 1.0);\n        if (_398)\n        {\n            float _442 = dot(r, _417);\n            float _448 = _423 - (_442 * _442);\n            if (abs(_448) > (9.9999997473787516355514526367188e-06 * _423))\n            {\n                t = fast::clamp(((dot(r, _411) * _442) - _427) / _448, 0.0, 1.0);\n            }\n        }\n        return (p + _411) + (_417 * t);\n    }\n    float3 q = p;\n    float _480 = dot(r, axis);\n    bool _488;\n    if (_398)\n    {\n        _488 = abs(_480) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _488 = _398;\n    }\n    if (_488)\n    {\n        float _498 = dot(c - p, axis) / _480;\n        if (_498 > 0.0)\n        {\n            q = p + (r * _498);\n        }\n    }\n    float3 _511 = q - c;\n    float2 xy = float2(dot(_511, ru), dot(_511, uu));\n    if (shape > 0.5)\n    {\n        float _526 = length(xy);\n        if (_526 > hx)\n        {\n            xy *= (hx / _526);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _178 = abs(d);\n    float _182 = _178.x;\n    float _185 = _178.y;\n    bool _186 = _182 >= _185;\n    bool _195;\n    if (_186)\n    {\n        _195 = _182 >= _178.z;\n    }\n    else\n    {\n        _195 = _186;\n    }\n    int _196;\n    if (_195)\n    {\n        _196 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _211;\n        if (_185 >= _178.z)\n        {\n            _211 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _211 = (d.z > 0.0) ? 4 : 5;\n        }\n        _196 = _211;\n    }\n    return _196;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float _316 = dot(d, right);\n    float _320 = dot(d, up);\n    float _331;\n    if (((_316 * _316) + (_320 * _320)) > 1.0000000133514319600180897396058e-10)\n    {\n        _331 = precise::atan2(_320, _316) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _331 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_331 - floor(_331)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _236, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _564 = fa_light_base(param, _236);\n    bool _568 = _236.fa_ambient.w > 4.5;\n    int param_1 = _564;\n    float4 _572 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _564 + 1;\n    float4 _577 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float _580 = _577.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _592 = _568 && (_580 > 2.5);\n    fa_light_is_area = _592;\n    bool _594 = _580 < 0.5;\n    float3 l;\n    if (_594)\n    {\n        l = fast::normalize(_572.xyz);\n        if (_568)\n        {\n            int param_3 = _564 + 6;\n            float4 _609 = fa_light_texel(param_3, fa_full_light_tex, fa_full_shadow_smp);\n            if (_609.z > 0.5)\n            {\n                int param_4 = _564 + 4;\n                float4 _619 = fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp);\n                int param_5 = _564 + 5;\n                float4 _624 = fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp);\n                float2 param_6 = _609.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _619.xyz) * _619.w, (-dot(world_pos, _624.xyz)) * _624.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _654 = _572.xyz;\n        float3 _656 = _654 - world_pos;\n        float3 to_light = _656;\n        float _659 = length(_656);\n        float reach = _659;\n        bool front = true;\n        if (_592)\n        {\n            int param_8 = _564 + 7;\n            reach = fast::max(_659 - fa_light_texel(param_8, fa_full_light_tex, fa_full_shadow_smp).w, 0.0);\n            int param_9 = _564 + 4;\n            float4 _683 = fa_light_texel(param_9, fa_full_light_tex, fa_full_shadow_smp);\n            int param_10 = _564 + 5;\n            float4 _688 = fa_light_texel(param_10, fa_full_light_tex, fa_full_shadow_smp);\n            int param_11 = _564 + 6;\n            float4 _693 = fa_light_texel(param_11, fa_full_light_tex, fa_full_shadow_smp);\n            float _694 = _693.w;\n            int param_12 = _564 + 2;\n            float3 _701 = fast::normalize(fa_light_texel(param_12, fa_full_light_tex, fa_full_shadow_smp).xyz);\n            bool _703 = _694 > 1.5;\n            bool _711;\n            if (!_703)\n            {\n                _711 = dot(_701, to_light) < 0.0;\n            }\n            else\n            {\n                _711 = _703;\n            }\n            front = _711;\n            float3 r = float3(0.0);\n            float3 _720 = _236.fa_camera_pos.xyz - world_pos;\n            bool _724 = dot(n, n) > 0.5;\n            bool _732;\n            if (_724)\n            {\n                _732 = dot(_720, _720) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _732 = _724;\n            }\n            if (_732)\n            {\n                r = reflect(-fast::normalize(_720), fast::normalize(n));\n            }\n            float3 param_13 = _654;\n            float3 param_14 = _701;\n            float3 param_15 = _683.xyz;\n            float3 param_16 = _688.xyz;\n            float param_17 = _683.w;\n            float param_18 = _688.w;\n            float param_19 = _694;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _768 = length(to_light);\n        dist = _768;\n        l = to_light / float3(fast::max(_768, 9.9999997473787516355514526367188e-05));\n        float _782 = reach / fast::max(_572.w, 0.001000000047497451305389404296875);\n        float _788 = fast::clamp(1.0 - (_782 * _782), 0.0, 1.0);\n        float _790;\n        if (front)\n        {\n            _790 = _788 * _788;\n        }\n        else\n        {\n            _790 = 0.0;\n        }\n        atten = _790;\n        bool _801 = _580 < 2.5;\n        if ((_580 > 1.5) && _801)\n        {\n            int param_22 = _564 + 2;\n            float4 _809 = fa_light_texel(param_22, fa_full_light_tex, fa_full_shadow_smp);\n            float _819 = _809.w;\n            int param_23 = _564 + 3;\n            float4 _824 = fa_light_texel(param_23, fa_full_light_tex, fa_full_shadow_smp);\n            float _825 = _824.x;\n            float cos_inner = _825;\n            if (_825 > 1.5)\n            {\n                cos_inner = mix(_819, 1.0, 0.25);\n            }\n            atten *= smoothstep(_819, cos_inner, dot(-l, fast::normalize(_809.xyz)));\n        }\n        if (_568 && (_580 < 1.5))\n        {\n            int param_24 = _564 + 6;\n            float4 _849 = fa_light_texel(param_24, fa_full_light_tex, fa_full_shadow_smp);\n            if (_849.z > 0.5)\n            {\n                float3 _857 = -to_light;\n                int param_25 = _564 + 4;\n                int param_26 = _564 + 5;\n                float3 _871 = fa_light_texel(param_25, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _875 = fa_light_texel(param_26, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _884 = float3(dot(_857, _871), dot(_857, _875), dot(_857, cross(_871, _875)));\n                float3 param_27 = _884;\n                int _888 = fa_cube_face(param_27);\n                int param_28 = _888;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _915 = float2(dot(_884, cross(param_29, param_30)), dot(_884, param_30)) / float2(fast::max(dot(_884, param_29), 9.9999997473787516355514526367188e-05));\n                int _919 = _888 / 3;\n                float2 param_31 = _849.xy + (float2(float(_888 - (_919 * 3)), float(_919)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _915.x), 0.5 - (0.5 * _915.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_full_light_atlas, fa_env_smp);\n            }\n            int param_33 = _564 + 7;\n            float4 _949 = fa_light_texel(param_33, fa_full_light_tex, fa_full_shadow_smp);\n            if (_949.z > 0.5)\n            {\n                int param_34 = _564 + 2;\n                int param_35 = _564 + 4;\n                int param_36 = _564 + 5;\n                float2 param_37 = _949.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_full_light_tex, fa_full_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_568 && _801)\n            {\n                int param_42 = _564 + 6;\n                float4 _996 = fa_light_texel(param_42, fa_full_light_tex, fa_full_shadow_smp);\n                int param_43 = _564 + 7;\n                float4 _1001 = fa_light_texel(param_43, fa_full_light_tex, fa_full_shadow_smp);\n                bool _1004 = _996.z > 0.5;\n                bool _1011;\n                if (!_1004)\n                {\n                    _1011 = _1001.z > 0.5;\n                }\n                else\n                {\n                    _1011 = _1004;\n                }\n                if (_1011)\n                {\n                    int param_44 = _564 + 2;\n                    float4 _1018 = fa_light_texel(param_44, fa_full_light_tex, fa_full_shadow_smp);\n                    float3 _1022 = fast::normalize(_1018.xyz);\n                    int param_45 = _564 + 4;\n                    float4 _1027 = fa_light_texel(param_45, fa_full_light_tex, fa_full_shadow_smp);\n                    int param_46 = _564 + 5;\n                    float4 _1032 = fa_light_texel(param_46, fa_full_light_tex, fa_full_shadow_smp);\n                    if (_1004)\n                    {\n                        float3 _1040 = -to_light;\n                        float _1047 = _1018.w;\n                        float _1063 = 0.5 / fast::max(dot(_1040, _1022) * (sqrt(fast::max(1.0 - (_1047 * _1047), 0.0)) / fast::max(_1047, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _996.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1040, _1027.xyz) * _1063), 0.5 - (dot(_1040, _1032.xyz) * _1063));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_full_light_atlas, fa_env_smp);\n                    }\n                    if (_1001.z > 0.5)\n                    {\n                        float2 param_49 = _1001.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1022;\n                        float3 param_52 = _1027.xyz;\n                        float3 param_53 = _1032.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_full_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _3112 = _577.xyz * atten;\n    if (_568)\n    {\n        _3112 *= fa_light_tint;\n    }\n    int _1132;\n    if (_594)\n    {\n        _1132 = 0;\n    }\n    else\n    {\n        _1132 = ((_580 > 1.5) && (_580 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _3112, atten, 1.0, dist, _1132 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _1208)\n{\n    float _1198;\n    if (i == 0)\n    {\n        _1198 = _1208.fa_shadow_split.x;\n    }\n    else\n    {\n        float _1214;\n        if (i == 1)\n        {\n            _1214 = _1208.fa_shadow_split.y;\n        }\n        else\n        {\n            float _1222;\n            if (i == 2)\n            {\n                _1222 = _1208.fa_shadow_split.z;\n            }\n            else\n            {\n                _1222 = _1208.fa_shadow_split.w;\n            }\n            _1214 = _1222;\n        }\n        _1198 = _1214;\n    }\n    return _1198;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1208)\n{\n    int param = (int(_1208.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_vsm_page_at(thread const int& level0, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, constant fa_shadows& _1208)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int param = level0;\n    float4 _1659 = fa_vsm_texel(param, fa_full_light_tex, fa_full_shadow_smp, _1208);\n    int param_1 = 12;\n    float4 _1663 = fa_vsm_texel(param_1, fa_full_light_tex, fa_full_shadow_smp, _1208);\n    int param_2 = 13;\n    float4 _1667 = fa_vsm_texel(param_2, fa_full_light_tex, fa_full_shadow_smp, _1208);\n    int param_3 = 14;\n    float4 _1671 = fa_vsm_texel(param_3, fa_full_light_tex, fa_full_shadow_smp, _1208);\n    float _1676 = exp2(float(level0));\n    float3 _1681 = _1663.xyz;\n    float3 _1685 = _1667.xyz;\n    float2 _1689 = _1659.xy;\n    float2 _1692 = float2(0.125 * _1676);\n    float2 _1694 = floor((float2(dot(world, _1681), dot(world, _1685)) - _1689) / _1692);\n    float _1696 = _1694.x;\n    bool _1697 = _1696 < 0.0;\n    bool _1704;\n    if (!_1697)\n    {\n        _1704 = _1694.y < 0.0;\n    }\n    else\n    {\n        _1704 = _1697;\n    }\n    bool _1711;\n    if (!_1704)\n    {\n        _1711 = _1696 >= 64.0;\n    }\n    else\n    {\n        _1711 = _1704;\n    }\n    bool _1718;\n    if (!_1711)\n    {\n        _1718 = _1694.y >= 64.0;\n    }\n    else\n    {\n        _1718 = _1711;\n    }\n    if (_1718)\n    {\n        return false;\n    }\n    int2 _1733 = (int2(_1659.zw + float2(0.5)) + int2(_1694)) & int2(63);\n    int _1741 = (_1733.y * 64) + _1733.x;\n    int param_4 = (1024 * (1 + level0)) + (_1741 >> 2);\n    float4 _1751 = fa_vsm_texel(param_4, fa_full_light_tex, fa_full_shadow_smp, _1208);\n    int _1754 = _1741 & 3;\n    float _1758;\n    if (_1754 == 0)\n    {\n        _1758 = _1751.x;\n    }\n    else\n    {\n        float _1766;\n        if (_1754 == 1)\n        {\n            _1766 = _1751.y;\n        }\n        else\n        {\n            float _1774;\n            if (_1754 == 2)\n            {\n                _1774 = _1751.z;\n            }\n            else\n            {\n                _1774 = _1751.w;\n            }\n            _1766 = _1774;\n        }\n        _1758 = _1766;\n    }\n    if (_1758 < 0.5)\n    {\n        return false;\n    }\n    float _1794 = float(_1758 > 8191.5);\n    int _1803 = int((_1758 - (_1794 * 8192.0)) + 0.5) - 1;\n    int _1808 = int(_1671.w + 0.5);\n    int param_5 = 16;\n    float4 _1811 = fa_vsm_texel(param_5, fa_full_light_tex, fa_full_shadow_smp, _1208);\n    float _1815 = _1676 * 0.0009765625;\n    float _1820 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _1826 = sqrt(1.0 - (_1820 * _1820));\n    float _1832 = fast::min(_1826 / fast::max(_1820, 0.20000000298023223876953125), 4.0);\n    float _1837;\n    if (_1208.fa_shadow_bias.y > 0.0)\n    {\n        _1837 = _1208.fa_shadow_bias.y;\n    }\n    else\n    {\n        _1837 = _1676 * 0.00146484375;\n    }\n    float3 _1853 = world + (n * (_1837 * _1826));\n    int _1883 = _1803 / _1808;\n    float2 _1899 = (float2(float(_1803 - (_1883 * _1808)), float(_1883)) * 136.0) + float2(4.0, 4.0 + _1811.w);\n    float2 _1904 = _1811.xy;\n    uv = (_1899 + fast::clamp((((float2(dot(_1853, _1681), dot(_1853, _1685)) - _1689) / _1692) - _1694) * 128.0, float2(-4.0), float2(132.0))) / _1904;\n    rect = float4((_1899 - float2(3.5)) / _1904, (_1899 + float2(131.5)) / _1904);\n    float _1928 = fast::max(_1811.z, 0.001000000047497451305389404296875);\n    float _1933;\n    if (_1208.fa_shadow_bias.x > 0.0)\n    {\n        _1933 = _1208.fa_shadow_bias.x;\n    }\n    else\n    {\n        _1933 = _1676 * 0.00146484375;\n    }\n    z = float4(fast::clamp((dot(_1853, _1671.xyz) - _1663.w) * _1667.w, 0.0, 1.0) - ((_1933 * (1.0 + (0.5 * _1832))) / _1928), _1815, _1928, ((_1815 * fast::min(_1832, 3.0)) * 0.5) / _1928);\n    fa_vsm_fresh = _1794;\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _1208)\n{\n    float _1509 = fast::max(_1208.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _1514 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _1520 = sqrt(1.0 - (_1514 * _1514));\n    float _1528 = fast::min(_1520 / fast::max(_1514, 0.20000000298023223876953125), 4.0);\n    float _1533;\n    if (_1208.fa_shadow_bias.y > 0.0)\n    {\n        _1533 = _1208.fa_shadow_bias.y;\n    }\n    else\n    {\n        _1533 = 1.5 * _1208.fa_shadow_info[ci].x;\n    }\n    float4 _1558 = _1208.fa_shadow_mat[ci] * float4(world + (n * (_1533 * _1520)), 1.0);\n    rect = _1208.fa_shadow_rect[ci];\n    uv = _1558.xy;\n    z = float4(0.0);\n    float _1567 = _1558.x;\n    bool _1570 = _1567 < rect.x;\n    bool _1579;\n    if (!_1570)\n    {\n        _1579 = _1567 > rect.z;\n    }\n    else\n    {\n        _1579 = _1570;\n    }\n    bool _1588;\n    if (!_1579)\n    {\n        _1588 = _1558.y < rect.y;\n    }\n    else\n    {\n        _1588 = _1579;\n    }\n    bool _1597;\n    if (!_1588)\n    {\n        _1597 = _1558.y > rect.w;\n    }\n    else\n    {\n        _1597 = _1588;\n    }\n    bool _1604;\n    if (!_1597)\n    {\n        _1604 = _1558.z > 1.0;\n    }\n    else\n    {\n        _1604 = _1597;\n    }\n    if (_1604)\n    {\n        return false;\n    }\n    float _1613;\n    if (_1208.fa_shadow_bias.x > 0.0)\n    {\n        _1613 = _1208.fa_shadow_bias.x;\n    }\n    else\n    {\n        _1613 = 1.5 * _1208.fa_shadow_info[ci].x;\n    }\n    z = float4(_1558.z - ((_1613 * (1.0 + (0.5 * _1528))) / _1509), _1208.fa_shadow_info[ci].x, _1509, ((_1208.fa_shadow_info[ci].x * fast::min(_1528, 3.0)) * 0.5) / _1509);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.sample(fa_full_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1255 = fa_shadow_depth(param, param_1, fa_full_shadow_smp, fa_full_shadow_tex);\n    float _1259;\n    if (conv.x < 0.5)\n    {\n        _1259 = _1255;\n    }\n    else\n    {\n        _1259 = (conv.y * conv.z) / (conv.z - (_1255 * (conv.z - conv.y)));\n    }\n    return _1259;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _236, thread float4& gl_FragCoord)\n{\n    float _1159;\n    if (gl_FragCoord.x >= _236.fa_stereo_px.x)\n    {\n        _1159 = _236.fa_stereo_px.x;\n    }\n    else\n    {\n        _1159 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_1159, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _236, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1208, texture2d<float> fa_full_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_full_shadow_smp, fa_full_shadow_tex));\n    }\n    float _1305 = fa_shadow_noise(_236, gl_FragCoord) * 6.283185482025146484375;\n    float2 _1311 = float2(cos(_1305), sin(_1305));\n    float2 dir = _1311;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1320;\n        if (k < 0.0)\n        {\n            _1320 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1320 = k;\n        }\n        float _1344 = fast::clamp((_1320 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1363 = sqrt((float(i) + 0.5) * 0.0625) * _1344;\n            float2 param_3 = uv + (dir * (_1208.fa_shadow_bias.zw * _1363));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1377 = fa_shadow_fetch(param_3, param_4, param_5, fa_full_shadow_smp, fa_full_shadow_tex);\n            if (_1377 < (zr - (_1363 * plane)))\n            {\n                sum += _1377;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1405 = sum / cnt;\n        float _1415;\n        if (k < 0.0)\n        {\n            _1415 = (-k) / fast::max(_1405, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1415 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _1405, 0.0) * unit) * _1415) / texel_m;\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _1311;\n    }\n    float lit = 0.0;\n    int _1444 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1444; i_1++)\n    {\n        float _1463 = sqrt((float(i_1) + 0.5) / float(_1444)) * radius;\n        float2 param_7 = uv + (dir * (_1208.fa_shadow_bias.zw * _1463));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1463 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_full_shadow_smp, fa_full_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1444);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _236, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1208, texture2d<float> fa_full_shadow_tex)\n{\n    if (_236.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2298 = int(_1208.fa_shadow_cfg.x + 0.5);\n    if (_2298 < 1)\n    {\n        return 1.0;\n    }\n    bool _2307 = _1208.fa_shadow_lcfg.y > 0.5;\n    float _2317 = dot(world - _1208.fa_shadow_eye.xyz, _1208.fa_shadow_fwd.xyz);\n    float _2320;\n    if (_2307)\n    {\n        _2320 = _1208.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _2298 - 1;\n        _2320 = fa_shadow_split_at(param, _1208);\n    }\n    if (_2317 > _2320)\n    {\n        return 1.0;\n    }\n    int _2342 = int(_1208.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_2307)\n    {\n        int param_1 = 15;\n        float4 _2355 = fa_vsm_texel(param_1, fa_full_light_tex, fa_full_shadow_smp, _1208);\n        int _2360 = int(_2355.w + 0.5);\n        float _2376 = log2(fast::max(((_2355.x * _2317) + _2355.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2355.z;\n        int _2381 = clamp(int(floor(_2376)), 0, _2360);\n        own = _2381;\n        if (((_1208.fa_shadow_cfg.y > 0.0) && (_2376 > 0.0)) && (_2381 < _2360))\n        {\n            t = fast::clamp((fract(_2376) - (1.0 - _1208.fa_shadow_cfg.y)) / _1208.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _2406 = (_2342 == 2) && (own < _2360);\n        wide = _2406;\n        int _2408;\n        if (_2406)\n        {\n            _2408 = min((own + 2), _2360);\n        }\n        else\n        {\n            _2408 = own;\n        }\n        m = _2408;\n        end = _2360 + 1;\n        tries = _2360 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _2424 = _2298 > 1;\n        bool _2431;\n        if (_2424)\n        {\n            _2431 = _2317 > _1208.fa_shadow_split.x;\n        }\n        else\n        {\n            _2431 = _2424;\n        }\n        if (_2431)\n        {\n            m = 1;\n        }\n        bool _2435 = _2298 > 2;\n        bool _2442;\n        if (_2435)\n        {\n            _2442 = _2317 > _1208.fa_shadow_split.y;\n        }\n        else\n        {\n            _2442 = _2435;\n        }\n        if (_2442)\n        {\n            m = 2;\n        }\n        bool _2446 = _2298 > 3;\n        bool _2453;\n        if (_2446)\n        {\n            _2453 = _2317 > _1208.fa_shadow_split.z;\n        }\n        else\n        {\n            _2453 = _2446;\n        }\n        if (_2453)\n        {\n            m = 3;\n        }\n        int _2457 = min(_2298, 4);\n        end = _2457;\n        tries = _2457;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _2609;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        if (_2307)\n        {\n            int param_2 = m;\n            float3 param_3 = world;\n            float3 param_4 = n;\n            float3 param_5 = l;\n            bool _2496 = fa_vsm_page_at(param_2, param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, fa_full_light_tex, fa_full_shadow_smp, _1208);\n            uv = param_6;\n            rect = param_7;\n            z = param_8;\n            has = _2496;\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _2512 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _1208);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _2512;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _2342;\n            float param_25 = _1208.fa_shadow_cfg.w;\n            float _2546 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, fa_shadow_rmax, fa_shadow_want, _236, fa_full_shadow_smp, gl_FragCoord, _1208, fa_full_shadow_tex);\n            v = _2546;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _2555 = (v >= 0.0) && (v < 1.0);\n            bool _2566;\n            if (_2555)\n            {\n                _2566 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _2566 = _2555;\n            }\n            if (!_2566)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            m++;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_2307)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_1208.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _2609 = fa_shadow_split_at(param_26, _1208);\n                }\n                else\n                {\n                    _2609 = _1208.fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _2628 = _1208.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_27, _1208) - _2609, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = fast::clamp((_2317 - (fa_shadow_split_at(param_28, _1208) - _2628)) / _2628, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_2307)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_2307)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _2677 = fast::max(_1208.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _1208.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_2317 - (_1208.fa_shadow_split.x - _2677)) / _2677, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _2698;\n        if ((found + 1) < _2298)\n        {\n            _2698 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _2698 = 1.0;\n        }\n        s = mix(s, _2698, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow(thread const float4& coord, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _236, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1208, texture2d<float> fa_full_shadow_tex)\n{\n    float3 param = coord.xyz / float3(coord.w);\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _2726 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _236, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1208, fa_full_shadow_tex);\n    return _2726;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _236, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1208, texture2d<float> fa_full_shadow_tex)\n{\n    bool _1978 = _236.fa_pbr.z < 0.5;\n    bool _1985;\n    if (!_1978)\n    {\n        _1985 = _1208.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _1985 = _1978;\n    }\n    if (_1985)\n    {\n        return 1.0;\n    }\n    int param = (int(_1208.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _1998 = fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n    float _1999 = _1998.x;\n    if (_1999 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2008 = int(_1999 + 0.5);\n    int param_1 = _2008;\n    float4 _2012 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _2008 + 1;\n    float4 _2017 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float fade = 1.0;\n    float _2020 = _2012.y;\n    if (_2020 > 0.0)\n    {\n        float _2037 = 1.0 - smoothstep(0.75 * _2020, _2020, length(world - _1208.fa_shadow_eye.xyz));\n        fade = _2037;\n        if (_2037 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2012.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2061 = (_2008 + 2) + (face * 6);\n    int param_4 = _2061;\n    int param_5 = _2061 + 1;\n    int param_6 = _2061 + 3;\n    float4 _2075 = fa_light_texel(param_6, fa_full_light_tex, fa_full_shadow_smp);\n    int param_7 = _2061 + 4;\n    float4 _2080 = fa_light_texel(param_7, fa_full_light_tex, fa_full_shadow_smp);\n    int param_8 = _2061 + 5;\n    float4 _2085 = fa_light_texel(param_8, fa_full_light_tex, fa_full_shadow_smp);\n    float _2097 = _2085.x * fast::max(dot(_2075, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2102 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2125 = fast::clamp(dot(n, _2075.xyz), -1.0, 1.0);\n    float _2144 = fast::min(sqrt(1.0 - (_2125 * _2125)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2075, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2147 = _2017.y;\n    float _2149;\n    if (_2147 > 0.0)\n    {\n        _2149 = _2147;\n    }\n    else\n    {\n        _2149 = 1.5 * _2097;\n    }\n    float4 _2169 = float4(world + (n * (_2149 * sqrt(1.0 - (_2102 * _2102)))), 1.0);\n    float _2173 = dot(_2075, _2169);\n    float _2176 = _2085.y;\n    if (_2173 < _2176)\n    {\n        return 1.0;\n    }\n    float2 _2191 = float2(dot(fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp), _2169), dot(fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp), _2169)) / float2(_2173);\n    float _2193 = _2191.x;\n    bool _2196 = _2193 < _2080.x;\n    bool _2205;\n    if (!_2196)\n    {\n        _2205 = _2193 > _2080.z;\n    }\n    else\n    {\n        _2205 = _2196;\n    }\n    bool _2214;\n    if (!_2205)\n    {\n        _2214 = _2191.y < _2080.y;\n    }\n    else\n    {\n        _2214 = _2205;\n    }\n    bool _2223;\n    if (!_2214)\n    {\n        _2223 = _2191.y > _2080.w;\n    }\n    else\n    {\n        _2223 = _2214;\n    }\n    if (_2223)\n    {\n        return 1.0;\n    }\n    float _2229 = _2017.x;\n    float _2231;\n    if (_2229 > 0.0)\n    {\n        _2231 = _2229;\n    }\n    else\n    {\n        _2231 = 1.5 * _2097;\n    }\n    float2 param_9 = _2191;\n    float4 param_10 = _2080;\n    float param_11 = _2173 - (_2231 * (1.0 + (0.5 * _2144)));\n    float param_12 = _2097;\n    float param_13 = 1.0;\n    float param_14 = _2085.z * 0.25;\n    float param_15 = (_2097 * fast::min(_2144, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2176, _2085.z);\n    int param_17 = int(_2012.z + 0.5);\n    float param_18 = _2012.w;\n    float _2282 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_rmax, fa_shadow_want, _236, fa_full_shadow_smp, gl_FragCoord, _1208, fa_full_shadow_tex);\n    return mix(1.0, _2282, fade);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float4& coord, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _236, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1208, texture2d<float> fa_full_shadow_tex)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _2743 = fa_light_sample_n(param, param_1, param_2, _236, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _3125 = _2743.color;\n    float _3127 = _2743.shadow;\n    if ((_2743.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _2743.direction;\n        float _2759 = fa_shadow(param_3, param_4, param_5, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _236, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1208, fa_full_shadow_tex);\n        _3127 = _2759;\n        _3125 *= _2759;\n    }\n    else\n    {\n        bool _2770 = _2743.type != 0;\n        bool _2776;\n        if (_2770)\n        {\n            _2776 = _2743.attenuation > 0.0;\n        }\n        else\n        {\n            _2776 = _2770;\n        }\n        if (_2776)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6, _236);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _2743.direction;\n            float _2795 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12, fa_shadow_rmax, fa_shadow_want, _236, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1208, fa_full_shadow_tex);\n            _3127 = _2795;\n            _3125 *= _2795;\n        }\n    }\n    return LightSample{ _2743.direction, _3125, _2743.attenuation, _3127, _2743._distance, _2743.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_apply_fog(thread float3& result, thread const float3& world_pos, constant fa_mesh_fs_params& _236)\n{\n    bool _2808 = _236.fa_fog.w > 0.0;\n    bool _2815;\n    if (!_2808)\n    {\n        _2815 = _236.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _2815 = _2808;\n    }\n    if (_2815)\n    {\n        float3 _2823 = world_pos - _236.fa_camera_pos.xyz;\n        float _2830 = dot(_2823, _236.fa_fog_c.xyz);\n        bool _2834 = _236.fa_fog_c.w > 0.5;\n        float _2835;\n        if (_2834)\n        {\n            _2835 = _2830;\n        }\n        else\n        {\n            _2835 = length(_2823);\n        }\n        float _2847 = _2835 - _236.fa_fog_b.x;\n        if (_2847 > 0.0)\n        {\n            float _2856 = _236.fa_fog.w * _2847;\n            float tau = _2856 * _2856;\n            if (_236.fa_fog_b.y > 0.0)\n            {\n                float _2872;\n                if (_2834)\n                {\n                    _2872 = world_pos.y - (_236.fa_fog_c.y * _2830);\n                }\n                else\n                {\n                    _2872 = _236.fa_camera_pos.y;\n                }\n                float _2893 = mix(_2872, world_pos.y, fast::clamp(_236.fa_fog_b.x / _2835, 0.0, 1.0));\n                float _2897 = world_pos.y - _2893;\n                float _2902 = _2893 - _236.fa_fog_b.z;\n                float _2907 = world_pos.y - _236.fa_fog_b.z;\n                bool _2910 = _2902 <= 0.0;\n                bool _2911 = !_2910;\n                bool _2917;\n                if (_2911)\n                {\n                    _2917 = _236.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _2917 = _2910;\n                }\n                float _2918;\n                if (_2917)\n                {\n                    _2918 = _236.fa_fog_b.y;\n                }\n                else\n                {\n                    _2918 = _236.fa_fog_b.y * exp(-fast::min(_236.fa_fog_b.w * _2902, 80.0));\n                }\n                bool _2945;\n                if (_2911)\n                {\n                    _2945 = _236.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _2945 = _2910;\n                }\n                float _2946;\n                if (_2945)\n                {\n                    _2946 = _236.fa_fog_b.y * _2902;\n                }\n                else\n                {\n                    _2946 = (_236.fa_fog_b.y * (1.0 - exp(-fast::min(_236.fa_fog_b.w * _2902, 80.0)))) / _236.fa_fog_b.w;\n                }\n                bool _2971 = _2907 <= 0.0;\n                bool _2978;\n                if (!_2971)\n                {\n                    _2978 = _236.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _2978 = _2971;\n                }\n                float _2979;\n                if (_2978)\n                {\n                    _2979 = _236.fa_fog_b.y * _2907;\n                }\n                else\n                {\n                    _2979 = (_236.fa_fog_b.y * (1.0 - exp(-fast::min(_236.fa_fog_b.w * _2907, 80.0)))) / _236.fa_fog_b.w;\n                }\n                float _3006;\n                if (abs(_2897) < 0.001000000047497451305389404296875)\n                {\n                    _3006 = _2918;\n                }\n                else\n                {\n                    _3006 = (_2979 - _2946) / _2897;\n                }\n                tau += (_2847 * fast::max(_3006, 0.0));\n            }\n            result = mix(result, _236.fa_fog.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_user_main(thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _236, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1208, texture2d<float> fa_full_shadow_tex, thread float3& v_normal, constant fa_material& _3051, thread float3& v_pos, thread float4& v_shadow, thread float4& fa_frag_color)\n{\n    float3 _3044 = fast::normalize(v_normal);\n    float3 lit = _236.fa_ambient.xyz * _3051.base.xyz;\n    for (int i = 0; i < fa_light_count(_236); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3044;\n        float4 param_3 = v_shadow;\n        LightSample _3076 = fa_light(param, param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _236, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1208, fa_full_shadow_tex);\n        lit += ((_3051.base.xyz * _3076.color) * fast::max(dot(_3044, _3076.direction), 0.0));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _3099 = fa_apply_fog(param_4, param_5, _236);\n    fa_frag_color = float4(_3099, 1.0);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _236 [[buffer(1)]], constant fa_material& _3051 [[buffer(5)]], constant fa_shadows& _1208 [[buffer(7)]], texture2d<float> fa_full_shadow_tex [[texture(0)]], texture2d<float> fa_full_light_tex [[texture(1)]], texture2d<float> fa_full_light_atlas [[texture(2)]], sampler fa_full_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    fa_inst_load();\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    fa_user_main(fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _236, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1208, fa_full_shadow_tex, in.v_normal, _3051, in.v_pos, in.v_shadow, out.fa_frag_color);\n    return out;\n}\n\n",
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
            "inst_name": "_236",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1208",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3051",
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
            "inst_name": "_236",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1208",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3051",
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
