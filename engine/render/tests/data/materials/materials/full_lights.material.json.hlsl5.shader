{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b1f7f829a157f1275ba36684680c4651e1e37c5638025188756c0a06c0013a5e",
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
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _344_fa_camera_pos : packoffset(c0);\n    float4 _344_fa_ambient : packoffset(c1);\n    float4 _344_fa_base_color : packoffset(c2);\n    float4 _344_fa_emissive : packoffset(c3);\n    float4 _344_fa_model_emissive : packoffset(c4);\n    float4 _344_fa_pbr : packoffset(c5);\n    float4 _344_fa_maps : packoffset(c6);\n    float4 _344_fa_fog : packoffset(c7);\n    float4 _344_fa_fog_b : packoffset(c8);\n    float4 _344_fa_fog_c : packoffset(c9);\n    float4 _344_fa_counts : packoffset(c10);\n    float4 _344_fa_env_sky : packoffset(c11);\n    float4 _344_fa_env_horizon : packoffset(c12);\n    float4 _344_fa_time : packoffset(c13);\n    float4 _344_fa_cl_vpx : packoffset(c14);\n    float4 _344_fa_cl_vpy : packoffset(c15);\n    float4 _344_fa_cl_vpw : packoffset(c16);\n    float4 _344_fa_cl_fwd : packoffset(c17);\n    float4 _344_fa_cl_grid : packoffset(c18);\n    float4 _344_fa_cl_info : packoffset(c19);\n    float4 _344_fa_layers_a : packoffset(c20);\n    float4 _344_fa_layers_b : packoffset(c21);\n    float4 _344_fa_layers_c : packoffset(c22);\n    float4 _344_fa_layers_d : packoffset(c23);\n    float4 _344_fa_ct_a : packoffset(c24);\n    float4 _344_fa_ct_b : packoffset(c25);\n    float4 _344_fa_ct_vpx : packoffset(c26);\n    float4 _344_fa_ct_vpy : packoffset(c27);\n    float4 _344_fa_ct_vpw : packoffset(c28);\n    float4 _344_fa_ct_fwd : packoffset(c29);\n    float4 _344_fa_tr_a : packoffset(c30);\n    float4 _344_fa_tr_b : packoffset(c31);\n    float4 _344_fa_probe_sh[9] : packoffset(c32);\n    float4 _344_fa_atlas : packoffset(c41);\n    float4 _344_fa_rpa_tile : packoffset(c42);\n    float4 _344_fa_rpa_pos : packoffset(c43);\n    float4 _344_fa_rpa_bx : packoffset(c44);\n    float4 _344_fa_rpa_by : packoffset(c45);\n    float4 _344_fa_rpa_bz : packoffset(c46);\n    float4 _344_fa_rpb_tile : packoffset(c47);\n    float4 _344_fa_rpb_pos : packoffset(c48);\n    float4 _344_fa_rpb_bx : packoffset(c49);\n    float4 _344_fa_rpb_by : packoffset(c50);\n    float4 _344_fa_rpb_bz : packoffset(c51);\n    float4 _344_fa_gi : packoffset(c52);\n    float4 _344_fa_gi_px : packoffset(c53);\n    float4 _344_fa_retro : packoffset(c54);\n    float4 _344_fa_retro_b : packoffset(c55);\n    float4 _344_fa_layers_e : packoffset(c56);\n    float4 _344_fa_layers_f : packoffset(c57);\n    float4 _344_fa_leaf_a : packoffset(c58);\n    float4 _344_fa_leaf_b : packoffset(c59);\n    float4 _344_fa_weather : packoffset(c60);\n    float4 _344_fa_weather2 : packoffset(c61);\n    float4 _344_fa_weather3 : packoffset(c62);\n    float4 _344_fa_weather4 : packoffset(c63);\n    float4 _344_fa_camera_pos_r : packoffset(c64);\n    float4 _344_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1318_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1318_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1318_fa_shadow_info[4] : packoffset(c20);\n    float4 _1318_fa_shadow_split : packoffset(c24);\n    float4 _1318_fa_shadow_cfg : packoffset(c25);\n    float4 _1318_fa_shadow_bias : packoffset(c26);\n    float4 _1318_fa_shadow_eye : packoffset(c27);\n    float4 _1318_fa_shadow_fwd : packoffset(c28);\n    float4 _1318_fa_shadow_lcfg : packoffset(c29);\n    float4 _1318_fa_vsm_win[12] : packoffset(c30);\n    float4 _1318_fa_vsm_ax : packoffset(c42);\n    float4 _1318_fa_vsm_ay : packoffset(c43);\n    float4 _1318_fa_vsm_az : packoffset(c44);\n    float4 _1318_fa_vsm_sel : packoffset(c45);\n    float4 _1318_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _3918_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_light_tex : register(t1);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_344_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_344_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _385_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _385_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _506 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _519 = (c - (ru * hx)) - p;\n        float3 _525 = ru * (2.0f * hx);\n        float _531 = max(dot(_525, _525), 9.9999999392252902907785028219223e-09f);\n        float _535 = dot(_519, _525);\n        float t = clamp((-_535) / _531, 0.0f, 1.0f);\n        if (_506)\n        {\n            float _550 = dot(r, _525);\n            float _556 = _531 - (_550 * _550);\n            if (abs(_556) > (9.9999997473787516355514526367188e-06f * _531))\n            {\n                t = clamp(((dot(r, _519) * _550) - _535) / _556, 0.0f, 1.0f);\n            }\n        }\n        return (p + _519) + (_525 * t);\n    }\n    float3 q = p;\n    float _588 = dot(r, axis);\n    bool _596;\n    if (_506)\n    {\n        _596 = abs(_588) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _596 = _506;\n    }\n    if (_596)\n    {\n        float _606 = dot(c - p, axis) / _588;\n        if (_606 > 0.0f)\n        {\n            q = p + (r * _606);\n        }\n    }\n    float3 _619 = q - c;\n    float2 xy = float2(dot(_619, ru), dot(_619, uu));\n    if (shape > 0.5f)\n    {\n        float _634 = length(xy);\n        if (_634 > hx)\n        {\n            xy *= (hx / _634);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _211 = abs(d);\n    float _215 = _211.x;\n    float _218 = _211.y;\n    bool _219 = _215 >= _218;\n    bool _228;\n    if (_219)\n    {\n        _228 = _215 >= _211.z;\n    }\n    else\n    {\n        _228 = _219;\n    }\n    int _229;\n    if (_228)\n    {\n        _229 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _244;\n        if (_218 >= _211.z)\n        {\n            _244 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _244 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _229 = _244;\n    }\n    return _229;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _424 = dot(d, right);\n    float _428 = dot(d, up);\n    float _439;\n    if (((_424 * _424) + (_428 * _428)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _439 = atan2(_428, _424) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _439 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_439 - floor(_439)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _672 = fa_light_base(param);\n    bool _676 = _344_fa_ambient.w > 4.5f;\n    int param_1 = _672;\n    float4 _680 = fa_light_texel(param_1);\n    int param_2 = _672 + 1;\n    float4 _685 = fa_light_texel(param_2);\n    float _688 = _685.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _700 = _676 && (_688 > 2.5f);\n    fa_light_is_area = _700;\n    bool _702 = _688 < 0.5f;\n    float3 l;\n    if (_702)\n    {\n        l = normalize(_680.xyz);\n        if (_676)\n        {\n            int param_3 = _672 + 6;\n            float4 _717 = fa_light_texel(param_3);\n            if (_717.z > 0.5f)\n            {\n                int param_4 = _672 + 4;\n                float4 _727 = fa_light_texel(param_4);\n                int param_5 = _672 + 5;\n                float4 _732 = fa_light_texel(param_5);\n                float2 param_6 = _717.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _727.xyz) * _727.w, (-dot(world_pos, _732.xyz)) * _732.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _762 = _680.xyz;\n        float3 _764 = _762 - world_pos;\n        float3 to_light = _764;\n        float _767 = length(_764);\n        float reach = _767;\n        bool front = true;\n        if (_700)\n        {\n            int param_8 = _672 + 7;\n            reach = max(_767 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _672 + 4;\n            float4 _791 = fa_light_texel(param_9);\n            int param_10 = _672 + 5;\n            float4 _796 = fa_light_texel(param_10);\n            int param_11 = _672 + 6;\n            float4 _801 = fa_light_texel(param_11);\n            float _802 = _801.w;\n            int param_12 = _672 + 2;\n            float3 _809 = normalize(fa_light_texel(param_12).xyz);\n            bool _811 = _802 > 1.5f;\n            bool _819;\n            if (!_811)\n            {\n                _819 = dot(_809, to_light) < 0.0f;\n            }\n            else\n            {\n                _819 = _811;\n            }\n            front = _819;\n            float3 r = 0.0f.xxx;\n            float3 _828 = _344_fa_camera_pos.xyz - world_pos;\n            bool _832 = dot(n, n) > 0.5f;\n            bool _840;\n            if (_832)\n            {\n                _840 = dot(_828, _828) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _840 = _832;\n            }\n            if (_840)\n            {\n                r = reflect(-normalize(_828), normalize(n));\n            }\n            float3 param_13 = _762;\n            float3 param_14 = _809;\n            float3 param_15 = _791.xyz;\n            float3 param_16 = _796.xyz;\n            float param_17 = _791.w;\n            float param_18 = _796.w;\n            float param_19 = _802;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _876 = length(to_light);\n        dist = _876;\n        l = to_light / max(_876, 9.9999997473787516355514526367188e-05f).xxx;\n        float _890 = reach / max(_680.w, 0.001000000047497451305389404296875f);\n        float _896 = clamp(1.0f - (_890 * _890), 0.0f, 1.0f);\n        float _898;\n        if (front)\n        {\n            _898 = _896 * _896;\n        }\n        else\n        {\n            _898 = 0.0f;\n        }\n        atten = _898;\n        bool _909 = _688 < 2.5f;\n        if ((_688 > 1.5f) && _909)\n        {\n            int param_22 = _672 + 2;\n            float4 _917 = fa_light_texel(param_22);\n            float _927 = _917.w;\n            int param_23 = _672 + 3;\n            float4 _932 = fa_light_texel(param_23);\n            float _933 = _932.x;\n            float cos_inner = _933;\n            if (_933 > 1.5f)\n            {\n                cos_inner = lerp(_927, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_927, cos_inner, dot(-l, normalize(_917.xyz)));\n        }\n        if (_676 && (_688 < 1.5f))\n        {\n            int param_24 = _672 + 6;\n            float4 _957 = fa_light_texel(param_24);\n            if (_957.z > 0.5f)\n            {\n                float3 _965 = -to_light;\n                int param_25 = _672 + 4;\n                int param_26 = _672 + 5;\n                float3 _979 = fa_light_texel(param_25).xyz;\n                float3 _983 = fa_light_texel(param_26).xyz;\n                float3 _992 = float3(dot(_965, _979), dot(_965, _983), dot(_965, cross(_979, _983)));\n                float3 param_27 = _992;\n                int _996 = fa_cube_face(param_27);\n                int param_28 = _996;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1023 = float2(dot(_992, cross(param_29, param_30)), dot(_992, param_30)) / max(dot(_992, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1027 = _996 / 3;\n                float2 param_31 = _957.xy + (float2(float(_996 - (_1027 * 3)), float(_1027)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1023.x), 0.5f - (0.5f * _1023.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _672 + 7;\n            float4 _1057 = fa_light_texel(param_33);\n            if (_1057.z > 0.5f)\n            {\n                int param_34 = _672 + 2;\n                int param_35 = _672 + 4;\n                int param_36 = _672 + 5;\n                float2 param_37 = _1057.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_676 && _909)\n            {\n                int param_42 = _672 + 6;\n                float4 _1104 = fa_light_texel(param_42);\n                int param_43 = _672 + 7;\n                float4 _1109 = fa_light_texel(param_43);\n                bool _1112 = _1104.z > 0.5f;\n                bool _1119;\n                if (!_1112)\n                {\n                    _1119 = _1109.z > 0.5f;\n                }\n                else\n                {\n                    _1119 = _1112;\n                }\n                if (_1119)\n                {\n                    int param_44 = _672 + 2;\n                    float4 _1126 = fa_light_texel(param_44);\n                    float3 _1130 = normalize(_1126.xyz);\n                    int param_45 = _672 + 4;\n                    float4 _1135 = fa_light_texel(param_45);\n                    int param_46 = _672 + 5;\n                    float4 _1140 = fa_light_texel(param_46);\n                    if (_1112)\n                    {\n                        float3 _1148 = -to_light;\n                        float _1155 = _1126.w;\n                        float _1171 = 0.5f / max(dot(_1148, _1130) * (sqrt(max(1.0f - (_1155 * _1155), 0.0f)) / max(_1155, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1104.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1148, _1135.xyz) * _1171), 0.5f - (dot(_1148, _1140.xyz) * _1171));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1109.z > 0.5f)\n                    {\n                        float2 param_49 = _1109.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1130;\n                        float3 param_52 = _1135.xyz;\n                        float3 param_53 = _1140.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _3979 = _685.xyz * atten;\n    if (_676)\n    {\n        _3979 *= fa_light_tint;\n    }\n    int _1240;\n    if (_702)\n    {\n        _1240 = 0;\n    }\n    else\n    {\n        _1240 = ((_688 > 1.5f) && (_688 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _3990 = { l, _3979, atten, 1.0f, dist, _1240 };\n    return _3990;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1306;\n    if (i == 0)\n    {\n        _1306 = _1318_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1324;\n        if (i == 1)\n        {\n            _1324 = _1318_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1332;\n            if (i == 2)\n            {\n                _1332 = _1318_fa_shadow_split.z;\n            }\n            else\n            {\n                _1332 = _1318_fa_shadow_split.w;\n            }\n            _1324 = _1332;\n        }\n        _1306 = _1324;\n    }\n    return _1306;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_1318_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _1779 = fa_vsm_texel(param);\n    int _1782 = entry & 3;\n    float _1785;\n    if (_1782 == 0)\n    {\n        _1785 = _1779.x;\n    }\n    else\n    {\n        float _1793;\n        if (_1782 == 1)\n        {\n            _1793 = _1779.y;\n        }\n        else\n        {\n            float _1801;\n            if (_1782 == 2)\n            {\n                _1801 = _1779.z;\n            }\n            else\n            {\n                _1801 = _1779.w;\n            }\n            _1793 = _1801;\n        }\n        _1785 = _1793;\n    }\n    return _1785;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _1828 = 0.125f * exp2(float(level));\n    float _1834 = exp2(float(got - level));\n    float _1857 = _1828 * _1834;\n    return float4(_1318_fa_vsm_win[got].xy + (floor((page + floor(((_1318_fa_vsm_win[level].xy - _1318_fa_vsm_win[got].xy) / _1828.xx) + 0.5f.xx)) / _1834.xx) * _1857), _1857, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _1876 = 0.125f * exp2(float(level));\n    float2 _1885 = floor((at - _1318_fa_vsm_win[level].xy) / _1876.xx);\n    float _1887 = _1885.x;\n    bool _1888 = _1887 < 0.0f;\n    bool _1895;\n    if (!_1888)\n    {\n        _1895 = _1885.y < 0.0f;\n    }\n    else\n    {\n        _1895 = _1888;\n    }\n    bool _1902;\n    if (!_1895)\n    {\n        _1902 = _1887 >= 64.0f;\n    }\n    else\n    {\n        _1902 = _1895;\n    }\n    bool _1909;\n    if (!_1902)\n    {\n        _1909 = _1885.y >= 64.0f;\n    }\n    else\n    {\n        _1909 = _1902;\n    }\n    if (_1909)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _1926 = (int2(_1318_fa_vsm_win[level].zw + 0.5f.xx) + int2(_1885)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_1926.y * 64) + _1926.x;\n    float _1938 = fa_vsm_entry(param, param_1);\n    if (_1938 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _1952 = (int(_1938 + 0.5f) >> 14) & 15;\n    if (_1952 != level)\n    {\n        int param_2 = level;\n        int param_3 = _1952;\n        float2 param_4 = _1885;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _1938);\n    }\n    return float4(_1318_fa_vsm_win[level].xy + (_1885 * _1876), _1876, _1938);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _1989 = int(found.w + 0.5f);\n    int _1997 = (_1989 & 16383) - 1;\n    int _2003 = int(_1318_fa_vsm_az.w + 0.5f);\n    float _2007 = found.z * 0.0078125f;\n    float _2012;\n    if (_1318_fa_shadow_bias.y > 0.0f)\n    {\n        _2012 = _1318_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2012 = found.z * 0.01171875f;\n    }\n    float _2025 = _2012 * b.z;\n    int _2051 = _1997 / _2003;\n    float2 _2062 = float2(float(_1997 - (_2051 * _2003)), float(_2051)) * 136.0f;\n    uv = ((_2062 + 4.0f.xx) + clamp((((a.xy + (a.zw * _2025)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1318_fa_vsm_atlas.xy;\n    rect = float4((_2062 + 0.5f.xx) / _1318_fa_vsm_atlas.xy, (_2062 + 135.5f.xx) / _1318_fa_vsm_atlas.xy);\n    float _2096 = max(_1318_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _2101;\n    if (_1318_fa_shadow_bias.x > 0.0f)\n    {\n        _2101 = _1318_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2101 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _2025)) - _1318_fa_vsm_ax.w) * _1318_fa_vsm_ay.w, 0.0f, 1.0f) - ((_2101 * (1.0f + (0.5f * b.w))) / _2096), _2007, _2096, ((_2007 * min(b.w, 3.0f)) * 0.5f) / _2096);\n    fa_vsm_fresh = float(_1989 >> 18);\n    return (_1989 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _1625 = max(_1318_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _1630 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1636 = sqrt(1.0f - (_1630 * _1630));\n    float _1644 = min(_1636 / max(_1630, 0.20000000298023223876953125f), 4.0f);\n    float _1649;\n    if (_1318_fa_shadow_bias.y > 0.0f)\n    {\n        _1649 = _1318_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1649 = 1.5f * _1318_fa_shadow_info[ci].x;\n    }\n    float4 _1674 = mul(float4(world + (n * (_1649 * _1636)), 1.0f), _1318_fa_shadow_mat[ci]);\n    rect = _1318_fa_shadow_rect[ci];\n    uv = _1674.xy;\n    z = 0.0f.xxxx;\n    float _1683 = _1674.x;\n    bool _1686 = _1683 < rect.x;\n    bool _1695;\n    if (!_1686)\n    {\n        _1695 = _1683 > rect.z;\n    }\n    else\n    {\n        _1695 = _1686;\n    }\n    bool _1704;\n    if (!_1695)\n    {\n        _1704 = _1674.y < rect.y;\n    }\n    else\n    {\n        _1704 = _1695;\n    }\n    bool _1713;\n    if (!_1704)\n    {\n        _1713 = _1674.y > rect.w;\n    }\n    else\n    {\n        _1713 = _1704;\n    }\n    bool _1720;\n    if (!_1713)\n    {\n        _1720 = _1674.z > 1.0f;\n    }\n    else\n    {\n        _1720 = _1713;\n    }\n    if (_1720)\n    {\n        return false;\n    }\n    float _1729;\n    if (_1318_fa_shadow_bias.x > 0.0f)\n    {\n        _1729 = _1318_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1729 = 1.5f * _1318_fa_shadow_info[ci].x;\n    }\n    z = float4(_1674.z - ((_1729 * (1.0f + (0.5f * _1644))) / _1625), _1318_fa_shadow_info[ci].x, _1625, ((_1318_fa_shadow_info[ci].x * min(_1644, 3.0f)) * 0.5f) / _1625);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1365 = fa_shadow_depth(param, param_1);\n    float _1369;\n    if (conv.x < 0.5f)\n    {\n        _1369 = _1365;\n    }\n    else\n    {\n        _1369 = (conv.y * conv.z) / (conv.z - (_1365 * (conv.z - conv.y)));\n    }\n    return _1369;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1267;\n    if (gl_FragCoord.x >= _344_fa_stereo_px.x)\n    {\n        _1267 = _344_fa_stereo_px.x;\n    }\n    else\n    {\n        _1267 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1267, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1415 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1421 = float2(cos(_1415), sin(_1415));\n    float2 dir = _1421;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1430;\n        if (k < 0.0f)\n        {\n            _1430 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1430 = k;\n        }\n        float _1454 = clamp((_1430 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1473 = sqrt((float(i) + 0.5f) * 0.0625f) * _1454;\n            float2 param_3 = uv + (dir * (_1318_fa_shadow_bias.zw * _1473));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1487 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1487 < (zr - (_1473 * plane)))\n            {\n                sum += _1487;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1515 = sum / cnt;\n        float _1525;\n        if (k < 0.0f)\n        {\n            _1525 = (-k) / max(_1515, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1525 = k;\n        }\n        fa_shadow_want = ((max(zr - _1515, 0.0f) * unit) * _1525) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _1421;\n    }\n    float lit = 0.0f;\n    int _1560 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1560; i_1++)\n    {\n        float _1579 = sqrt((float(i_1) + 0.5f) / float(_1560)) * radius;\n        float2 param_7 = uv + (dir * (_1318_fa_shadow_bias.zw * _1579));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1579 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1560);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_344_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3087 = int(_1318_fa_shadow_cfg.x + 0.5f);\n    if (_3087 < 1)\n    {\n        return 1.0f;\n    }\n    bool _3096 = _1318_fa_shadow_lcfg.y > 0.5f;\n    float _3106 = dot(world - _1318_fa_shadow_eye.xyz, _1318_fa_shadow_fwd.xyz);\n    float _3109;\n    if (_3096)\n    {\n        _3109 = _1318_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3087 - 1;\n        _3109 = fa_shadow_split_at(param);\n    }\n    if (_3106 > _3109)\n    {\n        return 1.0f;\n    }\n    int _3131 = int(_1318_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3096)\n    {\n        int _3148 = int(_1318_fa_vsm_sel.w + 0.5f);\n        float _3163 = log2(max(((_1318_fa_vsm_sel.x * _3106) + _1318_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _1318_fa_vsm_sel.z;\n        int _3168 = clamp(int(floor(_3163)), 0, _3148);\n        own = _3168;\n        if (((_1318_fa_shadow_cfg.y > 0.0f) && (_3163 > 0.0f)) && (_3168 < _3148))\n        {\n            t = clamp((frac(_3163) - (1.0f - _1318_fa_shadow_cfg.y)) / _1318_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _3193 = (_3131 == 2) && (own < _3148);\n        wide = _3193;\n        int _3195;\n        if (_3193)\n        {\n            _3195 = min((own + 2), _3148);\n        }\n        else\n        {\n            _3195 = own;\n        }\n        m = _3195;\n        end = _3148 + 1;\n        tries = _3148 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _3211 = _3087 > 1;\n        bool _3218;\n        if (_3211)\n        {\n            _3218 = _3106 > _1318_fa_shadow_split.x;\n        }\n        else\n        {\n            _3218 = _3211;\n        }\n        if (_3218)\n        {\n            m = 1;\n        }\n        bool _3222 = _3087 > 2;\n        bool _3229;\n        if (_3222)\n        {\n            _3229 = _3106 > _1318_fa_shadow_split.y;\n        }\n        else\n        {\n            _3229 = _3222;\n        }\n        if (_3229)\n        {\n            m = 2;\n        }\n        bool _3233 = _3087 > 3;\n        bool _3240;\n        if (_3233)\n        {\n            _3240 = _3106 > _1318_fa_shadow_split.z;\n        }\n        else\n        {\n            _3240 = _3233;\n        }\n        if (_3240)\n        {\n            m = 3;\n        }\n        int _3244 = min(_3087, 4);\n        end = _3244;\n        tries = _3244;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_3096)\n    {\n        pa = float4(dot(world, _1318_fa_vsm_ax.xyz), dot(world, _1318_fa_vsm_ay.xyz), dot(n, _1318_fa_vsm_ax.xyz), dot(n, _1318_fa_vsm_ay.xyz));\n        float _3280 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _3286 = sqrt(1.0f - (_3280 * _3280));\n        pb = float4(dot(world, _1318_fa_vsm_az.xyz), dot(n, _1318_fa_vsm_az.xyz), _3286, min(_3286 / max(_3280, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _3379;\n    int _3450;\n    float _3478;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_3096)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3333 = fa_vsm_page_at(param_1, param_2);\n            float _3335 = _3333.w;\n            bool _3336 = _3335 >= 0.0f;\n            has = _3336;\n            none = (_3335 > (-1.5f)) && (!_3336);\n            if (_3336)\n            {\n                float4 param_3 = _3333;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3356 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3356;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3372 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3372;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _3379 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _3379 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _3131;\n            float param_25 = _1318_fa_shadow_cfg.w;\n            float param_26 = _3379;\n            float _3421 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _3421;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _3450 = end;\n            }\n            else\n            {\n                _3450 = m + 1;\n            }\n            m = _3450;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3096)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_1318_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _3478 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _3478 = _1318_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _3497 = _1318_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _3478, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_3106 - (fa_shadow_split_at(param_29) - _3497)) / _3497, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_3096)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_3096)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _3546 = max(_1318_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _1318_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_3106 - (_1318_fa_shadow_split.x - _3546)) / _3546, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _3567;\n        if ((found + 1) < _3087)\n        {\n            _3567 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3567 = 1.0f;\n        }\n        s = lerp(s, _3567, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _3595 = fa_shadow_sun(param, param_1, param_2);\n    return _3595;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _2161 = int(face.y + 0.5f);\n    int _2172 = 32 >> _2161;\n    int _2175 = 32 >> ((want < _2161) ? _2161 : want);\n    int n = _2175;\n    float2 _2187 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _2199 = int2(clamp(floor(_2187 * float(_2175)), 0.0f.xx, float(_2175 - 1).xx));\n    int2 page = _2199;\n    int _2217 = (((((_2172 * _2172) - (_2175 * _2175)) * 4) / 3) + (_2199.y * _2175)) + _2199.x;\n    int param = int(face.x + 0.5f) + (_2217 >> 2);\n    float4 _2227 = fa_light_texel(param);\n    int _2230 = _2217 & 3;\n    float _2234;\n    if (_2230 == 0)\n    {\n        _2234 = _2227.x;\n    }\n    else\n    {\n        float _2242;\n        if (_2230 == 1)\n        {\n            _2242 = _2227.y;\n        }\n        else\n        {\n            float _2250;\n            if (_2230 == 2)\n            {\n                _2250 = _2227.z;\n            }\n            else\n            {\n                _2250 = _2227.w;\n            }\n            _2242 = _2250;\n        }\n        _2234 = _2242;\n    }\n    if (_2234 < 0.5f)\n    {\n        return -1;\n    }\n    int _2269 = int(_2234 + 0.5f);\n    int _2273 = (_2269 >> 14) & 15;\n    int _2275 = 32 >> _2273;\n    n = _2275;\n    float _2278 = float(_2275);\n    page = int2(clamp(floor(_2187 * _2278), 0.0f.xx, float(_2275 - 1).xx));\n    int _2290 = (_2269 & 16383) - 1;\n    int _2295 = int(_1318_fa_vsm_az.w + 0.5f);\n    float _2306 = ((2.0f * face.z) * q.z) / (_2278 * 128.0f);\n    float _2311;\n    if (biases.y > 0.0f)\n    {\n        _2311 = biases.y;\n    }\n    else\n    {\n        _2311 = 1.5f * _2306;\n    }\n    float3 _2325 = q + (dq * _2311);\n    float _2333 = _2325.z;\n    int _2353 = _2290 / _2295;\n    float2 _2363 = float2(float(_2290 - (_2353 * _2295)), float(_2353)) * 136.0f;\n    uv = ((_2363 + 4.0f.xx) + clamp(((((_2325.xy / ((2.0f * face.z) * max(_2333, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1318_fa_vsm_atlas.xy;\n    rect = float4((_2363 + 0.5f.xx) / _1318_fa_vsm_atlas.xy, (_2363 + 135.5f.xx) / _1318_fa_vsm_atlas.xy);\n    float _2393;\n    if (biases.x > 0.0f)\n    {\n        _2393 = biases.x;\n    }\n    else\n    {\n        _2393 = 1.5f * _2306;\n    }\n    z = float4(_2333 - (_2393 * (1.0f + (0.5f * biases.z))), _2306, (_2306 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_2269 >> 18);\n    return _2273;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2427 = _344_fa_pbr.z < 0.5f;\n    bool _2434;\n    if (!_2427)\n    {\n        _2434 = _1318_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2434 = _2427;\n    }\n    if (_2434)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1318_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2447 = fa_light_texel(param);\n    float _2448 = _2447.x;\n    if (_2448 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2457 = int(_2448 + 0.5f);\n    int param_1 = _2457;\n    float4 _2461 = fa_light_texel(param_1);\n    int param_2 = _2457 + 1;\n    float4 _2466 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2469 = _2461.y;\n    if (_2469 > 0.0f)\n    {\n        float _2486 = 1.0f - smoothstep(0.75f * _2469, _2469, length(world - _1318_fa_shadow_eye.xyz));\n        fade = _2486;\n        if (_2486 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _2494 = _2461.x;\n    bool _2495 = _2494 > 2.5f;\n    int face = 0;\n    bool _2499 = _2494 > 3.5f;\n    bool _2511;\n    if (!_2499)\n    {\n        bool _2504 = !_2495;\n        bool _2510;\n        if (_2504)\n        {\n            _2510 = _2494 > 1.5f;\n        }\n        else\n        {\n            _2510 = _2504;\n        }\n        _2511 = _2510;\n    }\n    else\n    {\n        _2511 = _2499;\n    }\n    if (_2511)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2525 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2531 = sqrt(1.0f - (_2525 * _2525));\n    int _2536 = int(_2461.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2495)\n    {\n        int param_4 = _2457 + 2;\n        float4 _2555 = fa_light_texel(param_4);\n        int param_5 = (_2457 + 3) + face;\n        float4 _2562 = fa_light_texel(param_5);\n        if (_2562.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _2573 = world - lpos;\n        float3 axis;\n        if (_2499)\n        {\n            int param_6 = face;\n            float3 param_7 = _2573;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2531;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2457 + 4;\n            float3 _2603 = fa_light_texel(param_12).xyz;\n            int param_13 = _2457 + 5;\n            float3 _2609 = fa_light_texel(param_13).xyz;\n            int param_14 = _2457 + 6;\n            float3 _2615 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_2573, _2603), dot(_2573, _2609), dot(_2573, _2615));\n            float3 _2635 = float3(dot(n, _2603), dot(n, _2609), dot(n, _2615));\n            axis = _2635;\n            dq = _2635 * _2531;\n        }\n        planes = _2555.xy;\n        bool _2645 = q.z < _2555.x;\n        bool _2654;\n        if (!_2645)\n        {\n            _2654 = q.z > planes.y;\n        }\n        else\n        {\n            _2654 = _2645;\n        }\n        bool _2667;\n        if (!_2654)\n        {\n            _2667 = abs(q.x) > (_2555.w * q.z);\n        }\n        else\n        {\n            _2667 = _2654;\n        }\n        bool _2680;\n        if (!_2667)\n        {\n            _2680 = abs(q.y) > (_2555.w * q.z);\n        }\n        else\n        {\n            _2680 = _2667;\n        }\n        if (_2680)\n        {\n            return 1.0f;\n        }\n        float _2687 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_2466.xy, min(sqrt(1.0f - (_2687 * _2687)) / max(abs(dot(n, _2573)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_2562.xy, _2555.w, 0.0f);\n        int _2761 = clamp(int(floor(log2(max(max((_1318_fa_vsm_sel.x * dot(world - _1318_fa_shadow_eye.xyz, _1318_fa_shadow_fwd.xyz)) + _1318_fa_vsm_sel.y, 0.0f) / max(_2555.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _2466.z)), int(_2562.z + 0.5f), 5);\n        own = _2761;\n        bool _2766 = (_2536 == 2) && (_2761 < 5);\n        wide = _2766;\n        tries = _2766 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _2775 = (_2457 + 2) + (face * 6);\n        int param_15 = _2775;\n        int param_16 = _2775 + 1;\n        int param_17 = _2775 + 3;\n        float4 _2789 = fa_light_texel(param_17);\n        int param_18 = _2775 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _2775 + 5;\n        float4 _2798 = fa_light_texel(param_19);\n        float _2810 = _2798.x * max(dot(_2789, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _2827 = clamp(dot(n, _2789.xyz), -1.0f, 1.0f);\n        float _2846 = min(sqrt(1.0f - (_2827 * _2827)) / max(abs(dot(n, world - lpos)) / max(dot(_2789, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _2849 = _2466.y;\n        float _2851;\n        if (_2849 > 0.0f)\n        {\n            _2851 = _2849;\n        }\n        else\n        {\n            _2851 = 1.5f * _2810;\n        }\n        float4 _2871 = float4(world + (n * (_2851 * _2531)), 1.0f);\n        float _2875 = dot(_2789, _2871);\n        if (_2875 < _2798.y)\n        {\n            return 1.0f;\n        }\n        float2 _2892 = float2(dot(fa_light_texel(param_15), _2871), dot(fa_light_texel(param_16), _2871)) / _2875.xx;\n        uv = _2892;\n        bool _2897 = _2892.x < rect.x;\n        bool _2906;\n        if (!_2897)\n        {\n            _2906 = uv.x > rect.z;\n        }\n        else\n        {\n            _2906 = _2897;\n        }\n        bool _2915;\n        if (!_2906)\n        {\n            _2915 = uv.y < rect.y;\n        }\n        else\n        {\n            _2915 = _2906;\n        }\n        bool _2924;\n        if (!_2915)\n        {\n            _2924 = uv.y > rect.w;\n        }\n        else\n        {\n            _2924 = _2915;\n        }\n        if (_2924)\n        {\n            return 1.0f;\n        }\n        float _2930 = _2466.x;\n        float _2932;\n        if (_2930 > 0.0f)\n        {\n            _2932 = _2930;\n        }\n        else\n        {\n            _2932 = 1.5f * _2810;\n        }\n        z = float4(_2875 - (_2932 * (1.0f + (0.5f * _2846))), _2810, (_2810 * min(_2846, 3.0f)) * 0.5f, 0.0f);\n        planes = _2798.yz;\n    }\n    float s = -1.0f;\n    int _2972;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _3004;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2495)\n        {\n            if (wide)\n            {\n                _2972 = min((own + 2), 5);\n            }\n            else\n            {\n                _2972 = own;\n            }\n            int param_20 = _2972;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _2993 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _2993;\n            if (_2993 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3004 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _3004 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _2536;\n        float param_37 = _2461.w;\n        float param_38 = _3004;\n        float _3047 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_3047 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _3047;\n        if (_2495)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _3067;\n    if (s < 0.0f)\n    {\n        _3067 = 1.0f;\n    }\n    else\n    {\n        _3067 = lerp(1.0f, s, fade);\n    }\n    return _3067;\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _3611 = fa_light_sample_n(param, param_1, param_2);\n    float3 _3992 = _3611.color;\n    float _3994 = _3611.shadow;\n    if ((_3611.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _3611.direction;\n        float _3627 = fa_shadow(param_3, param_4, param_5);\n        _3994 = _3627;\n        _3992 *= _3627;\n    }\n    else\n    {\n        bool _3638 = _3611.type != 0;\n        bool _3644;\n        if (_3638)\n        {\n            _3644 = _3611.attenuation > 0.0f;\n        }\n        else\n        {\n            _3644 = _3638;\n        }\n        if (_3644)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _3611.direction;\n            float _3663 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _3994 = _3663;\n            _3992 *= _3663;\n        }\n    }\n    LightSample _4009 = { _3611.direction, _3992, _3611.attenuation, _3994, _3611._distance, _3611.type };\n    return _4009;\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _3676 = _344_fa_fog.w > 0.0f;\n    bool _3683;\n    if (!_3676)\n    {\n        _3683 = _344_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3683 = _3676;\n    }\n    if (_3683)\n    {\n        float3 _3691 = world_pos - _344_fa_camera_pos.xyz;\n        float _3697 = dot(_3691, _344_fa_fog_c.xyz);\n        bool _3701 = _344_fa_fog_c.w > 0.5f;\n        float _3702;\n        if (_3701)\n        {\n            _3702 = _3697;\n        }\n        else\n        {\n            _3702 = length(_3691);\n        }\n        float _3714 = _3702 - _344_fa_fog_b.x;\n        if (_3714 > 0.0f)\n        {\n            float _3723 = _344_fa_fog.w * _3714;\n            float tau = _3723 * _3723;\n            if (_344_fa_fog_b.y > 0.0f)\n            {\n                float _3739;\n                if (_3701)\n                {\n                    _3739 = world_pos.y - (_344_fa_fog_c.y * _3697);\n                }\n                else\n                {\n                    _3739 = _344_fa_camera_pos.y;\n                }\n                float _3760 = lerp(_3739, world_pos.y, clamp(_344_fa_fog_b.x / _3702, 0.0f, 1.0f));\n                float _3764 = world_pos.y - _3760;\n                float _3769 = _3760 - _344_fa_fog_b.z;\n                float _3774 = world_pos.y - _344_fa_fog_b.z;\n                bool _3777 = _3769 <= 0.0f;\n                bool _3778 = !_3777;\n                bool _3784;\n                if (_3778)\n                {\n                    _3784 = _344_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3784 = _3777;\n                }\n                float _3785;\n                if (_3784)\n                {\n                    _3785 = _344_fa_fog_b.y;\n                }\n                else\n                {\n                    _3785 = _344_fa_fog_b.y * exp(-min(_344_fa_fog_b.w * _3769, 80.0f));\n                }\n                bool _3812;\n                if (_3778)\n                {\n                    _3812 = _344_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3812 = _3777;\n                }\n                float _3813;\n                if (_3812)\n                {\n                    _3813 = _344_fa_fog_b.y * _3769;\n                }\n                else\n                {\n                    _3813 = (_344_fa_fog_b.y * (1.0f - exp(-min(_344_fa_fog_b.w * _3769, 80.0f)))) / _344_fa_fog_b.w;\n                }\n                bool _3838 = _3774 <= 0.0f;\n                bool _3845;\n                if (!_3838)\n                {\n                    _3845 = _344_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3845 = _3838;\n                }\n                float _3846;\n                if (_3845)\n                {\n                    _3846 = _344_fa_fog_b.y * _3774;\n                }\n                else\n                {\n                    _3846 = (_344_fa_fog_b.y * (1.0f - exp(-min(_344_fa_fog_b.w * _3774, 80.0f)))) / _344_fa_fog_b.w;\n                }\n                float _3873;\n                if (abs(_3764) < 0.001000000047497451305389404296875f)\n                {\n                    _3873 = _3785;\n                }\n                else\n                {\n                    _3873 = (_3846 - _3813) / _3764;\n                }\n                tau += (_3714 * max(_3873, 0.0f));\n            }\n            result = lerp(result, _344_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _3911 = normalize(v_normal);\n    float3 lit = _344_fa_ambient.xyz * _3918_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3911;\n        float4 param_3 = v_shadow;\n        LightSample _3943 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_3918_base.xyz * _3943.color) * max(dot(_3911, _3943.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _3966 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_3966, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_344",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1318",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3918",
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
            "inst_name": "_344",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1318",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3918",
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
