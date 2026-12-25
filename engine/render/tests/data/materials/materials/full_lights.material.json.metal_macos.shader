{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "4022e35dbf2d1707bc1e98639df42bc56b369c625f80d1ebc042ff2dabb0243c",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float4 base;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 v_pos [[user(locn0)]];\n    float3 v_normal [[user(locn1)]];\n    float4 v_shadow [[user(locn2)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(constant fa_mesh_fs_params& _213)\n{\n    return min(int(_213.fa_counts.x), 32);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _213)\n{\n    return li * ((_213.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp)\n{\n    return fa_full_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    return fa_full_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_full_light_atlas.get_width(), fa_full_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _375 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _388 = (c - (ru * hx)) - p;\n        float3 _394 = ru * (2.0 * hx);\n        float _400 = fast::max(dot(_394, _394), 9.9999999392252902907785028219223e-09);\n        float _404 = dot(_388, _394);\n        float t = fast::clamp((-_404) / _400, 0.0, 1.0);\n        if (_375)\n        {\n            float _419 = dot(r, _394);\n            float _425 = _400 - (_419 * _419);\n            if (abs(_425) > (9.9999997473787516355514526367188e-06 * _400))\n            {\n                t = fast::clamp(((dot(r, _388) * _419) - _404) / _425, 0.0, 1.0);\n            }\n        }\n        return (p + _388) + (_394 * t);\n    }\n    float3 q = p;\n    float _457 = dot(r, axis);\n    bool _465;\n    if (_375)\n    {\n        _465 = abs(_457) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _465 = _375;\n    }\n    if (_465)\n    {\n        float _475 = dot(c - p, axis) / _457;\n        if (_475 > 0.0)\n        {\n            q = p + (r * _475);\n        }\n    }\n    float3 _488 = q - c;\n    float2 xy = float2(dot(_488, ru), dot(_488, uu));\n    if (shape > 0.5)\n    {\n        float _503 = length(xy);\n        if (_503 > hx)\n        {\n            xy *= (hx / _503);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _153 = abs(d);\n    float _158 = _153.x;\n    float _161 = _153.y;\n    bool _162 = _158 >= _161;\n    bool _171;\n    if (_162)\n    {\n        _171 = _158 >= _153.z;\n    }\n    else\n    {\n        _171 = _162;\n    }\n    int _172;\n    if (_171)\n    {\n        _172 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _188;\n        if (_161 >= _153.z)\n        {\n            _188 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _188 = (d.z > 0.0) ? 4 : 5;\n        }\n        _172 = _188;\n    }\n    return _172;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_full_light_atlas, sampler fa_env_smp)\n{\n    float _293 = dot(d, right);\n    float _297 = dot(d, up);\n    float _308;\n    if (((_293 * _293) + (_297 * _297)) > 1.0000000133514319600180897396058e-10)\n    {\n        _308 = precise::atan2(_297, _293) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _308 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_308 - floor(_308)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_full_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _213, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _541 = fa_light_base(param, _213);\n    bool _545 = _213.fa_ambient.w > 4.5;\n    int param_1 = _541;\n    float4 _549 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _541 + 1;\n    float4 _554 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float _557 = _554.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _569 = _545 && (_557 > 2.5);\n    fa_light_is_area = _569;\n    bool _571 = _557 < 0.5;\n    float3 l;\n    if (_571)\n    {\n        l = fast::normalize(_549.xyz);\n        if (_545)\n        {\n            int param_3 = _541 + 6;\n            float4 _586 = fa_light_texel(param_3, fa_full_light_tex, fa_full_shadow_smp);\n            if (_586.z > 0.5)\n            {\n                int param_4 = _541 + 4;\n                float4 _596 = fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp);\n                int param_5 = _541 + 5;\n                float4 _601 = fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp);\n                float2 param_6 = _586.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _596.xyz) * _596.w, (-dot(world_pos, _601.xyz)) * _601.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _631 = _549.xyz;\n        float3 _633 = _631 - world_pos;\n        float3 to_light = _633;\n        float _636 = length(_633);\n        float reach = _636;\n        bool front = true;\n        if (_569)\n        {\n            int param_8 = _541 + 7;\n            reach = fast::max(_636 - fa_light_texel(param_8, fa_full_light_tex, fa_full_shadow_smp).w, 0.0);\n            int param_9 = _541 + 4;\n            float4 _660 = fa_light_texel(param_9, fa_full_light_tex, fa_full_shadow_smp);\n            int param_10 = _541 + 5;\n            float4 _665 = fa_light_texel(param_10, fa_full_light_tex, fa_full_shadow_smp);\n            int param_11 = _541 + 6;\n            float4 _670 = fa_light_texel(param_11, fa_full_light_tex, fa_full_shadow_smp);\n            float _671 = _670.w;\n            int param_12 = _541 + 2;\n            float3 _678 = fast::normalize(fa_light_texel(param_12, fa_full_light_tex, fa_full_shadow_smp).xyz);\n            bool _680 = _671 > 1.5;\n            bool _688;\n            if (!_680)\n            {\n                _688 = dot(_678, to_light) < 0.0;\n            }\n            else\n            {\n                _688 = _680;\n            }\n            front = _688;\n            float3 r = float3(0.0);\n            float3 _697 = _213.fa_camera_pos.xyz - world_pos;\n            bool _701 = dot(n, n) > 0.5;\n            bool _709;\n            if (_701)\n            {\n                _709 = dot(_697, _697) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _709 = _701;\n            }\n            if (_709)\n            {\n                r = reflect(-fast::normalize(_697), fast::normalize(n));\n            }\n            float3 param_13 = _631;\n            float3 param_14 = _678;\n            float3 param_15 = _660.xyz;\n            float3 param_16 = _665.xyz;\n            float param_17 = _660.w;\n            float param_18 = _665.w;\n            float param_19 = _671;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _745 = length(to_light);\n        dist = _745;\n        l = to_light / float3(fast::max(_745, 9.9999997473787516355514526367188e-05));\n        float _759 = reach / fast::max(_549.w, 0.001000000047497451305389404296875);\n        float _765 = fast::clamp(1.0 - (_759 * _759), 0.0, 1.0);\n        float _767;\n        if (front)\n        {\n            _767 = _765 * _765;\n        }\n        else\n        {\n            _767 = 0.0;\n        }\n        atten = _767;\n        bool _778 = _557 < 2.5;\n        if ((_557 > 1.5) && _778)\n        {\n            int param_22 = _541 + 2;\n            float4 _786 = fa_light_texel(param_22, fa_full_light_tex, fa_full_shadow_smp);\n            float _796 = _786.w;\n            int param_23 = _541 + 3;\n            float4 _801 = fa_light_texel(param_23, fa_full_light_tex, fa_full_shadow_smp);\n            float _802 = _801.x;\n            float cos_inner = _802;\n            if (_802 > 1.5)\n            {\n                cos_inner = mix(_796, 1.0, 0.25);\n            }\n            atten *= smoothstep(_796, cos_inner, dot(-l, fast::normalize(_786.xyz)));\n        }\n        if (_545 && (_557 < 1.5))\n        {\n            int param_24 = _541 + 6;\n            float4 _826 = fa_light_texel(param_24, fa_full_light_tex, fa_full_shadow_smp);\n            if (_826.z > 0.5)\n            {\n                float3 _834 = -to_light;\n                int param_25 = _541 + 4;\n                int param_26 = _541 + 5;\n                float3 _848 = fa_light_texel(param_25, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _852 = fa_light_texel(param_26, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 _861 = float3(dot(_834, _848), dot(_834, _852), dot(_834, cross(_848, _852)));\n                float3 param_27 = _861;\n                int _865 = fa_cube_face(param_27);\n                int param_28 = _865;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _892 = float2(dot(_861, cross(param_29, param_30)), dot(_861, param_30)) / float2(fast::max(dot(_861, param_29), 9.9999997473787516355514526367188e-05));\n                int _896 = _865 / 3;\n                float2 param_31 = _826.xy + (float2(float(_865 - (_896 * 3)), float(_896)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _892.x), 0.5 - (0.5 * _892.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_full_light_atlas, fa_env_smp);\n            }\n            int param_33 = _541 + 7;\n            float4 _926 = fa_light_texel(param_33, fa_full_light_tex, fa_full_shadow_smp);\n            if (_926.z > 0.5)\n            {\n                int param_34 = _541 + 2;\n                int param_35 = _541 + 4;\n                int param_36 = _541 + 5;\n                float2 param_37 = _926.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_full_light_tex, fa_full_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_full_light_tex, fa_full_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_full_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_545 && _778)\n            {\n                int param_42 = _541 + 6;\n                float4 _973 = fa_light_texel(param_42, fa_full_light_tex, fa_full_shadow_smp);\n                int param_43 = _541 + 7;\n                float4 _978 = fa_light_texel(param_43, fa_full_light_tex, fa_full_shadow_smp);\n                bool _981 = _973.z > 0.5;\n                bool _988;\n                if (!_981)\n                {\n                    _988 = _978.z > 0.5;\n                }\n                else\n                {\n                    _988 = _981;\n                }\n                if (_988)\n                {\n                    int param_44 = _541 + 2;\n                    float4 _995 = fa_light_texel(param_44, fa_full_light_tex, fa_full_shadow_smp);\n                    float3 _999 = fast::normalize(_995.xyz);\n                    int param_45 = _541 + 4;\n                    float4 _1004 = fa_light_texel(param_45, fa_full_light_tex, fa_full_shadow_smp);\n                    int param_46 = _541 + 5;\n                    float4 _1009 = fa_light_texel(param_46, fa_full_light_tex, fa_full_shadow_smp);\n                    if (_981)\n                    {\n                        float3 _1017 = -to_light;\n                        float _1024 = _995.w;\n                        float _1040 = 0.5 / fast::max(dot(_1017, _999) * (sqrt(fast::max(1.0 - (_1024 * _1024), 0.0)) / fast::max(_1024, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _973.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1017, _1004.xyz) * _1040), 0.5 - (dot(_1017, _1009.xyz) * _1040));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_full_light_atlas, fa_env_smp);\n                    }\n                    if (_978.z > 0.5)\n                    {\n                        float2 param_49 = _978.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _999;\n                        float3 param_52 = _1004.xyz;\n                        float3 param_53 = _1009.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_full_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _2533 = _554.xyz * atten;\n    if (_545)\n    {\n        _2533 *= fa_light_tint;\n    }\n    int _1109;\n    if (_571)\n    {\n        _1109 = 0;\n    }\n    else\n    {\n        _1109 = ((_557 > 1.5) && (_557 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _2533, atten, 1.0, dist, _1109 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _1185)\n{\n    float _1175;\n    if (i == 0)\n    {\n        _1175 = _1185.fa_shadow_split.x;\n    }\n    else\n    {\n        float _1191;\n        if (i == 1)\n        {\n            _1191 = _1185.fa_shadow_split.y;\n        }\n        else\n        {\n            float _1199;\n            if (i == 2)\n            {\n                _1199 = _1185.fa_shadow_split.z;\n            }\n            else\n            {\n                _1199 = _1185.fa_shadow_split.w;\n            }\n            _1191 = _1199;\n        }\n        _1175 = _1191;\n    }\n    return _1175;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.sample(fa_full_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_full_shadow_smp, texture2d<float> fa_full_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1232 = fa_shadow_depth(param, param_1, fa_full_shadow_smp, fa_full_shadow_tex);\n    float _1236;\n    if (conv.x < 0.5)\n    {\n        _1236 = _1232;\n    }\n    else\n    {\n        _1236 = (conv.y * conv.z) / (conv.z - (_1232 * (conv.z - conv.y)));\n    }\n    return _1236;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _213, thread float4& gl_FragCoord)\n{\n    float _1136;\n    if (gl_FragCoord.x >= _213.fa_stereo_px.x)\n    {\n        _1136 = _213.fa_stereo_px.x;\n    }\n    else\n    {\n        _1136 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_1136, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _213, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1185, texture2d<float> fa_full_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_full_shadow_smp, fa_full_shadow_tex));\n    }\n    float _1282 = fa_shadow_noise(_213, gl_FragCoord) * 6.283185482025146484375;\n    float2 _1288 = float2(cos(_1282), sin(_1282));\n    float2 dir = _1288;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _1297;\n        if (k < 0.0)\n        {\n            _1297 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _1297 = k;\n        }\n        float _1317 = fast::clamp((_1297 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1337 = sqrt((float(i) + 0.5) * 0.0625) * _1317;\n            float2 param_3 = uv + (dir * (_1185.fa_shadow_bias.zw * _1337));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1351 = fa_shadow_fetch(param_3, param_4, param_5, fa_full_shadow_smp, fa_full_shadow_tex);\n            if (_1351 < (zr - (_1337 * plane)))\n            {\n                sum += _1351;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _1379 = sum / cnt;\n        float _1389;\n        if (k < 0.0)\n        {\n            _1389 = (-k) / fast::max(_1379, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _1389 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _1379, 0.0) * unit) * _1389) / texel_m, 1.5, 16.0);\n        dir = _1288;\n    }\n    float lit = 0.0;\n    int _1416 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1416; i_1++)\n    {\n        float _1435 = sqrt((float(i_1) + 0.5) / float(_1416)) * radius;\n        float2 param_7 = uv + (dir * (_1185.fa_shadow_bias.zw * _1435));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1435 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_full_shadow_smp, fa_full_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1416);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _213, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1185, texture2d<float> fa_full_shadow_tex)\n{\n    float _1481 = fast::max(_1185.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _1486 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _1492 = sqrt(1.0 - (_1486 * _1486));\n    float _1500 = fast::min(_1492 / fast::max(_1486, 0.20000000298023223876953125), 4.0);\n    float _1505;\n    if (_1185.fa_shadow_bias.y > 0.0)\n    {\n        _1505 = _1185.fa_shadow_bias.y;\n    }\n    else\n    {\n        _1505 = 1.5 * _1185.fa_shadow_info[ci].x;\n    }\n    float4 _1530 = _1185.fa_shadow_mat[ci] * float4(world + (n * (_1505 * _1492)), 1.0);\n    float _1537 = _1530.x;\n    bool _1540 = _1537 < _1185.fa_shadow_rect[ci].x;\n    bool _1549;\n    if (!_1540)\n    {\n        _1549 = _1537 > _1185.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _1549 = _1540;\n    }\n    bool _1558;\n    if (!_1549)\n    {\n        _1558 = _1530.y < _1185.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _1558 = _1549;\n    }\n    bool _1567;\n    if (!_1558)\n    {\n        _1567 = _1530.y > _1185.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _1567 = _1558;\n    }\n    bool _1574;\n    if (!_1567)\n    {\n        _1574 = _1530.z > 1.0;\n    }\n    else\n    {\n        _1574 = _1567;\n    }\n    if (_1574)\n    {\n        return -1.0;\n    }\n    float _1582;\n    if (_1185.fa_shadow_bias.x > 0.0)\n    {\n        _1582 = _1185.fa_shadow_bias.x;\n    }\n    else\n    {\n        _1582 = 1.5 * _1185.fa_shadow_info[ci].x;\n    }\n    float2 param = _1530.xy;\n    float4 param_1 = _1185.fa_shadow_rect[ci];\n    float param_2 = _1530.z - ((_1582 * (1.0 + (0.5 * _1500))) / _1481);\n    float param_3 = _1185.fa_shadow_info[ci].x;\n    float param_4 = _1481;\n    float param_5 = _1481 * 0.25;\n    float param_6 = ((_1185.fa_shadow_info[ci].x * fast::min(_1500, 3.0)) * 0.5) / _1481;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_1185.fa_shadow_cfg.z + 0.5);\n    float param_9 = _1185.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _213, fa_full_shadow_smp, gl_FragCoord, _1185, fa_full_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _213, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1185, texture2d<float> fa_full_shadow_tex)\n{\n    if (_213.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _1960 = int(_1185.fa_shadow_cfg.x + 0.5);\n    if (_1960 < 1)\n    {\n        return 1.0;\n    }\n    float _1975 = dot(world - _1185.fa_shadow_eye.xyz, _1185.fa_shadow_fwd.xyz);\n    int param = _1960 - 1;\n    if (_1975 > fa_shadow_split_at(param, _1185))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _1987 = _1960 > 1;\n    bool _1994;\n    if (_1987)\n    {\n        _1994 = _1975 > _1185.fa_shadow_split.x;\n    }\n    else\n    {\n        _1994 = _1987;\n    }\n    if (_1994)\n    {\n        ci = 1;\n    }\n    bool _1998 = _1960 > 2;\n    bool _2005;\n    if (_1998)\n    {\n        _2005 = _1975 > _1185.fa_shadow_split.y;\n    }\n    else\n    {\n        _2005 = _1998;\n    }\n    if (_2005)\n    {\n        ci = 2;\n    }\n    bool _2009 = _1960 > 3;\n    bool _2016;\n    if (_2009)\n    {\n        _2016 = _1975 > _1185.fa_shadow_split.z;\n    }\n    else\n    {\n        _2016 = _2009;\n    }\n    if (_2016)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _2027 = min(_1960, 4);\n    float _2068;\n    for (int c = ci; c < _2027; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2047 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _213, fa_full_shadow_smp, gl_FragCoord, _1185, fa_full_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _2047;\n            break;\n        }\n        if (_2047 < 0.0)\n        {\n            continue;\n        }\n        s = _2047;\n        ci = c;\n        if (_1185.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2068 = fa_shadow_split_at(param_5, _1185);\n            }\n            else\n            {\n                _2068 = _1185.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _2087 = _1185.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _1185) - _2068, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_1975 - (fa_shadow_split_at(param_7, _1185) - _2087)) / _2087, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _2119;\n        if ((ci + 1) < _1960)\n        {\n            _2119 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _2119 = 1.0;\n        }\n        s = mix(s, _2119, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow(thread const float4& coord, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _213, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1185, texture2d<float> fa_full_shadow_tex)\n{\n    float3 param = coord.xyz / float3(coord.w);\n    float3 param_1 = n;\n    float3 param_2 = l;\n    return fa_shadow_sun(param, param_1, param_2, _213, fa_full_shadow_smp, gl_FragCoord, _1185, fa_full_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _213, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _1185, texture2d<float> fa_full_shadow_tex)\n{\n    bool _1640 = _213.fa_pbr.z < 0.5;\n    bool _1647;\n    if (!_1640)\n    {\n        _1647 = _1185.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _1647 = _1640;\n    }\n    if (_1647)\n    {\n        return 1.0;\n    }\n    int param = (int(_1185.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _1660 = fa_light_texel(param, fa_full_light_tex, fa_full_shadow_smp);\n    float _1661 = _1660.x;\n    if (_1661 < 0.0)\n    {\n        return 1.0;\n    }\n    int _1670 = int(_1661 + 0.5);\n    int param_1 = _1670;\n    float4 _1674 = fa_light_texel(param_1, fa_full_light_tex, fa_full_shadow_smp);\n    int param_2 = _1670 + 1;\n    float4 _1679 = fa_light_texel(param_2, fa_full_light_tex, fa_full_shadow_smp);\n    float fade = 1.0;\n    float _1682 = _1674.y;\n    if (_1682 > 0.0)\n    {\n        float _1699 = 1.0 - smoothstep(0.75 * _1682, _1682, length(world - _1185.fa_shadow_eye.xyz));\n        fade = _1699;\n        if (_1699 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_1674.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _1723 = (_1670 + 2) + (face * 6);\n    int param_4 = _1723;\n    int param_5 = _1723 + 1;\n    int param_6 = _1723 + 3;\n    float4 _1737 = fa_light_texel(param_6, fa_full_light_tex, fa_full_shadow_smp);\n    int param_7 = _1723 + 4;\n    float4 _1742 = fa_light_texel(param_7, fa_full_light_tex, fa_full_shadow_smp);\n    int param_8 = _1723 + 5;\n    float4 _1747 = fa_light_texel(param_8, fa_full_light_tex, fa_full_shadow_smp);\n    float _1759 = _1747.x * fast::max(dot(_1737, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _1764 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _1787 = fast::clamp(dot(n, _1737.xyz), -1.0, 1.0);\n    float _1806 = fast::min(sqrt(1.0 - (_1787 * _1787)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_1737, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _1809 = _1679.y;\n    float _1811;\n    if (_1809 > 0.0)\n    {\n        _1811 = _1809;\n    }\n    else\n    {\n        _1811 = 1.5 * _1759;\n    }\n    float4 _1831 = float4(world + (n * (_1811 * sqrt(1.0 - (_1764 * _1764)))), 1.0);\n    float _1835 = dot(_1737, _1831);\n    float _1838 = _1747.y;\n    if (_1835 < _1838)\n    {\n        return 1.0;\n    }\n    float2 _1853 = float2(dot(fa_light_texel(param_4, fa_full_light_tex, fa_full_shadow_smp), _1831), dot(fa_light_texel(param_5, fa_full_light_tex, fa_full_shadow_smp), _1831)) / float2(_1835);\n    float _1855 = _1853.x;\n    bool _1858 = _1855 < _1742.x;\n    bool _1867;\n    if (!_1858)\n    {\n        _1867 = _1855 > _1742.z;\n    }\n    else\n    {\n        _1867 = _1858;\n    }\n    bool _1876;\n    if (!_1867)\n    {\n        _1876 = _1853.y < _1742.y;\n    }\n    else\n    {\n        _1876 = _1867;\n    }\n    bool _1885;\n    if (!_1876)\n    {\n        _1885 = _1853.y > _1742.w;\n    }\n    else\n    {\n        _1885 = _1876;\n    }\n    if (_1885)\n    {\n        return 1.0;\n    }\n    float _1891 = _1679.x;\n    float _1893;\n    if (_1891 > 0.0)\n    {\n        _1893 = _1891;\n    }\n    else\n    {\n        _1893 = 1.5 * _1759;\n    }\n    float2 param_9 = _1853;\n    float4 param_10 = _1742;\n    float param_11 = _1835 - (_1893 * (1.0 + (0.5 * _1806)));\n    float param_12 = _1759;\n    float param_13 = 1.0;\n    float param_14 = _1747.z * 0.25;\n    float param_15 = (_1759 * fast::min(_1806, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _1838, _1747.z);\n    int param_17 = int(_1674.z + 0.5);\n    float param_18 = _1674.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _213, fa_full_shadow_smp, gl_FragCoord, _1185, fa_full_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float4& coord, constant fa_mesh_fs_params& _213, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1185, texture2d<float> fa_full_shadow_tex)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _2164 = fa_light_sample_n(param, param_1, param_2, _213, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _2546 = _2164.color;\n    float _2548 = _2164.shadow;\n    if ((_2164.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _2164.direction;\n        float _2180 = fa_shadow(param_3, param_4, param_5, _213, fa_full_shadow_smp, gl_FragCoord, _1185, fa_full_shadow_tex);\n        _2548 = _2180;\n        _2546 *= _2180;\n    }\n    else\n    {\n        bool _2191 = _2164.type != 0;\n        bool _2197;\n        if (_2191)\n        {\n            _2197 = _2164.attenuation > 0.0;\n        }\n        else\n        {\n            _2197 = _2191;\n        }\n        if (_2197)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6, _213);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7, fa_full_light_tex, fa_full_shadow_smp).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _2164.direction;\n            float _2216 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12, _213, fa_full_light_tex, fa_full_shadow_smp, gl_FragCoord, _1185, fa_full_shadow_tex);\n            _2548 = _2216;\n            _2546 *= _2216;\n        }\n    }\n    return LightSample{ _2164.direction, _2546, _2164.attenuation, _2548, _2164._distance, _2164.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_apply_fog(thread float3& result, thread const float3& world_pos, constant fa_mesh_fs_params& _213)\n{\n    bool _2229 = _213.fa_fog.w > 0.0;\n    bool _2236;\n    if (!_2229)\n    {\n        _2236 = _213.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _2236 = _2229;\n    }\n    if (_2236)\n    {\n        float3 _2244 = world_pos - _213.fa_camera_pos.xyz;\n        float _2251 = dot(_2244, _213.fa_fog_c.xyz);\n        bool _2255 = _213.fa_fog_c.w > 0.5;\n        float _2256;\n        if (_2255)\n        {\n            _2256 = _2251;\n        }\n        else\n        {\n            _2256 = length(_2244);\n        }\n        float _2268 = _2256 - _213.fa_fog_b.x;\n        if (_2268 > 0.0)\n        {\n            float _2277 = _213.fa_fog.w * _2268;\n            float tau = _2277 * _2277;\n            if (_213.fa_fog_b.y > 0.0)\n            {\n                float _2293;\n                if (_2255)\n                {\n                    _2293 = world_pos.y - (_213.fa_fog_c.y * _2251);\n                }\n                else\n                {\n                    _2293 = _213.fa_camera_pos.y;\n                }\n                float _2314 = mix(_2293, world_pos.y, fast::clamp(_213.fa_fog_b.x / _2256, 0.0, 1.0));\n                float _2318 = world_pos.y - _2314;\n                float _2323 = _2314 - _213.fa_fog_b.z;\n                float _2328 = world_pos.y - _213.fa_fog_b.z;\n                bool _2331 = _2323 <= 0.0;\n                bool _2332 = !_2331;\n                bool _2338;\n                if (_2332)\n                {\n                    _2338 = _213.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _2338 = _2331;\n                }\n                float _2339;\n                if (_2338)\n                {\n                    _2339 = _213.fa_fog_b.y;\n                }\n                else\n                {\n                    _2339 = _213.fa_fog_b.y * exp(-fast::min(_213.fa_fog_b.w * _2323, 80.0));\n                }\n                bool _2366;\n                if (_2332)\n                {\n                    _2366 = _213.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _2366 = _2331;\n                }\n                float _2367;\n                if (_2366)\n                {\n                    _2367 = _213.fa_fog_b.y * _2323;\n                }\n                else\n                {\n                    _2367 = (_213.fa_fog_b.y * (1.0 - exp(-fast::min(_213.fa_fog_b.w * _2323, 80.0)))) / _213.fa_fog_b.w;\n                }\n                bool _2392 = _2328 <= 0.0;\n                bool _2399;\n                if (!_2392)\n                {\n                    _2399 = _213.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _2399 = _2392;\n                }\n                float _2400;\n                if (_2399)\n                {\n                    _2400 = _213.fa_fog_b.y * _2328;\n                }\n                else\n                {\n                    _2400 = (_213.fa_fog_b.y * (1.0 - exp(-fast::min(_213.fa_fog_b.w * _2328, 80.0)))) / _213.fa_fog_b.w;\n                }\n                float _2427;\n                if (abs(_2318) < 0.001000000047497451305389404296875)\n                {\n                    _2427 = _2339;\n                }\n                else\n                {\n                    _2427 = (_2400 - _2367) / _2318;\n                }\n                tau += (_2268 * fast::max(_2427, 0.0));\n            }\n            result = mix(result, _213.fa_fog.xyz, float3(fast::clamp(1.0 - exp(-fast::clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n        }\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_user_main(constant fa_mesh_fs_params& _213, texture2d<float> fa_full_light_tex, sampler fa_full_shadow_smp, texture2d<float> fa_full_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _1185, texture2d<float> fa_full_shadow_tex, thread float3& v_normal, constant fa_material& _2472, thread float3& v_pos, thread float4& v_shadow, thread float4& fa_frag_color)\n{\n    float3 _2465 = fast::normalize(v_normal);\n    float3 lit = _213.fa_ambient.xyz * _2472.base.xyz;\n    for (int i = 0; i < fa_light_count(_213); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _2465;\n        float4 param_3 = v_shadow;\n        LightSample _2497 = fa_light(param, param_1, param_2, param_3, _213, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1185, fa_full_shadow_tex);\n        lit += ((_2472.base.xyz * _2497.color) * fast::max(dot(_2465, _2497.direction), 0.0));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _2520 = fa_apply_fog(param_4, param_5, _213);\n    fa_frag_color = float4(_2520, 1.0);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _213 [[buffer(1)]], constant fa_material& _2472 [[buffer(5)]], constant fa_shadows& _1185 [[buffer(7)]], texture2d<float> fa_full_shadow_tex [[texture(0)]], texture2d<float> fa_full_light_tex [[texture(1)]], texture2d<float> fa_full_light_atlas [[texture(2)]], sampler fa_full_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    fa_inst_load();\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    fa_user_main(_213, fa_full_light_tex, fa_full_shadow_smp, fa_full_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _1185, fa_full_shadow_tex, in.v_normal, _2472, in.v_pos, in.v_shadow, out.fa_frag_color);\n    return out;\n}\n\n",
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
            "inst_name": "_213",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1185",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_2472",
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
            "inst_name": "_213",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1185",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_2472",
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
