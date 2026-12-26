{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "df2c8e38290c4b0ee55359b3bb1022fcf7d0aeba45b027fa11a39c716dd4c9cd",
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
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _236_fa_camera_pos : packoffset(c0);\n    float4 _236_fa_ambient : packoffset(c1);\n    float4 _236_fa_base_color : packoffset(c2);\n    float4 _236_fa_emissive : packoffset(c3);\n    float4 _236_fa_model_emissive : packoffset(c4);\n    float4 _236_fa_pbr : packoffset(c5);\n    float4 _236_fa_maps : packoffset(c6);\n    float4 _236_fa_fog : packoffset(c7);\n    float4 _236_fa_fog_b : packoffset(c8);\n    float4 _236_fa_fog_c : packoffset(c9);\n    float4 _236_fa_counts : packoffset(c10);\n    float4 _236_fa_env_sky : packoffset(c11);\n    float4 _236_fa_env_horizon : packoffset(c12);\n    float4 _236_fa_time : packoffset(c13);\n    float4 _236_fa_cl_vpx : packoffset(c14);\n    float4 _236_fa_cl_vpy : packoffset(c15);\n    float4 _236_fa_cl_vpw : packoffset(c16);\n    float4 _236_fa_cl_fwd : packoffset(c17);\n    float4 _236_fa_cl_grid : packoffset(c18);\n    float4 _236_fa_cl_info : packoffset(c19);\n    float4 _236_fa_layers_a : packoffset(c20);\n    float4 _236_fa_layers_b : packoffset(c21);\n    float4 _236_fa_layers_c : packoffset(c22);\n    float4 _236_fa_layers_d : packoffset(c23);\n    float4 _236_fa_ct_a : packoffset(c24);\n    float4 _236_fa_ct_b : packoffset(c25);\n    float4 _236_fa_ct_vpx : packoffset(c26);\n    float4 _236_fa_ct_vpy : packoffset(c27);\n    float4 _236_fa_ct_vpw : packoffset(c28);\n    float4 _236_fa_ct_fwd : packoffset(c29);\n    float4 _236_fa_tr_a : packoffset(c30);\n    float4 _236_fa_tr_b : packoffset(c31);\n    float4 _236_fa_probe_sh[9] : packoffset(c32);\n    float4 _236_fa_atlas : packoffset(c41);\n    float4 _236_fa_rpa_tile : packoffset(c42);\n    float4 _236_fa_rpa_pos : packoffset(c43);\n    float4 _236_fa_rpa_bx : packoffset(c44);\n    float4 _236_fa_rpa_by : packoffset(c45);\n    float4 _236_fa_rpa_bz : packoffset(c46);\n    float4 _236_fa_rpb_tile : packoffset(c47);\n    float4 _236_fa_rpb_pos : packoffset(c48);\n    float4 _236_fa_rpb_bx : packoffset(c49);\n    float4 _236_fa_rpb_by : packoffset(c50);\n    float4 _236_fa_rpb_bz : packoffset(c51);\n    float4 _236_fa_gi : packoffset(c52);\n    float4 _236_fa_gi_px : packoffset(c53);\n    float4 _236_fa_retro : packoffset(c54);\n    float4 _236_fa_retro_b : packoffset(c55);\n    float4 _236_fa_layers_e : packoffset(c56);\n    float4 _236_fa_layers_f : packoffset(c57);\n    float4 _236_fa_leaf_a : packoffset(c58);\n    float4 _236_fa_leaf_b : packoffset(c59);\n    float4 _236_fa_weather : packoffset(c60);\n    float4 _236_fa_weather2 : packoffset(c61);\n    float4 _236_fa_weather3 : packoffset(c62);\n    float4 _236_fa_weather4 : packoffset(c63);\n    float4 _236_fa_camera_pos_r : packoffset(c64);\n    float4 _236_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1208_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1208_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1208_fa_shadow_info[4] : packoffset(c20);\n    float4 _1208_fa_shadow_split : packoffset(c24);\n    float4 _1208_fa_shadow_cfg : packoffset(c25);\n    float4 _1208_fa_shadow_bias : packoffset(c26);\n    float4 _1208_fa_shadow_eye : packoffset(c27);\n    float4 _1208_fa_shadow_fwd : packoffset(c28);\n    float4 _1208_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _3051_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_light_tex : register(t1);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_236_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_236_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _277_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _277_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _398 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _411 = (c - (ru * hx)) - p;\n        float3 _417 = ru * (2.0f * hx);\n        float _423 = max(dot(_417, _417), 9.9999999392252902907785028219223e-09f);\n        float _427 = dot(_411, _417);\n        float t = clamp((-_427) / _423, 0.0f, 1.0f);\n        if (_398)\n        {\n            float _442 = dot(r, _417);\n            float _448 = _423 - (_442 * _442);\n            if (abs(_448) > (9.9999997473787516355514526367188e-06f * _423))\n            {\n                t = clamp(((dot(r, _411) * _442) - _427) / _448, 0.0f, 1.0f);\n            }\n        }\n        return (p + _411) + (_417 * t);\n    }\n    float3 q = p;\n    float _480 = dot(r, axis);\n    bool _488;\n    if (_398)\n    {\n        _488 = abs(_480) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _488 = _398;\n    }\n    if (_488)\n    {\n        float _498 = dot(c - p, axis) / _480;\n        if (_498 > 0.0f)\n        {\n            q = p + (r * _498);\n        }\n    }\n    float3 _511 = q - c;\n    float2 xy = float2(dot(_511, ru), dot(_511, uu));\n    if (shape > 0.5f)\n    {\n        float _526 = length(xy);\n        if (_526 > hx)\n        {\n            xy *= (hx / _526);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _178 = abs(d);\n    float _182 = _178.x;\n    float _185 = _178.y;\n    bool _186 = _182 >= _185;\n    bool _195;\n    if (_186)\n    {\n        _195 = _182 >= _178.z;\n    }\n    else\n    {\n        _195 = _186;\n    }\n    int _196;\n    if (_195)\n    {\n        _196 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _211;\n        if (_185 >= _178.z)\n        {\n            _211 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _211 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _196 = _211;\n    }\n    return _196;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _316 = dot(d, right);\n    float _320 = dot(d, up);\n    float _331;\n    if (((_316 * _316) + (_320 * _320)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _331 = atan2(_320, _316) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _331 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_331 - floor(_331)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _564 = fa_light_base(param);\n    bool _568 = _236_fa_ambient.w > 4.5f;\n    int param_1 = _564;\n    float4 _572 = fa_light_texel(param_1);\n    int param_2 = _564 + 1;\n    float4 _577 = fa_light_texel(param_2);\n    float _580 = _577.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _592 = _568 && (_580 > 2.5f);\n    fa_light_is_area = _592;\n    bool _594 = _580 < 0.5f;\n    float3 l;\n    if (_594)\n    {\n        l = normalize(_572.xyz);\n        if (_568)\n        {\n            int param_3 = _564 + 6;\n            float4 _609 = fa_light_texel(param_3);\n            if (_609.z > 0.5f)\n            {\n                int param_4 = _564 + 4;\n                float4 _619 = fa_light_texel(param_4);\n                int param_5 = _564 + 5;\n                float4 _624 = fa_light_texel(param_5);\n                float2 param_6 = _609.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _619.xyz) * _619.w, (-dot(world_pos, _624.xyz)) * _624.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _654 = _572.xyz;\n        float3 _656 = _654 - world_pos;\n        float3 to_light = _656;\n        float _659 = length(_656);\n        float reach = _659;\n        bool front = true;\n        if (_592)\n        {\n            int param_8 = _564 + 7;\n            reach = max(_659 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _564 + 4;\n            float4 _683 = fa_light_texel(param_9);\n            int param_10 = _564 + 5;\n            float4 _688 = fa_light_texel(param_10);\n            int param_11 = _564 + 6;\n            float4 _693 = fa_light_texel(param_11);\n            float _694 = _693.w;\n            int param_12 = _564 + 2;\n            float3 _701 = normalize(fa_light_texel(param_12).xyz);\n            bool _703 = _694 > 1.5f;\n            bool _711;\n            if (!_703)\n            {\n                _711 = dot(_701, to_light) < 0.0f;\n            }\n            else\n            {\n                _711 = _703;\n            }\n            front = _711;\n            float3 r = 0.0f.xxx;\n            float3 _720 = _236_fa_camera_pos.xyz - world_pos;\n            bool _724 = dot(n, n) > 0.5f;\n            bool _732;\n            if (_724)\n            {\n                _732 = dot(_720, _720) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _732 = _724;\n            }\n            if (_732)\n            {\n                r = reflect(-normalize(_720), normalize(n));\n            }\n            float3 param_13 = _654;\n            float3 param_14 = _701;\n            float3 param_15 = _683.xyz;\n            float3 param_16 = _688.xyz;\n            float param_17 = _683.w;\n            float param_18 = _688.w;\n            float param_19 = _694;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _768 = length(to_light);\n        dist = _768;\n        l = to_light / max(_768, 9.9999997473787516355514526367188e-05f).xxx;\n        float _782 = reach / max(_572.w, 0.001000000047497451305389404296875f);\n        float _788 = clamp(1.0f - (_782 * _782), 0.0f, 1.0f);\n        float _790;\n        if (front)\n        {\n            _790 = _788 * _788;\n        }\n        else\n        {\n            _790 = 0.0f;\n        }\n        atten = _790;\n        bool _801 = _580 < 2.5f;\n        if ((_580 > 1.5f) && _801)\n        {\n            int param_22 = _564 + 2;\n            float4 _809 = fa_light_texel(param_22);\n            float _819 = _809.w;\n            int param_23 = _564 + 3;\n            float4 _824 = fa_light_texel(param_23);\n            float _825 = _824.x;\n            float cos_inner = _825;\n            if (_825 > 1.5f)\n            {\n                cos_inner = lerp(_819, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_819, cos_inner, dot(-l, normalize(_809.xyz)));\n        }\n        if (_568 && (_580 < 1.5f))\n        {\n            int param_24 = _564 + 6;\n            float4 _849 = fa_light_texel(param_24);\n            if (_849.z > 0.5f)\n            {\n                float3 _857 = -to_light;\n                int param_25 = _564 + 4;\n                int param_26 = _564 + 5;\n                float3 _871 = fa_light_texel(param_25).xyz;\n                float3 _875 = fa_light_texel(param_26).xyz;\n                float3 _884 = float3(dot(_857, _871), dot(_857, _875), dot(_857, cross(_871, _875)));\n                float3 param_27 = _884;\n                int _888 = fa_cube_face(param_27);\n                int param_28 = _888;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _915 = float2(dot(_884, cross(param_29, param_30)), dot(_884, param_30)) / max(dot(_884, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _919 = _888 / 3;\n                float2 param_31 = _849.xy + (float2(float(_888 - (_919 * 3)), float(_919)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _915.x), 0.5f - (0.5f * _915.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _564 + 7;\n            float4 _949 = fa_light_texel(param_33);\n            if (_949.z > 0.5f)\n            {\n                int param_34 = _564 + 2;\n                int param_35 = _564 + 4;\n                int param_36 = _564 + 5;\n                float2 param_37 = _949.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_568 && _801)\n            {\n                int param_42 = _564 + 6;\n                float4 _996 = fa_light_texel(param_42);\n                int param_43 = _564 + 7;\n                float4 _1001 = fa_light_texel(param_43);\n                bool _1004 = _996.z > 0.5f;\n                bool _1011;\n                if (!_1004)\n                {\n                    _1011 = _1001.z > 0.5f;\n                }\n                else\n                {\n                    _1011 = _1004;\n                }\n                if (_1011)\n                {\n                    int param_44 = _564 + 2;\n                    float4 _1018 = fa_light_texel(param_44);\n                    float3 _1022 = normalize(_1018.xyz);\n                    int param_45 = _564 + 4;\n                    float4 _1027 = fa_light_texel(param_45);\n                    int param_46 = _564 + 5;\n                    float4 _1032 = fa_light_texel(param_46);\n                    if (_1004)\n                    {\n                        float3 _1040 = -to_light;\n                        float _1047 = _1018.w;\n                        float _1063 = 0.5f / max(dot(_1040, _1022) * (sqrt(max(1.0f - (_1047 * _1047), 0.0f)) / max(_1047, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _996.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1040, _1027.xyz) * _1063), 0.5f - (dot(_1040, _1032.xyz) * _1063));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1001.z > 0.5f)\n                    {\n                        float2 param_49 = _1001.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1022;\n                        float3 param_52 = _1027.xyz;\n                        float3 param_53 = _1032.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _3112 = _577.xyz * atten;\n    if (_568)\n    {\n        _3112 *= fa_light_tint;\n    }\n    int _1132;\n    if (_594)\n    {\n        _1132 = 0;\n    }\n    else\n    {\n        _1132 = ((_580 > 1.5f) && (_580 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _3123 = { l, _3112, atten, 1.0f, dist, _1132 };\n    return _3123;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1198;\n    if (i == 0)\n    {\n        _1198 = _1208_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1214;\n        if (i == 1)\n        {\n            _1214 = _1208_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1222;\n            if (i == 2)\n            {\n                _1222 = _1208_fa_shadow_split.z;\n            }\n            else\n            {\n                _1222 = _1208_fa_shadow_split.w;\n            }\n            _1214 = _1222;\n        }\n        _1198 = _1214;\n    }\n    return _1198;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_1208_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nbool fa_vsm_page_at(int level, float3 world, float3 n, float3 l, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int param = level;\n    float4 _1659 = fa_vsm_texel(param);\n    int param_1 = 12;\n    float4 _1663 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    float4 _1667 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    float4 _1671 = fa_vsm_texel(param_3);\n    float _1676 = exp2(float(level));\n    float3 _1681 = _1663.xyz;\n    float3 _1685 = _1667.xyz;\n    float2 _1689 = _1659.xy;\n    float2 _1692 = (0.125f * _1676).xx;\n    float2 _1694 = floor((float2(dot(world, _1681), dot(world, _1685)) - _1689) / _1692);\n    float _1696 = _1694.x;\n    bool _1697 = _1696 < 0.0f;\n    bool _1704;\n    if (!_1697)\n    {\n        _1704 = _1694.y < 0.0f;\n    }\n    else\n    {\n        _1704 = _1697;\n    }\n    bool _1711;\n    if (!_1704)\n    {\n        _1711 = _1696 >= 64.0f;\n    }\n    else\n    {\n        _1711 = _1704;\n    }\n    bool _1718;\n    if (!_1711)\n    {\n        _1718 = _1694.y >= 64.0f;\n    }\n    else\n    {\n        _1718 = _1711;\n    }\n    if (_1718)\n    {\n        return false;\n    }\n    int2 _1733 = (int2(_1659.zw + 0.5f.xx) + int2(_1694)) & int2(63, 63);\n    int _1741 = (_1733.y * 64) + _1733.x;\n    int param_4 = (1024 * (1 + level)) + (_1741 >> 2);\n    float4 _1751 = fa_vsm_texel(param_4);\n    int _1754 = _1741 & 3;\n    float _1758;\n    if (_1754 == 0)\n    {\n        _1758 = _1751.x;\n    }\n    else\n    {\n        float _1766;\n        if (_1754 == 1)\n        {\n            _1766 = _1751.y;\n        }\n        else\n        {\n            float _1774;\n            if (_1754 == 2)\n            {\n                _1774 = _1751.z;\n            }\n            else\n            {\n                _1774 = _1751.w;\n            }\n            _1766 = _1774;\n        }\n        _1758 = _1766;\n    }\n    if (_1758 < 0.5f)\n    {\n        return false;\n    }\n    float _1794 = float(_1758 > 8191.5f);\n    int _1803 = int((_1758 - (_1794 * 8192.0f)) + 0.5f) - 1;\n    int _1808 = int(_1671.w + 0.5f);\n    int param_5 = 16;\n    float4 _1811 = fa_vsm_texel(param_5);\n    float _1815 = _1676 * 0.0009765625f;\n    float _1820 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1826 = sqrt(1.0f - (_1820 * _1820));\n    float _1832 = min(_1826 / max(_1820, 0.20000000298023223876953125f), 4.0f);\n    float _1837;\n    if (_1208_fa_shadow_bias.y > 0.0f)\n    {\n        _1837 = _1208_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1837 = _1676 * 0.00146484375f;\n    }\n    float3 _1853 = world + (n * (_1837 * _1826));\n    int _1883 = _1803 / _1808;\n    float2 _1899 = (float2(float(_1803 - (_1883 * _1808)), float(_1883)) * 136.0f) + float2(4.0f, 4.0f + _1811.w);\n    float2 _1904 = _1811.xy;\n    uv = (_1899 + clamp((((float2(dot(_1853, _1681), dot(_1853, _1685)) - _1689) / _1692) - _1694) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1904;\n    rect = float4((_1899 - 3.5f.xx) / _1904, (_1899 + 131.5f.xx) / _1904);\n    float _1928 = max(_1811.z, 0.001000000047497451305389404296875f);\n    float _1933;\n    if (_1208_fa_shadow_bias.x > 0.0f)\n    {\n        _1933 = _1208_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1933 = _1676 * 0.00146484375f;\n    }\n    z = float4(clamp((dot(_1853, _1671.xyz) - _1663.w) * _1667.w, 0.0f, 1.0f) - ((_1933 * (1.0f + (0.5f * _1832))) / _1928), _1815, _1928, ((_1815 * min(_1832, 3.0f)) * 0.5f) / _1928);\n    fa_vsm_fresh = _1794;\n    return true;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _1509 = max(_1208_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _1514 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1520 = sqrt(1.0f - (_1514 * _1514));\n    float _1528 = min(_1520 / max(_1514, 0.20000000298023223876953125f), 4.0f);\n    float _1533;\n    if (_1208_fa_shadow_bias.y > 0.0f)\n    {\n        _1533 = _1208_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1533 = 1.5f * _1208_fa_shadow_info[ci].x;\n    }\n    float4 _1558 = mul(float4(world + (n * (_1533 * _1520)), 1.0f), _1208_fa_shadow_mat[ci]);\n    rect = _1208_fa_shadow_rect[ci];\n    uv = _1558.xy;\n    z = 0.0f.xxxx;\n    float _1567 = _1558.x;\n    bool _1570 = _1567 < rect.x;\n    bool _1579;\n    if (!_1570)\n    {\n        _1579 = _1567 > rect.z;\n    }\n    else\n    {\n        _1579 = _1570;\n    }\n    bool _1588;\n    if (!_1579)\n    {\n        _1588 = _1558.y < rect.y;\n    }\n    else\n    {\n        _1588 = _1579;\n    }\n    bool _1597;\n    if (!_1588)\n    {\n        _1597 = _1558.y > rect.w;\n    }\n    else\n    {\n        _1597 = _1588;\n    }\n    bool _1604;\n    if (!_1597)\n    {\n        _1604 = _1558.z > 1.0f;\n    }\n    else\n    {\n        _1604 = _1597;\n    }\n    if (_1604)\n    {\n        return false;\n    }\n    float _1613;\n    if (_1208_fa_shadow_bias.x > 0.0f)\n    {\n        _1613 = _1208_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1613 = 1.5f * _1208_fa_shadow_info[ci].x;\n    }\n    z = float4(_1558.z - ((_1613 * (1.0f + (0.5f * _1528))) / _1509), _1208_fa_shadow_info[ci].x, _1509, ((_1208_fa_shadow_info[ci].x * min(_1528, 3.0f)) * 0.5f) / _1509);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1255 = fa_shadow_depth(param, param_1);\n    float _1259;\n    if (conv.x < 0.5f)\n    {\n        _1259 = _1255;\n    }\n    else\n    {\n        _1259 = (conv.y * conv.z) / (conv.z - (_1255 * (conv.z - conv.y)));\n    }\n    return _1259;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1159;\n    if (gl_FragCoord.x >= _236_fa_stereo_px.x)\n    {\n        _1159 = _236_fa_stereo_px.x;\n    }\n    else\n    {\n        _1159 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1159, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1305 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1311 = float2(cos(_1305), sin(_1305));\n    float2 dir = _1311;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1320;\n        if (k < 0.0f)\n        {\n            _1320 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1320 = k;\n        }\n        float _1344 = clamp((_1320 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1363 = sqrt((float(i) + 0.5f) * 0.0625f) * _1344;\n            float2 param_3 = uv + (dir * (_1208_fa_shadow_bias.zw * _1363));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1377 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1377 < (zr - (_1363 * plane)))\n            {\n                sum += _1377;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1405 = sum / cnt;\n        float _1415;\n        if (k < 0.0f)\n        {\n            _1415 = (-k) / max(_1405, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1415 = k;\n        }\n        fa_shadow_want = ((max(zr - _1405, 0.0f) * unit) * _1415) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _1311;\n    }\n    float lit = 0.0f;\n    int _1444 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1444; i_1++)\n    {\n        float _1463 = sqrt((float(i_1) + 0.5f) / float(_1444)) * radius;\n        float2 param_7 = uv + (dir * (_1208_fa_shadow_bias.zw * _1463));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1463 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1444);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_236_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2298 = int(_1208_fa_shadow_cfg.x + 0.5f);\n    if (_2298 < 1)\n    {\n        return 1.0f;\n    }\n    bool _2307 = _1208_fa_shadow_lcfg.y > 0.5f;\n    float _2317 = dot(world - _1208_fa_shadow_eye.xyz, _1208_fa_shadow_fwd.xyz);\n    float _2320;\n    if (_2307)\n    {\n        _2320 = _1208_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _2298 - 1;\n        _2320 = fa_shadow_split_at(param);\n    }\n    if (_2317 > _2320)\n    {\n        return 1.0f;\n    }\n    int _2342 = int(_1208_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_2307)\n    {\n        int param_1 = 15;\n        float4 _2355 = fa_vsm_texel(param_1);\n        int _2360 = int(_2355.w + 0.5f);\n        float _2376 = log2(max(((_2355.x * _2317) + _2355.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2355.z;\n        int _2381 = clamp(int(floor(_2376)), 0, _2360);\n        own = _2381;\n        if (((_1208_fa_shadow_cfg.y > 0.0f) && (_2376 > 0.0f)) && (_2381 < _2360))\n        {\n            t = clamp((frac(_2376) - (1.0f - _1208_fa_shadow_cfg.y)) / _1208_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _2406 = (_2342 == 2) && (own < _2360);\n        wide = _2406;\n        int _2408;\n        if (_2406)\n        {\n            _2408 = min((own + 2), _2360);\n        }\n        else\n        {\n            _2408 = own;\n        }\n        m = _2408;\n        end = _2360 + 1;\n        tries = _2360 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _2424 = _2298 > 1;\n        bool _2431;\n        if (_2424)\n        {\n            _2431 = _2317 > _1208_fa_shadow_split.x;\n        }\n        else\n        {\n            _2431 = _2424;\n        }\n        if (_2431)\n        {\n            m = 1;\n        }\n        bool _2435 = _2298 > 2;\n        bool _2442;\n        if (_2435)\n        {\n            _2442 = _2317 > _1208_fa_shadow_split.y;\n        }\n        else\n        {\n            _2442 = _2435;\n        }\n        if (_2442)\n        {\n            m = 2;\n        }\n        bool _2446 = _2298 > 3;\n        bool _2453;\n        if (_2446)\n        {\n            _2453 = _2317 > _1208_fa_shadow_split.z;\n        }\n        else\n        {\n            _2453 = _2446;\n        }\n        if (_2453)\n        {\n            m = 3;\n        }\n        int _2457 = min(_2298, 4);\n        end = _2457;\n        tries = _2457;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _2609;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        if (_2307)\n        {\n            int param_2 = m;\n            float3 param_3 = world;\n            float3 param_4 = n;\n            float3 param_5 = l;\n            bool _2496 = fa_vsm_page_at(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n            uv = param_6;\n            rect = param_7;\n            z = param_8;\n            has = _2496;\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _2512 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _2512;\n        }\n        float v = -1.0f;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _2342;\n            float param_25 = _1208_fa_shadow_cfg.w;\n            float _2546 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _2546;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _2555 = (v >= 0.0f) && (v < 1.0f);\n            bool _2566;\n            if (_2555)\n            {\n                _2566 = (fa_shadow_want * exp2(float(m - own))) > 3.5f;\n            }\n            else\n            {\n                _2566 = _2555;\n            }\n            if (!_2566)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            m++;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_2307)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_1208_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _2609 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _2609 = _1208_fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _2628 = _1208_fa_shadow_cfg.y * max(fa_shadow_split_at(param_27) - _2609, 9.9999997473787516355514526367188e-05f);\n                int param_28 = m;\n                t = clamp((_2317 - (fa_shadow_split_at(param_28) - _2628)) / _2628, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_2307)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_2307)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _2677 = max(_1208_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _1208_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_2317 - (_1208_fa_shadow_split.x - _2677)) / _2677, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _2698;\n        if ((found + 1) < _2298)\n        {\n            _2698 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _2698 = 1.0f;\n        }\n        s = lerp(s, _2698, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _2726 = fa_shadow_sun(param, param_1, param_2);\n    return _2726;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _1978 = _236_fa_pbr.z < 0.5f;\n    bool _1985;\n    if (!_1978)\n    {\n        _1985 = _1208_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _1985 = _1978;\n    }\n    if (_1985)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1208_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _1998 = fa_light_texel(param);\n    float _1999 = _1998.x;\n    if (_1999 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2008 = int(_1999 + 0.5f);\n    int param_1 = _2008;\n    float4 _2012 = fa_light_texel(param_1);\n    int param_2 = _2008 + 1;\n    float4 _2017 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2020 = _2012.y;\n    if (_2020 > 0.0f)\n    {\n        float _2037 = 1.0f - smoothstep(0.75f * _2020, _2020, length(world - _1208_fa_shadow_eye.xyz));\n        fade = _2037;\n        if (_2037 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2012.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2061 = (_2008 + 2) + (face * 6);\n    int param_4 = _2061;\n    int param_5 = _2061 + 1;\n    int param_6 = _2061 + 3;\n    float4 _2075 = fa_light_texel(param_6);\n    int param_7 = _2061 + 4;\n    float4 _2080 = fa_light_texel(param_7);\n    int param_8 = _2061 + 5;\n    float4 _2085 = fa_light_texel(param_8);\n    float _2097 = _2085.x * max(dot(_2075, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2102 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2125 = clamp(dot(n, _2075.xyz), -1.0f, 1.0f);\n    float _2144 = min(sqrt(1.0f - (_2125 * _2125)) / max(abs(dot(n, world - lpos)) / max(dot(_2075, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2147 = _2017.y;\n    float _2149;\n    if (_2147 > 0.0f)\n    {\n        _2149 = _2147;\n    }\n    else\n    {\n        _2149 = 1.5f * _2097;\n    }\n    float4 _2169 = float4(world + (n * (_2149 * sqrt(1.0f - (_2102 * _2102)))), 1.0f);\n    float _2173 = dot(_2075, _2169);\n    float _2176 = _2085.y;\n    if (_2173 < _2176)\n    {\n        return 1.0f;\n    }\n    float2 _2191 = float2(dot(fa_light_texel(param_4), _2169), dot(fa_light_texel(param_5), _2169)) / _2173.xx;\n    float _2193 = _2191.x;\n    bool _2196 = _2193 < _2080.x;\n    bool _2205;\n    if (!_2196)\n    {\n        _2205 = _2193 > _2080.z;\n    }\n    else\n    {\n        _2205 = _2196;\n    }\n    bool _2214;\n    if (!_2205)\n    {\n        _2214 = _2191.y < _2080.y;\n    }\n    else\n    {\n        _2214 = _2205;\n    }\n    bool _2223;\n    if (!_2214)\n    {\n        _2223 = _2191.y > _2080.w;\n    }\n    else\n    {\n        _2223 = _2214;\n    }\n    if (_2223)\n    {\n        return 1.0f;\n    }\n    float _2229 = _2017.x;\n    float _2231;\n    if (_2229 > 0.0f)\n    {\n        _2231 = _2229;\n    }\n    else\n    {\n        _2231 = 1.5f * _2097;\n    }\n    float2 param_9 = _2191;\n    float4 param_10 = _2080;\n    float param_11 = _2173 - (_2231 * (1.0f + (0.5f * _2144)));\n    float param_12 = _2097;\n    float param_13 = 1.0f;\n    float param_14 = _2085.z * 0.25f;\n    float param_15 = (_2097 * min(_2144, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2176, _2085.z);\n    int param_17 = int(_2012.z + 0.5f);\n    float param_18 = _2012.w;\n    float _2282 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return lerp(1.0f, _2282, fade);\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _2743 = fa_light_sample_n(param, param_1, param_2);\n    float3 _3125 = _2743.color;\n    float _3127 = _2743.shadow;\n    if ((_2743.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _2743.direction;\n        float _2759 = fa_shadow(param_3, param_4, param_5);\n        _3127 = _2759;\n        _3125 *= _2759;\n    }\n    else\n    {\n        bool _2770 = _2743.type != 0;\n        bool _2776;\n        if (_2770)\n        {\n            _2776 = _2743.attenuation > 0.0f;\n        }\n        else\n        {\n            _2776 = _2770;\n        }\n        if (_2776)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _2743.direction;\n            float _2795 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _3127 = _2795;\n            _3125 *= _2795;\n        }\n    }\n    LightSample _3142 = { _2743.direction, _3125, _2743.attenuation, _3127, _2743._distance, _2743.type };\n    return _3142;\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _2808 = _236_fa_fog.w > 0.0f;\n    bool _2815;\n    if (!_2808)\n    {\n        _2815 = _236_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _2815 = _2808;\n    }\n    if (_2815)\n    {\n        float3 _2823 = world_pos - _236_fa_camera_pos.xyz;\n        float _2830 = dot(_2823, _236_fa_fog_c.xyz);\n        bool _2834 = _236_fa_fog_c.w > 0.5f;\n        float _2835;\n        if (_2834)\n        {\n            _2835 = _2830;\n        }\n        else\n        {\n            _2835 = length(_2823);\n        }\n        float _2847 = _2835 - _236_fa_fog_b.x;\n        if (_2847 > 0.0f)\n        {\n            float _2856 = _236_fa_fog.w * _2847;\n            float tau = _2856 * _2856;\n            if (_236_fa_fog_b.y > 0.0f)\n            {\n                float _2872;\n                if (_2834)\n                {\n                    _2872 = world_pos.y - (_236_fa_fog_c.y * _2830);\n                }\n                else\n                {\n                    _2872 = _236_fa_camera_pos.y;\n                }\n                float _2893 = lerp(_2872, world_pos.y, clamp(_236_fa_fog_b.x / _2835, 0.0f, 1.0f));\n                float _2897 = world_pos.y - _2893;\n                float _2902 = _2893 - _236_fa_fog_b.z;\n                float _2907 = world_pos.y - _236_fa_fog_b.z;\n                bool _2910 = _2902 <= 0.0f;\n                bool _2911 = !_2910;\n                bool _2917;\n                if (_2911)\n                {\n                    _2917 = _236_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2917 = _2910;\n                }\n                float _2918;\n                if (_2917)\n                {\n                    _2918 = _236_fa_fog_b.y;\n                }\n                else\n                {\n                    _2918 = _236_fa_fog_b.y * exp(-min(_236_fa_fog_b.w * _2902, 80.0f));\n                }\n                bool _2945;\n                if (_2911)\n                {\n                    _2945 = _236_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2945 = _2910;\n                }\n                float _2946;\n                if (_2945)\n                {\n                    _2946 = _236_fa_fog_b.y * _2902;\n                }\n                else\n                {\n                    _2946 = (_236_fa_fog_b.y * (1.0f - exp(-min(_236_fa_fog_b.w * _2902, 80.0f)))) / _236_fa_fog_b.w;\n                }\n                bool _2971 = _2907 <= 0.0f;\n                bool _2978;\n                if (!_2971)\n                {\n                    _2978 = _236_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2978 = _2971;\n                }\n                float _2979;\n                if (_2978)\n                {\n                    _2979 = _236_fa_fog_b.y * _2907;\n                }\n                else\n                {\n                    _2979 = (_236_fa_fog_b.y * (1.0f - exp(-min(_236_fa_fog_b.w * _2907, 80.0f)))) / _236_fa_fog_b.w;\n                }\n                float _3006;\n                if (abs(_2897) < 0.001000000047497451305389404296875f)\n                {\n                    _3006 = _2918;\n                }\n                else\n                {\n                    _3006 = (_2979 - _2946) / _2897;\n                }\n                tau += (_2847 * max(_3006, 0.0f));\n            }\n            result = lerp(result, _236_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _3044 = normalize(v_normal);\n    float3 lit = _236_fa_ambient.xyz * _3051_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3044;\n        float4 param_3 = v_shadow;\n        LightSample _3076 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_3051_base.xyz * _3076.color) * max(dot(_3044, _3076.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _3099 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_3099, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_236",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1208",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3051",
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
            "inst_name": "_236",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1208",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3051",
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
