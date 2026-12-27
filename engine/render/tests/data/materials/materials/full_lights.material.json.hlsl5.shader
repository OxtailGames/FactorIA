{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7409a7a44a19444c72eae37b014840233d29666d160a955fd5eefc798b7eb99b",
  "slang": "hlsl5",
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
      "vs": "cbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _177_fa_view_proj : packoffset(c0);\n    row_major float4x4 _177_fa_light_vp : packoffset(c4);\n    float4 _177_fa_uv_scale : packoffset(c8);\n    float4 _177_fa_time : packoffset(c9);\n    float4 _177_fa_lm_so : packoffset(c10);\n    float4 _177_fa_retro : packoffset(c11);\n    float4 _177_fa_weather : packoffset(c12);\n    float4 _177_fa_weather2 : packoffset(c13);\n    float4 _177_fa_wind_a : packoffset(c14);\n    float4 _177_fa_wind_b : packoffset(c15);\n    row_major float4x4 _177_fa_view_proj_r : packoffset(c16);\n    float4 _177_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 v_pos;\nstatic float3 v_normal;\nstatic float3 fa_normal;\nstatic float4 v_shadow;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_tangent;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4x4 fa_model;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _49 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_49 >> 16) & 255), float((_49 >> 8) & 255), float(_49 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat3 fa_world_position(float3 p)\n{\n    return mul(float4(p, 1.0f), fa_model).xyz;\n}\n\nfloat3 fa_world_direction(float3 n)\n{\n    float3 _111 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_111 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _111) < 0.0f) ? (-1.0f) : 1.0f));\n}\n\nfloat4 fa_shadow_coord(float3 world)\n{\n    return float4(world, 1.0f);\n}\n\nvoid fa_user_main()\n{\n    float3 param = fa_position;\n    float3 _157 = fa_world_position(param);\n    v_pos = _157;\n    float3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    float3 param_2 = _157;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = mul(float4(_157, 1.0f), _177_fa_view_proj);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    fa_model = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_tangent = stage_input.fa_tangent;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.v_pos = v_pos;\n    stage_output.v_normal = v_normal;\n    stage_output.v_shadow = v_shadow;\n    return stage_output;\n}\n",
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _343_fa_camera_pos : packoffset(c0);\n    float4 _343_fa_ambient : packoffset(c1);\n    float4 _343_fa_base_color : packoffset(c2);\n    float4 _343_fa_emissive : packoffset(c3);\n    float4 _343_fa_model_emissive : packoffset(c4);\n    float4 _343_fa_pbr : packoffset(c5);\n    float4 _343_fa_maps : packoffset(c6);\n    float4 _343_fa_fog : packoffset(c7);\n    float4 _343_fa_fog_b : packoffset(c8);\n    float4 _343_fa_fog_c : packoffset(c9);\n    float4 _343_fa_counts : packoffset(c10);\n    float4 _343_fa_env_sky : packoffset(c11);\n    float4 _343_fa_env_horizon : packoffset(c12);\n    float4 _343_fa_time : packoffset(c13);\n    float4 _343_fa_cl_vpx : packoffset(c14);\n    float4 _343_fa_cl_vpy : packoffset(c15);\n    float4 _343_fa_cl_vpw : packoffset(c16);\n    float4 _343_fa_cl_fwd : packoffset(c17);\n    float4 _343_fa_cl_grid : packoffset(c18);\n    float4 _343_fa_cl_info : packoffset(c19);\n    float4 _343_fa_layers_a : packoffset(c20);\n    float4 _343_fa_layers_b : packoffset(c21);\n    float4 _343_fa_layers_c : packoffset(c22);\n    float4 _343_fa_layers_d : packoffset(c23);\n    float4 _343_fa_ct_a : packoffset(c24);\n    float4 _343_fa_ct_b : packoffset(c25);\n    float4 _343_fa_ct_vpx : packoffset(c26);\n    float4 _343_fa_ct_vpy : packoffset(c27);\n    float4 _343_fa_ct_vpw : packoffset(c28);\n    float4 _343_fa_ct_fwd : packoffset(c29);\n    float4 _343_fa_tr_a : packoffset(c30);\n    float4 _343_fa_tr_b : packoffset(c31);\n    float4 _343_fa_probe_sh[9] : packoffset(c32);\n    float4 _343_fa_atlas : packoffset(c41);\n    float4 _343_fa_rpa_tile : packoffset(c42);\n    float4 _343_fa_rpa_pos : packoffset(c43);\n    float4 _343_fa_rpa_bx : packoffset(c44);\n    float4 _343_fa_rpa_by : packoffset(c45);\n    float4 _343_fa_rpa_bz : packoffset(c46);\n    float4 _343_fa_rpb_tile : packoffset(c47);\n    float4 _343_fa_rpb_pos : packoffset(c48);\n    float4 _343_fa_rpb_bx : packoffset(c49);\n    float4 _343_fa_rpb_by : packoffset(c50);\n    float4 _343_fa_rpb_bz : packoffset(c51);\n    float4 _343_fa_gi : packoffset(c52);\n    float4 _343_fa_gi_px : packoffset(c53);\n    float4 _343_fa_retro : packoffset(c54);\n    float4 _343_fa_retro_b : packoffset(c55);\n    float4 _343_fa_layers_e : packoffset(c56);\n    float4 _343_fa_layers_f : packoffset(c57);\n    float4 _343_fa_leaf_a : packoffset(c58);\n    float4 _343_fa_leaf_b : packoffset(c59);\n    float4 _343_fa_weather : packoffset(c60);\n    float4 _343_fa_weather2 : packoffset(c61);\n    float4 _343_fa_weather3 : packoffset(c62);\n    float4 _343_fa_weather4 : packoffset(c63);\n    float4 _343_fa_camera_pos_r : packoffset(c64);\n    float4 _343_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1317_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1317_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1317_fa_shadow_info[4] : packoffset(c20);\n    float4 _1317_fa_shadow_split : packoffset(c24);\n    float4 _1317_fa_shadow_cfg : packoffset(c25);\n    float4 _1317_fa_shadow_bias : packoffset(c26);\n    float4 _1317_fa_shadow_eye : packoffset(c27);\n    float4 _1317_fa_shadow_fwd : packoffset(c28);\n    float4 _1317_fa_shadow_lcfg : packoffset(c29);\n    float4 _1317_fa_vsm_win[12] : packoffset(c30);\n    float4 _1317_fa_vsm_ax : packoffset(c42);\n    float4 _1317_fa_vsm_ay : packoffset(c43);\n    float4 _1317_fa_vsm_az : packoffset(c44);\n    float4 _1317_fa_vsm_sel : packoffset(c45);\n    float4 _1317_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _3905_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_light_tex : register(t1);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_343_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_343_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _384_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _384_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _505 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _518 = (c - (ru * hx)) - p;\n        float3 _524 = ru * (2.0f * hx);\n        float _530 = max(dot(_524, _524), 9.9999999392252902907785028219223e-09f);\n        float _534 = dot(_518, _524);\n        float t = clamp((-_534) / _530, 0.0f, 1.0f);\n        if (_505)\n        {\n            float _549 = dot(r, _524);\n            float _555 = _530 - (_549 * _549);\n            if (abs(_555) > (9.9999997473787516355514526367188e-06f * _530))\n            {\n                t = clamp(((dot(r, _518) * _549) - _534) / _555, 0.0f, 1.0f);\n            }\n        }\n        return (p + _518) + (_524 * t);\n    }\n    float3 q = p;\n    float _587 = dot(r, axis);\n    bool _595;\n    if (_505)\n    {\n        _595 = abs(_587) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _595 = _505;\n    }\n    if (_595)\n    {\n        float _605 = dot(c - p, axis) / _587;\n        if (_605 > 0.0f)\n        {\n            q = p + (r * _605);\n        }\n    }\n    float3 _618 = q - c;\n    float2 xy = float2(dot(_618, ru), dot(_618, uu));\n    if (shape > 0.5f)\n    {\n        float _633 = length(xy);\n        if (_633 > hx)\n        {\n            xy *= (hx / _633);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _210 = abs(d);\n    float _214 = _210.x;\n    float _217 = _210.y;\n    bool _218 = _214 >= _217;\n    bool _227;\n    if (_218)\n    {\n        _227 = _214 >= _210.z;\n    }\n    else\n    {\n        _227 = _218;\n    }\n    int _228;\n    if (_227)\n    {\n        _228 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _243;\n        if (_217 >= _210.z)\n        {\n            _243 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _243 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _228 = _243;\n    }\n    return _228;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _423 = dot(d, right);\n    float _427 = dot(d, up);\n    float _438;\n    if (((_423 * _423) + (_427 * _427)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _438 = atan2(_427, _423) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _438 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_438 - floor(_438)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _671 = fa_light_base(param);\n    bool _675 = _343_fa_ambient.w > 4.5f;\n    int param_1 = _671;\n    float4 _679 = fa_light_texel(param_1);\n    int param_2 = _671 + 1;\n    float4 _684 = fa_light_texel(param_2);\n    float _687 = _684.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _699 = _675 && (_687 > 2.5f);\n    fa_light_is_area = _699;\n    bool _701 = _687 < 0.5f;\n    float3 l;\n    if (_701)\n    {\n        l = normalize(_679.xyz);\n        if (_675)\n        {\n            int param_3 = _671 + 6;\n            float4 _716 = fa_light_texel(param_3);\n            if (_716.z > 0.5f)\n            {\n                int param_4 = _671 + 4;\n                float4 _726 = fa_light_texel(param_4);\n                int param_5 = _671 + 5;\n                float4 _731 = fa_light_texel(param_5);\n                float2 param_6 = _716.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _726.xyz) * _726.w, (-dot(world_pos, _731.xyz)) * _731.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _761 = _679.xyz;\n        float3 _763 = _761 - world_pos;\n        float3 to_light = _763;\n        float _766 = length(_763);\n        float reach = _766;\n        bool front = true;\n        if (_699)\n        {\n            int param_8 = _671 + 7;\n            reach = max(_766 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _671 + 4;\n            float4 _790 = fa_light_texel(param_9);\n            int param_10 = _671 + 5;\n            float4 _795 = fa_light_texel(param_10);\n            int param_11 = _671 + 6;\n            float4 _800 = fa_light_texel(param_11);\n            float _801 = _800.w;\n            int param_12 = _671 + 2;\n            float3 _808 = normalize(fa_light_texel(param_12).xyz);\n            bool _810 = _801 > 1.5f;\n            bool _818;\n            if (!_810)\n            {\n                _818 = dot(_808, to_light) < 0.0f;\n            }\n            else\n            {\n                _818 = _810;\n            }\n            front = _818;\n            float3 r = 0.0f.xxx;\n            float3 _827 = _343_fa_camera_pos.xyz - world_pos;\n            bool _831 = dot(n, n) > 0.5f;\n            bool _839;\n            if (_831)\n            {\n                _839 = dot(_827, _827) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _839 = _831;\n            }\n            if (_839)\n            {\n                r = reflect(-normalize(_827), normalize(n));\n            }\n            float3 param_13 = _761;\n            float3 param_14 = _808;\n            float3 param_15 = _790.xyz;\n            float3 param_16 = _795.xyz;\n            float param_17 = _790.w;\n            float param_18 = _795.w;\n            float param_19 = _801;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _875 = length(to_light);\n        dist = _875;\n        l = to_light / max(_875, 9.9999997473787516355514526367188e-05f).xxx;\n        float _889 = reach / max(_679.w, 0.001000000047497451305389404296875f);\n        float _895 = clamp(1.0f - (_889 * _889), 0.0f, 1.0f);\n        float _897;\n        if (front)\n        {\n            _897 = _895 * _895;\n        }\n        else\n        {\n            _897 = 0.0f;\n        }\n        atten = _897;\n        bool _908 = _687 < 2.5f;\n        if ((_687 > 1.5f) && _908)\n        {\n            int param_22 = _671 + 2;\n            float4 _916 = fa_light_texel(param_22);\n            float _926 = _916.w;\n            int param_23 = _671 + 3;\n            float4 _931 = fa_light_texel(param_23);\n            float _932 = _931.x;\n            float cos_inner = _932;\n            if (_932 > 1.5f)\n            {\n                cos_inner = lerp(_926, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_926, cos_inner, dot(-l, normalize(_916.xyz)));\n        }\n        if (_675 && (_687 < 1.5f))\n        {\n            int param_24 = _671 + 6;\n            float4 _956 = fa_light_texel(param_24);\n            if (_956.z > 0.5f)\n            {\n                float3 _964 = -to_light;\n                int param_25 = _671 + 4;\n                int param_26 = _671 + 5;\n                float3 _978 = fa_light_texel(param_25).xyz;\n                float3 _982 = fa_light_texel(param_26).xyz;\n                float3 _991 = float3(dot(_964, _978), dot(_964, _982), dot(_964, cross(_978, _982)));\n                float3 param_27 = _991;\n                int _995 = fa_cube_face(param_27);\n                int param_28 = _995;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1022 = float2(dot(_991, cross(param_29, param_30)), dot(_991, param_30)) / max(dot(_991, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1026 = _995 / 3;\n                float2 param_31 = _956.xy + (float2(float(_995 - (_1026 * 3)), float(_1026)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1022.x), 0.5f - (0.5f * _1022.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _671 + 7;\n            float4 _1056 = fa_light_texel(param_33);\n            if (_1056.z > 0.5f)\n            {\n                int param_34 = _671 + 2;\n                int param_35 = _671 + 4;\n                int param_36 = _671 + 5;\n                float2 param_37 = _1056.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_675 && _908)\n            {\n                int param_42 = _671 + 6;\n                float4 _1103 = fa_light_texel(param_42);\n                int param_43 = _671 + 7;\n                float4 _1108 = fa_light_texel(param_43);\n                bool _1111 = _1103.z > 0.5f;\n                bool _1118;\n                if (!_1111)\n                {\n                    _1118 = _1108.z > 0.5f;\n                }\n                else\n                {\n                    _1118 = _1111;\n                }\n                if (_1118)\n                {\n                    int param_44 = _671 + 2;\n                    float4 _1125 = fa_light_texel(param_44);\n                    float3 _1129 = normalize(_1125.xyz);\n                    int param_45 = _671 + 4;\n                    float4 _1134 = fa_light_texel(param_45);\n                    int param_46 = _671 + 5;\n                    float4 _1139 = fa_light_texel(param_46);\n                    if (_1111)\n                    {\n                        float3 _1147 = -to_light;\n                        float _1154 = _1125.w;\n                        float _1170 = 0.5f / max(dot(_1147, _1129) * (sqrt(max(1.0f - (_1154 * _1154), 0.0f)) / max(_1154, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1103.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1147, _1134.xyz) * _1170), 0.5f - (dot(_1147, _1139.xyz) * _1170));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1108.z > 0.5f)\n                    {\n                        float2 param_49 = _1108.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1129;\n                        float3 param_52 = _1134.xyz;\n                        float3 param_53 = _1139.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _3966 = _684.xyz * atten;\n    if (_675)\n    {\n        _3966 *= fa_light_tint;\n    }\n    int _1239;\n    if (_701)\n    {\n        _1239 = 0;\n    }\n    else\n    {\n        _1239 = ((_687 > 1.5f) && (_687 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _3977 = { l, _3966, atten, 1.0f, dist, _1239 };\n    return _3977;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1305;\n    if (i == 0)\n    {\n        _1305 = _1317_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1323;\n        if (i == 1)\n        {\n            _1323 = _1317_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1331;\n            if (i == 2)\n            {\n                _1331 = _1317_fa_shadow_split.z;\n            }\n            else\n            {\n                _1331 = _1317_fa_shadow_split.w;\n            }\n            _1323 = _1331;\n        }\n        _1305 = _1323;\n    }\n    return _1305;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_1317_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _1772 = fa_vsm_texel(param);\n    int _1775 = entry & 3;\n    float _1778;\n    if (_1775 == 0)\n    {\n        _1778 = _1772.x;\n    }\n    else\n    {\n        float _1786;\n        if (_1775 == 1)\n        {\n            _1786 = _1772.y;\n        }\n        else\n        {\n            float _1794;\n            if (_1775 == 2)\n            {\n                _1794 = _1772.z;\n            }\n            else\n            {\n                _1794 = _1772.w;\n            }\n            _1786 = _1794;\n        }\n        _1778 = _1786;\n    }\n    return _1778;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _1821 = 0.125f * exp2(float(level));\n    float _1827 = exp2(float(got - level));\n    float _1850 = _1821 * _1827;\n    return float4(_1317_fa_vsm_win[got].xy + (floor((page + floor(((_1317_fa_vsm_win[level].xy - _1317_fa_vsm_win[got].xy) / _1821.xx) + 0.5f.xx)) / _1827.xx) * _1850), _1850, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _1869 = 0.125f * exp2(float(level));\n    float2 _1878 = floor((at - _1317_fa_vsm_win[level].xy) / _1869.xx);\n    float _1880 = _1878.x;\n    bool _1881 = _1880 < 0.0f;\n    bool _1888;\n    if (!_1881)\n    {\n        _1888 = _1878.y < 0.0f;\n    }\n    else\n    {\n        _1888 = _1881;\n    }\n    bool _1895;\n    if (!_1888)\n    {\n        _1895 = _1880 >= 64.0f;\n    }\n    else\n    {\n        _1895 = _1888;\n    }\n    bool _1902;\n    if (!_1895)\n    {\n        _1902 = _1878.y >= 64.0f;\n    }\n    else\n    {\n        _1902 = _1895;\n    }\n    if (_1902)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _1919 = (int2(_1317_fa_vsm_win[level].zw + 0.5f.xx) + int2(_1878)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_1919.y * 64) + _1919.x;\n    float _1931 = fa_vsm_entry(param, param_1);\n    if (_1931 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _1945 = (int(_1931 + 0.5f) >> 14) & 15;\n    if (_1945 != level)\n    {\n        int param_2 = level;\n        int param_3 = _1945;\n        float2 param_4 = _1878;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _1931);\n    }\n    return float4(_1317_fa_vsm_win[level].xy + (_1878 * _1869), _1869, _1931);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _1982 = int(found.w + 0.5f);\n    int _1990 = (_1982 & 16383) - 1;\n    int _1996 = int(_1317_fa_vsm_az.w + 0.5f);\n    float _2000 = found.z * 0.0078125f;\n    float _2005;\n    if (_1317_fa_shadow_bias.y > 0.0f)\n    {\n        _2005 = _1317_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2005 = found.z * 0.01171875f;\n    }\n    float _2018 = _2005 * b.z;\n    int _2044 = _1990 / _1996;\n    float2 _2055 = float2(float(_1990 - (_2044 * _1996)), float(_2044)) * 136.0f;\n    uv = ((_2055 + 4.0f.xx) + clamp((((a.xy + (a.zw * _2018)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1317_fa_vsm_atlas.xy;\n    rect = float4((_2055 + 0.5f.xx) / _1317_fa_vsm_atlas.xy, (_2055 + 135.5f.xx) / _1317_fa_vsm_atlas.xy);\n    float _2089 = max(_1317_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _2094;\n    if (_1317_fa_shadow_bias.x > 0.0f)\n    {\n        _2094 = _1317_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2094 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _2018)) - _1317_fa_vsm_ax.w) * _1317_fa_vsm_ay.w, 0.0f, 1.0f) - ((_2094 * (1.0f + (0.5f * b.w))) / _2089), _2000, _2089, ((_2000 * min(b.w, 3.0f)) * 0.5f) / _2089);\n    fa_vsm_fresh = float(_1982 >> 18);\n    return (_1982 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _1618 = max(_1317_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _1623 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1629 = sqrt(1.0f - (_1623 * _1623));\n    float _1637 = min(_1629 / max(_1623, 0.20000000298023223876953125f), 4.0f);\n    float _1642;\n    if (_1317_fa_shadow_bias.y > 0.0f)\n    {\n        _1642 = _1317_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1642 = 1.5f * _1317_fa_shadow_info[ci].x;\n    }\n    float4 _1667 = mul(float4(world + (n * (_1642 * _1629)), 1.0f), _1317_fa_shadow_mat[ci]);\n    rect = _1317_fa_shadow_rect[ci];\n    uv = _1667.xy;\n    z = 0.0f.xxxx;\n    float _1676 = _1667.x;\n    bool _1679 = _1676 < rect.x;\n    bool _1688;\n    if (!_1679)\n    {\n        _1688 = _1676 > rect.z;\n    }\n    else\n    {\n        _1688 = _1679;\n    }\n    bool _1697;\n    if (!_1688)\n    {\n        _1697 = _1667.y < rect.y;\n    }\n    else\n    {\n        _1697 = _1688;\n    }\n    bool _1706;\n    if (!_1697)\n    {\n        _1706 = _1667.y > rect.w;\n    }\n    else\n    {\n        _1706 = _1697;\n    }\n    bool _1713;\n    if (!_1706)\n    {\n        _1713 = _1667.z > 1.0f;\n    }\n    else\n    {\n        _1713 = _1706;\n    }\n    if (_1713)\n    {\n        return false;\n    }\n    float _1722;\n    if (_1317_fa_shadow_bias.x > 0.0f)\n    {\n        _1722 = _1317_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1722 = 1.5f * _1317_fa_shadow_info[ci].x;\n    }\n    z = float4(_1667.z - ((_1722 * (1.0f + (0.5f * _1637))) / _1618), _1317_fa_shadow_info[ci].x, _1618, ((_1317_fa_shadow_info[ci].x * min(_1637, 3.0f)) * 0.5f) / _1618);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1364 = fa_shadow_depth(param, param_1);\n    float _1368;\n    if (conv.x < 0.5f)\n    {\n        _1368 = _1364;\n    }\n    else\n    {\n        _1368 = (conv.y * conv.z) / (conv.z - (_1364 * (conv.z - conv.y)));\n    }\n    return _1368;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1266;\n    if (gl_FragCoord.x >= _343_fa_stereo_px.x)\n    {\n        _1266 = _343_fa_stereo_px.x;\n    }\n    else\n    {\n        _1266 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1266, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1414 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1420 = float2(cos(_1414), sin(_1414));\n    float2 dir = _1420;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1429;\n        if (k < 0.0f)\n        {\n            _1429 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1429 = k;\n        }\n        float _1453 = clamp((_1429 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1472 = sqrt((float(i) + 0.5f) * 0.0625f) * _1453;\n            float2 param_3 = uv + (dir * (_1317_fa_shadow_bias.zw * _1472));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1486 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1486 < (zr - (_1472 * plane)))\n            {\n                sum += _1486;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1514 = sum / cnt;\n        float _1524;\n        if (k < 0.0f)\n        {\n            _1524 = (-k) / max(_1514, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1524 = k;\n        }\n        fa_shadow_want = ((max(zr - _1514, 0.0f) * unit) * _1524) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _1420;\n    }\n    float lit = 0.0f;\n    int _1553 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1553; i_1++)\n    {\n        float _1572 = sqrt((float(i_1) + 0.5f) / float(_1553)) * radius;\n        float2 param_7 = uv + (dir * (_1317_fa_shadow_bias.zw * _1572));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1572 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1553);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_343_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3076 = int(_1317_fa_shadow_cfg.x + 0.5f);\n    if (_3076 < 1)\n    {\n        return 1.0f;\n    }\n    bool _3085 = _1317_fa_shadow_lcfg.y > 0.5f;\n    float _3095 = dot(world - _1317_fa_shadow_eye.xyz, _1317_fa_shadow_fwd.xyz);\n    float _3098;\n    if (_3085)\n    {\n        _3098 = _1317_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3076 - 1;\n        _3098 = fa_shadow_split_at(param);\n    }\n    if (_3095 > _3098)\n    {\n        return 1.0f;\n    }\n    int _3120 = int(_1317_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3085)\n    {\n        int _3137 = int(_1317_fa_vsm_sel.w + 0.5f);\n        float _3152 = log2(max(((_1317_fa_vsm_sel.x * _3095) + _1317_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _1317_fa_vsm_sel.z;\n        int _3157 = clamp(int(floor(_3152)), 0, _3137);\n        own = _3157;\n        if (((_1317_fa_shadow_cfg.y > 0.0f) && (_3152 > 0.0f)) && (_3157 < _3137))\n        {\n            t = clamp((frac(_3152) - (1.0f - _1317_fa_shadow_cfg.y)) / _1317_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _3182 = (_3120 == 2) && (own < _3137);\n        wide = _3182;\n        int _3184;\n        if (_3182)\n        {\n            _3184 = min((own + 2), _3137);\n        }\n        else\n        {\n            _3184 = own;\n        }\n        m = _3184;\n        end = _3137 + 1;\n        tries = _3137 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _3200 = _3076 > 1;\n        bool _3207;\n        if (_3200)\n        {\n            _3207 = _3095 > _1317_fa_shadow_split.x;\n        }\n        else\n        {\n            _3207 = _3200;\n        }\n        if (_3207)\n        {\n            m = 1;\n        }\n        bool _3211 = _3076 > 2;\n        bool _3218;\n        if (_3211)\n        {\n            _3218 = _3095 > _1317_fa_shadow_split.y;\n        }\n        else\n        {\n            _3218 = _3211;\n        }\n        if (_3218)\n        {\n            m = 2;\n        }\n        bool _3222 = _3076 > 3;\n        bool _3229;\n        if (_3222)\n        {\n            _3229 = _3095 > _1317_fa_shadow_split.z;\n        }\n        else\n        {\n            _3229 = _3222;\n        }\n        if (_3229)\n        {\n            m = 3;\n        }\n        int _3233 = min(_3076, 4);\n        end = _3233;\n        tries = _3233;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_3085)\n    {\n        pa = float4(dot(world, _1317_fa_vsm_ax.xyz), dot(world, _1317_fa_vsm_ay.xyz), dot(n, _1317_fa_vsm_ax.xyz), dot(n, _1317_fa_vsm_ay.xyz));\n        float _3269 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _3275 = sqrt(1.0f - (_3269 * _3269));\n        pb = float4(dot(world, _1317_fa_vsm_az.xyz), dot(n, _1317_fa_vsm_az.xyz), _3275, min(_3275 / max(_3269, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _3437;\n    float _3465;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_3085)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3322 = fa_vsm_page_at(param_1, param_2);\n            float _3324 = _3322.w;\n            bool _3325 = _3324 >= 0.0f;\n            has = _3325;\n            none = (_3324 > (-1.5f)) && (!_3325);\n            if (_3325)\n            {\n                float4 param_3 = _3322;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3345 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3345;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3361 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3361;\n        }\n        float v = -1.0f;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _3120;\n            float param_25 = _1317_fa_shadow_cfg.w;\n            float _3395 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3395;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3404 = (v >= 0.0f) && (v < 1.0f);\n            bool _3415;\n            if (_3404)\n            {\n                _3415 = (fa_shadow_want * exp2(float(m - own))) > 3.5f;\n            }\n            else\n            {\n                _3415 = _3404;\n            }\n            if (!_3415)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _3437 = end;\n            }\n            else\n            {\n                _3437 = m + 1;\n            }\n            m = _3437;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3085)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_1317_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3465 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3465 = _1317_fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _3484 = _1317_fa_shadow_cfg.y * max(fa_shadow_split_at(param_27) - _3465, 9.9999997473787516355514526367188e-05f);\n                int param_28 = m;\n                t = clamp((_3095 - (fa_shadow_split_at(param_28) - _3484)) / _3484, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_3085)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_3085)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _3533 = max(_1317_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _1317_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_3095 - (_1317_fa_shadow_split.x - _3533)) / _3533, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _3554;\n        if ((found + 1) < _3076)\n        {\n            _3554 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3554 = 1.0f;\n        }\n        s = lerp(s, _3554, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _3582 = fa_shadow_sun(param, param_1, param_2);\n    return _3582;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _2154 = int(face.y + 0.5f);\n    int _2165 = 32 >> _2154;\n    int _2168 = 32 >> ((want < _2154) ? _2154 : want);\n    int n = _2168;\n    float2 _2180 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _2192 = int2(clamp(floor(_2180 * float(_2168)), 0.0f.xx, float(_2168 - 1).xx));\n    int2 page = _2192;\n    int _2210 = (((((_2165 * _2165) - (_2168 * _2168)) * 4) / 3) + (_2192.y * _2168)) + _2192.x;\n    int param = int(face.x + 0.5f) + (_2210 >> 2);\n    float4 _2220 = fa_light_texel(param);\n    int _2223 = _2210 & 3;\n    float _2227;\n    if (_2223 == 0)\n    {\n        _2227 = _2220.x;\n    }\n    else\n    {\n        float _2235;\n        if (_2223 == 1)\n        {\n            _2235 = _2220.y;\n        }\n        else\n        {\n            float _2243;\n            if (_2223 == 2)\n            {\n                _2243 = _2220.z;\n            }\n            else\n            {\n                _2243 = _2220.w;\n            }\n            _2235 = _2243;\n        }\n        _2227 = _2235;\n    }\n    if (_2227 < 0.5f)\n    {\n        return -1;\n    }\n    int _2262 = int(_2227 + 0.5f);\n    int _2266 = (_2262 >> 14) & 15;\n    int _2268 = 32 >> _2266;\n    n = _2268;\n    float _2271 = float(_2268);\n    page = int2(clamp(floor(_2180 * _2271), 0.0f.xx, float(_2268 - 1).xx));\n    int _2283 = (_2262 & 16383) - 1;\n    int _2288 = int(_1317_fa_vsm_az.w + 0.5f);\n    float _2299 = ((2.0f * face.z) * q.z) / (_2271 * 128.0f);\n    float _2304;\n    if (biases.y > 0.0f)\n    {\n        _2304 = biases.y;\n    }\n    else\n    {\n        _2304 = 1.5f * _2299;\n    }\n    float3 _2318 = q + (dq * _2304);\n    float _2326 = _2318.z;\n    int _2346 = _2283 / _2288;\n    float2 _2356 = float2(float(_2283 - (_2346 * _2288)), float(_2346)) * 136.0f;\n    uv = ((_2356 + 4.0f.xx) + clamp(((((_2318.xy / ((2.0f * face.z) * max(_2326, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1317_fa_vsm_atlas.xy;\n    rect = float4((_2356 + 0.5f.xx) / _1317_fa_vsm_atlas.xy, (_2356 + 135.5f.xx) / _1317_fa_vsm_atlas.xy);\n    float _2386;\n    if (biases.x > 0.0f)\n    {\n        _2386 = biases.x;\n    }\n    else\n    {\n        _2386 = 1.5f * _2299;\n    }\n    z = float4(_2326 - (_2386 * (1.0f + (0.5f * biases.z))), _2299, (_2299 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_2262 >> 18);\n    return _2266;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2420 = _343_fa_pbr.z < 0.5f;\n    bool _2427;\n    if (!_2420)\n    {\n        _2427 = _1317_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2427 = _2420;\n    }\n    if (_2427)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1317_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2440 = fa_light_texel(param);\n    float _2441 = _2440.x;\n    if (_2441 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2450 = int(_2441 + 0.5f);\n    int param_1 = _2450;\n    float4 _2454 = fa_light_texel(param_1);\n    int param_2 = _2450 + 1;\n    float4 _2459 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2462 = _2454.y;\n    if (_2462 > 0.0f)\n    {\n        float _2479 = 1.0f - smoothstep(0.75f * _2462, _2462, length(world - _1317_fa_shadow_eye.xyz));\n        fade = _2479;\n        if (_2479 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _2487 = _2454.x;\n    bool _2488 = _2487 > 2.5f;\n    int face = 0;\n    bool _2492 = _2487 > 3.5f;\n    bool _2504;\n    if (!_2492)\n    {\n        bool _2497 = !_2488;\n        bool _2503;\n        if (_2497)\n        {\n            _2503 = _2487 > 1.5f;\n        }\n        else\n        {\n            _2503 = _2497;\n        }\n        _2504 = _2503;\n    }\n    else\n    {\n        _2504 = _2492;\n    }\n    if (_2504)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2518 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2524 = sqrt(1.0f - (_2518 * _2518));\n    int _2529 = int(_2454.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2488)\n    {\n        int param_4 = _2450 + 2;\n        float4 _2548 = fa_light_texel(param_4);\n        int param_5 = (_2450 + 3) + face;\n        float4 _2555 = fa_light_texel(param_5);\n        if (_2555.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _2566 = world - lpos;\n        float3 axis;\n        if (_2492)\n        {\n            int param_6 = face;\n            float3 param_7 = _2566;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2524;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2450 + 4;\n            float3 _2596 = fa_light_texel(param_12).xyz;\n            int param_13 = _2450 + 5;\n            float3 _2602 = fa_light_texel(param_13).xyz;\n            int param_14 = _2450 + 6;\n            float3 _2608 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_2566, _2596), dot(_2566, _2602), dot(_2566, _2608));\n            float3 _2628 = float3(dot(n, _2596), dot(n, _2602), dot(n, _2608));\n            axis = _2628;\n            dq = _2628 * _2524;\n        }\n        planes = _2548.xy;\n        bool _2638 = q.z < _2548.x;\n        bool _2647;\n        if (!_2638)\n        {\n            _2647 = q.z > planes.y;\n        }\n        else\n        {\n            _2647 = _2638;\n        }\n        bool _2660;\n        if (!_2647)\n        {\n            _2660 = abs(q.x) > (_2548.w * q.z);\n        }\n        else\n        {\n            _2660 = _2647;\n        }\n        bool _2673;\n        if (!_2660)\n        {\n            _2673 = abs(q.y) > (_2548.w * q.z);\n        }\n        else\n        {\n            _2673 = _2660;\n        }\n        if (_2673)\n        {\n            return 1.0f;\n        }\n        float _2680 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_2459.xy, min(sqrt(1.0f - (_2680 * _2680)) / max(abs(dot(n, _2566)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_2555.xy, _2548.w, 0.0f);\n        int _2754 = clamp(int(floor(log2(max(max((_1317_fa_vsm_sel.x * dot(world - _1317_fa_shadow_eye.xyz, _1317_fa_shadow_fwd.xyz)) + _1317_fa_vsm_sel.y, 0.0f) / max(_2548.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _2459.z)), int(_2555.z + 0.5f), 5);\n        own = _2754;\n        bool _2759 = (_2529 == 2) && (_2754 < 5);\n        wide = _2759;\n        tries = _2759 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _2768 = (_2450 + 2) + (face * 6);\n        int param_15 = _2768;\n        int param_16 = _2768 + 1;\n        int param_17 = _2768 + 3;\n        float4 _2782 = fa_light_texel(param_17);\n        int param_18 = _2768 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _2768 + 5;\n        float4 _2791 = fa_light_texel(param_19);\n        float _2803 = _2791.x * max(dot(_2782, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _2820 = clamp(dot(n, _2782.xyz), -1.0f, 1.0f);\n        float _2839 = min(sqrt(1.0f - (_2820 * _2820)) / max(abs(dot(n, world - lpos)) / max(dot(_2782, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _2842 = _2459.y;\n        float _2844;\n        if (_2842 > 0.0f)\n        {\n            _2844 = _2842;\n        }\n        else\n        {\n            _2844 = 1.5f * _2803;\n        }\n        float4 _2864 = float4(world + (n * (_2844 * _2524)), 1.0f);\n        float _2868 = dot(_2782, _2864);\n        if (_2868 < _2791.y)\n        {\n            return 1.0f;\n        }\n        float2 _2885 = float2(dot(fa_light_texel(param_15), _2864), dot(fa_light_texel(param_16), _2864)) / _2868.xx;\n        uv = _2885;\n        bool _2890 = _2885.x < rect.x;\n        bool _2899;\n        if (!_2890)\n        {\n            _2899 = uv.x > rect.z;\n        }\n        else\n        {\n            _2899 = _2890;\n        }\n        bool _2908;\n        if (!_2899)\n        {\n            _2908 = uv.y < rect.y;\n        }\n        else\n        {\n            _2908 = _2899;\n        }\n        bool _2917;\n        if (!_2908)\n        {\n            _2917 = uv.y > rect.w;\n        }\n        else\n        {\n            _2917 = _2908;\n        }\n        if (_2917)\n        {\n            return 1.0f;\n        }\n        float _2923 = _2459.x;\n        float _2925;\n        if (_2923 > 0.0f)\n        {\n            _2925 = _2923;\n        }\n        else\n        {\n            _2925 = 1.5f * _2803;\n        }\n        z = float4(_2868 - (_2925 * (1.0f + (0.5f * _2839))), _2803, (_2803 * min(_2839, 3.0f)) * 0.5f, 0.0f);\n        planes = _2791.yz;\n    }\n    float s = -1.0f;\n    int _2965;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2488)\n        {\n            if (wide)\n            {\n                _2965 = min((own + 2), 5);\n            }\n            else\n            {\n                _2965 = own;\n            }\n            int param_20 = _2965;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _2986 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _2986;\n            if (_2986 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _2529;\n        float param_37 = _2454.w;\n        float _3025 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n        if (wide)\n        {\n            wide = false;\n            bool _3030 = _3025 < 1.0f;\n            bool _3041;\n            if (_3030)\n            {\n                _3041 = (fa_shadow_want * exp2(float(got - own))) > 3.5f;\n            }\n            else\n            {\n                _3041 = _3030;\n            }\n            if (!_3041)\n            {\n                continue;\n            }\n        }\n        s = _3025;\n        if (_2488)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _3056;\n    if (s < 0.0f)\n    {\n        _3056 = 1.0f;\n    }\n    else\n    {\n        _3056 = lerp(1.0f, s, fade);\n    }\n    return _3056;\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _3598 = fa_light_sample_n(param, param_1, param_2);\n    float3 _3979 = _3598.color;\n    float _3981 = _3598.shadow;\n    if ((_3598.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _3598.direction;\n        float _3614 = fa_shadow(param_3, param_4, param_5);\n        _3981 = _3614;\n        _3979 *= _3614;\n    }\n    else\n    {\n        bool _3625 = _3598.type != 0;\n        bool _3631;\n        if (_3625)\n        {\n            _3631 = _3598.attenuation > 0.0f;\n        }\n        else\n        {\n            _3631 = _3625;\n        }\n        if (_3631)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _3598.direction;\n            float _3650 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _3981 = _3650;\n            _3979 *= _3650;\n        }\n    }\n    LightSample _3996 = { _3598.direction, _3979, _3598.attenuation, _3981, _3598._distance, _3598.type };\n    return _3996;\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _3663 = _343_fa_fog.w > 0.0f;\n    bool _3670;\n    if (!_3663)\n    {\n        _3670 = _343_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3670 = _3663;\n    }\n    if (_3670)\n    {\n        float3 _3678 = world_pos - _343_fa_camera_pos.xyz;\n        float _3684 = dot(_3678, _343_fa_fog_c.xyz);\n        bool _3688 = _343_fa_fog_c.w > 0.5f;\n        float _3689;\n        if (_3688)\n        {\n            _3689 = _3684;\n        }\n        else\n        {\n            _3689 = length(_3678);\n        }\n        float _3701 = _3689 - _343_fa_fog_b.x;\n        if (_3701 > 0.0f)\n        {\n            float _3710 = _343_fa_fog.w * _3701;\n            float tau = _3710 * _3710;\n            if (_343_fa_fog_b.y > 0.0f)\n            {\n                float _3726;\n                if (_3688)\n                {\n                    _3726 = world_pos.y - (_343_fa_fog_c.y * _3684);\n                }\n                else\n                {\n                    _3726 = _343_fa_camera_pos.y;\n                }\n                float _3747 = lerp(_3726, world_pos.y, clamp(_343_fa_fog_b.x / _3689, 0.0f, 1.0f));\n                float _3751 = world_pos.y - _3747;\n                float _3756 = _3747 - _343_fa_fog_b.z;\n                float _3761 = world_pos.y - _343_fa_fog_b.z;\n                bool _3764 = _3756 <= 0.0f;\n                bool _3765 = !_3764;\n                bool _3771;\n                if (_3765)\n                {\n                    _3771 = _343_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3771 = _3764;\n                }\n                float _3772;\n                if (_3771)\n                {\n                    _3772 = _343_fa_fog_b.y;\n                }\n                else\n                {\n                    _3772 = _343_fa_fog_b.y * exp(-min(_343_fa_fog_b.w * _3756, 80.0f));\n                }\n                bool _3799;\n                if (_3765)\n                {\n                    _3799 = _343_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3799 = _3764;\n                }\n                float _3800;\n                if (_3799)\n                {\n                    _3800 = _343_fa_fog_b.y * _3756;\n                }\n                else\n                {\n                    _3800 = (_343_fa_fog_b.y * (1.0f - exp(-min(_343_fa_fog_b.w * _3756, 80.0f)))) / _343_fa_fog_b.w;\n                }\n                bool _3825 = _3761 <= 0.0f;\n                bool _3832;\n                if (!_3825)\n                {\n                    _3832 = _343_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3832 = _3825;\n                }\n                float _3833;\n                if (_3832)\n                {\n                    _3833 = _343_fa_fog_b.y * _3761;\n                }\n                else\n                {\n                    _3833 = (_343_fa_fog_b.y * (1.0f - exp(-min(_343_fa_fog_b.w * _3761, 80.0f)))) / _343_fa_fog_b.w;\n                }\n                float _3860;\n                if (abs(_3751) < 0.001000000047497451305389404296875f)\n                {\n                    _3860 = _3772;\n                }\n                else\n                {\n                    _3860 = (_3833 - _3800) / _3751;\n                }\n                tau += (_3701 * max(_3860, 0.0f));\n            }\n            result = lerp(result, _343_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _3898 = normalize(v_normal);\n    float3 lit = _343_fa_ambient.xyz * _3905_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3898;\n        float4 param_3 = v_shadow;\n        LightSample _3930 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_3905_base.xyz * _3930.color) * max(dot(_3898, _3930.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _3953 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_3953, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_177",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_343",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1317",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3905",
            "hlsl_register_b_n": 5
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 10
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
      "vs": "cbuffer fa_skin : register(b3)\n{\n    float4 _155_fa_skin_info : packoffset(c0);\n    float4 _155_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _469_fa_view_proj : packoffset(c0);\n    row_major float4x4 _469_fa_light_vp : packoffset(c4);\n    float4 _469_fa_uv_scale : packoffset(c8);\n    float4 _469_fa_time : packoffset(c9);\n    float4 _469_fa_lm_so : packoffset(c10);\n    float4 _469_fa_retro : packoffset(c11);\n    float4 _469_fa_weather : packoffset(c12);\n    float4 _469_fa_weather2 : packoffset(c13);\n    float4 _469_fa_wind_a : packoffset(c14);\n    float4 _469_fa_wind_b : packoffset(c15);\n    row_major float4x4 _469_fa_view_proj_r : packoffset(c16);\n    float4 _469_fa_stereo : packoffset(c20);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 v_pos;\nstatic float3 v_normal;\nstatic float3 fa_normal;\nstatic float4 v_shadow;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_tangent;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4x4 fa_model;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _70 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_70 >> 16) & 255), float((_70 >> 8) & 255), float(_70 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _120 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _120) & 65535u);\n    return float((weights[i >> 1] >> _120) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_155_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _171 = int(_155_fa_skin_layout.x);\n    if (_171 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _189 = asfloat(weights[i]);\n            int _203 = base + ((int(joints[i]) + ((_189 < 0.0f) ? 256 : 0)) * 3);\n            float _206 = abs(_189);\n            int param = _203;\n            r0 += (fa_pal_texel(param) * _206);\n            int param_1 = _203 + 1;\n            r1 += (fa_pal_texel(param_1) * _206);\n            int param_2 = _203 + 2;\n            r2 += (fa_pal_texel(param_2) * _206);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _171)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _258 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_258 == 0.0f)\n            {\n                break;\n            }\n            int _269 = base + (param_6 * 3);\n            total += _258;\n            int param_7 = _269;\n            r0 += (fa_pal_texel(param_7) * _258);\n            int param_8 = _269 + 1;\n            r1 += (fa_pal_texel(param_8) * _258);\n            int param_9 = _269 + 2;\n            r2 += (fa_pal_texel(param_9) * _258);\n        }\n        if ((_171 < 8) && (total > 0.0f))\n        {\n            float4 _307 = total.xxxx;\n            r0 /= _307;\n            r1 /= _307;\n            r2 /= _307;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_world_position(float3 p)\n{\n    return mul(float4(p, 1.0f), fa_model).xyz;\n}\n\nfloat3 fa_world_direction(float3 n)\n{\n    float3 _407 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_407 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _407) < 0.0f) ? (-1.0f) : 1.0f));\n}\n\nfloat4 fa_shadow_coord(float3 world)\n{\n    return float4(world, 1.0f);\n}\n\nvoid fa_user_main()\n{\n    float3 param = fa_position;\n    float3 _449 = fa_world_position(param);\n    v_pos = _449;\n    float3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    float3 param_2 = _449;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = mul(float4(_449, 1.0f), _469_fa_view_proj);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _540 = fa_skin_matrix(param, param_1, param_2);\n    fa_model = mul(_540, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_tangent = stage_input.fa_tangent;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.v_pos = v_pos;\n    stage_output.v_normal = v_normal;\n    stage_output.v_shadow = v_shadow;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 9
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 10
          }
        ],
        "uniform_blocks": [
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_155",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_469",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_343",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1317",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3905",
            "hlsl_register_b_n": 5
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_full_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 10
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
