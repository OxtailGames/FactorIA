{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "f0863078da91fd9b56a6813d567ac53cb59951a479386b0635121ccd7df21446",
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
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _348_fa_camera_pos : packoffset(c0);\n    float4 _348_fa_ambient : packoffset(c1);\n    float4 _348_fa_base_color : packoffset(c2);\n    float4 _348_fa_emissive : packoffset(c3);\n    float4 _348_fa_model_emissive : packoffset(c4);\n    float4 _348_fa_pbr : packoffset(c5);\n    float4 _348_fa_maps : packoffset(c6);\n    float4 _348_fa_fog : packoffset(c7);\n    float4 _348_fa_fog_b : packoffset(c8);\n    float4 _348_fa_fog_c : packoffset(c9);\n    float4 _348_fa_counts : packoffset(c10);\n    float4 _348_fa_env_sky : packoffset(c11);\n    float4 _348_fa_env_horizon : packoffset(c12);\n    float4 _348_fa_time : packoffset(c13);\n    float4 _348_fa_cl_vpx : packoffset(c14);\n    float4 _348_fa_cl_vpy : packoffset(c15);\n    float4 _348_fa_cl_vpw : packoffset(c16);\n    float4 _348_fa_cl_fwd : packoffset(c17);\n    float4 _348_fa_cl_grid : packoffset(c18);\n    float4 _348_fa_cl_info : packoffset(c19);\n    float4 _348_fa_layers_a : packoffset(c20);\n    float4 _348_fa_layers_b : packoffset(c21);\n    float4 _348_fa_layers_c : packoffset(c22);\n    float4 _348_fa_layers_d : packoffset(c23);\n    float4 _348_fa_ct_a : packoffset(c24);\n    float4 _348_fa_ct_b : packoffset(c25);\n    float4 _348_fa_ct_vpx : packoffset(c26);\n    float4 _348_fa_ct_vpy : packoffset(c27);\n    float4 _348_fa_ct_vpw : packoffset(c28);\n    float4 _348_fa_ct_fwd : packoffset(c29);\n    float4 _348_fa_tr_a : packoffset(c30);\n    float4 _348_fa_tr_b : packoffset(c31);\n    float4 _348_fa_probe_sh[9] : packoffset(c32);\n    float4 _348_fa_atlas : packoffset(c41);\n    float4 _348_fa_rpa_tile : packoffset(c42);\n    float4 _348_fa_rpa_pos : packoffset(c43);\n    float4 _348_fa_rpa_bx : packoffset(c44);\n    float4 _348_fa_rpa_by : packoffset(c45);\n    float4 _348_fa_rpa_bz : packoffset(c46);\n    float4 _348_fa_rpb_tile : packoffset(c47);\n    float4 _348_fa_rpb_pos : packoffset(c48);\n    float4 _348_fa_rpb_bx : packoffset(c49);\n    float4 _348_fa_rpb_by : packoffset(c50);\n    float4 _348_fa_rpb_bz : packoffset(c51);\n    float4 _348_fa_gi : packoffset(c52);\n    float4 _348_fa_gi_px : packoffset(c53);\n    float4 _348_fa_pv : packoffset(c54);\n    float4 _348_fa_retro : packoffset(c55);\n    float4 _348_fa_retro_b : packoffset(c56);\n    float4 _348_fa_layers_e : packoffset(c57);\n    float4 _348_fa_layers_f : packoffset(c58);\n    float4 _348_fa_leaf_a : packoffset(c59);\n    float4 _348_fa_leaf_b : packoffset(c60);\n    float4 _348_fa_weather : packoffset(c61);\n    float4 _348_fa_weather2 : packoffset(c62);\n    float4 _348_fa_weather3 : packoffset(c63);\n    float4 _348_fa_weather4 : packoffset(c64);\n    float4 _348_fa_camera_pos_r : packoffset(c65);\n    float4 _348_fa_stereo_px : packoffset(c66);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1347_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1347_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1347_fa_shadow_info[4] : packoffset(c20);\n    float4 _1347_fa_shadow_split : packoffset(c24);\n    float4 _1347_fa_shadow_cfg : packoffset(c25);\n    float4 _1347_fa_shadow_bias : packoffset(c26);\n    float4 _1347_fa_shadow_eye : packoffset(c27);\n    float4 _1347_fa_shadow_fwd : packoffset(c28);\n    float4 _1347_fa_shadow_lcfg : packoffset(c29);\n    float4 _1347_fa_vsm_win[12] : packoffset(c30);\n    float4 _1347_fa_vsm_ax : packoffset(c42);\n    float4 _1347_fa_vsm_ay : packoffset(c43);\n    float4 _1347_fa_vsm_az : packoffset(c44);\n    float4 _1347_fa_vsm_sel : packoffset(c45);\n    float4 _1347_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _3957_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_light_tex : register(t1);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_348_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_348_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _416_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _416_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _536 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _549 = (c - (ru * hx)) - p;\n        float3 _555 = ru * (2.0f * hx);\n        float _561 = max(dot(_555, _555), 9.9999999392252902907785028219223e-09f);\n        float _565 = dot(_549, _555);\n        float t = clamp((-_565) / _561, 0.0f, 1.0f);\n        if (_536)\n        {\n            float _580 = dot(r, _555);\n            float _586 = _561 - (_580 * _580);\n            if (abs(_586) > (9.9999997473787516355514526367188e-06f * _561))\n            {\n                t = clamp(((dot(r, _549) * _580) - _565) / _586, 0.0f, 1.0f);\n            }\n        }\n        return (p + _549) + (_555 * t);\n    }\n    float3 q = p;\n    float _618 = dot(r, axis);\n    bool _626;\n    if (_536)\n    {\n        _626 = abs(_618) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _626 = _536;\n    }\n    if (_626)\n    {\n        float _636 = dot(c - p, axis) / _618;\n        if (_636 > 0.0f)\n        {\n            q = p + (r * _636);\n        }\n    }\n    float3 _649 = q - c;\n    float2 xy = float2(dot(_649, ru), dot(_649, uu));\n    if (shape > 0.5f)\n    {\n        float _664 = length(xy);\n        if (_664 > hx)\n        {\n            xy *= (hx / _664);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _215 = abs(d);\n    float _219 = _215.x;\n    float _222 = _215.y;\n    bool _223 = _219 >= _222;\n    bool _232;\n    if (_223)\n    {\n        _232 = _219 >= _215.z;\n    }\n    else\n    {\n        _232 = _223;\n    }\n    int _233;\n    if (_232)\n    {\n        _233 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _248;\n        if (_222 >= _215.z)\n        {\n            _248 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _248 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _233 = _248;\n    }\n    return _233;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _455 = dot(d, right);\n    float _459 = dot(d, up);\n    float _470;\n    if (((_455 * _455) + (_459 * _459)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _470 = atan2(_459, _455) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _470 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_470 - floor(_470)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _702 = fa_light_base(param);\n    bool _706 = _348_fa_ambient.w > 4.5f;\n    int param_1 = _702;\n    float4 _710 = fa_light_texel(param_1);\n    int param_2 = _702 + 1;\n    float4 _715 = fa_light_texel(param_2);\n    float _718 = _715.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _730 = _706 && (_718 > 2.5f);\n    fa_light_is_area = _730;\n    bool _732 = _718 < 0.5f;\n    float3 l;\n    if (_732)\n    {\n        l = normalize(_710.xyz);\n        if (_706)\n        {\n            int param_3 = _702 + 6;\n            float4 _747 = fa_light_texel(param_3);\n            if (_747.z > 0.5f)\n            {\n                int param_4 = _702 + 4;\n                float4 _757 = fa_light_texel(param_4);\n                int param_5 = _702 + 5;\n                float4 _762 = fa_light_texel(param_5);\n                float2 param_6 = _747.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _757.xyz) * _757.w, (-dot(world_pos, _762.xyz)) * _762.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _792 = _710.xyz;\n        float3 _794 = _792 - world_pos;\n        float3 to_light = _794;\n        float _797 = length(_794);\n        float reach = _797;\n        bool front = true;\n        if (_730)\n        {\n            int param_8 = _702 + 7;\n            reach = max(_797 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _702 + 4;\n            float4 _820 = fa_light_texel(param_9);\n            int param_10 = _702 + 5;\n            float4 _825 = fa_light_texel(param_10);\n            int param_11 = _702 + 6;\n            float4 _830 = fa_light_texel(param_11);\n            float _831 = _830.w;\n            int param_12 = _702 + 2;\n            float3 _838 = normalize(fa_light_texel(param_12).xyz);\n            bool _840 = _831 > 1.5f;\n            bool _848;\n            if (!_840)\n            {\n                _848 = dot(_838, to_light) < 0.0f;\n            }\n            else\n            {\n                _848 = _840;\n            }\n            front = _848;\n            float3 r = 0.0f.xxx;\n            float3 _857 = _348_fa_camera_pos.xyz - world_pos;\n            bool _861 = dot(n, n) > 0.5f;\n            bool _869;\n            if (_861)\n            {\n                _869 = dot(_857, _857) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _869 = _861;\n            }\n            if (_869)\n            {\n                r = reflect(-normalize(_857), normalize(n));\n            }\n            float3 param_13 = _792;\n            float3 param_14 = _838;\n            float3 param_15 = _820.xyz;\n            float3 param_16 = _825.xyz;\n            float param_17 = _820.w;\n            float param_18 = _825.w;\n            float param_19 = _831;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _905 = length(to_light);\n        dist = _905;\n        l = to_light / max(_905, 9.9999997473787516355514526367188e-05f).xxx;\n        float _919 = reach / max(_710.w, 0.001000000047497451305389404296875f);\n        float _925 = clamp(1.0f - (_919 * _919), 0.0f, 1.0f);\n        float _927;\n        if (front)\n        {\n            _927 = _925 * _925;\n        }\n        else\n        {\n            _927 = 0.0f;\n        }\n        atten = _927;\n        bool _938 = _718 < 2.5f;\n        if ((_718 > 1.5f) && _938)\n        {\n            int param_22 = _702 + 2;\n            float4 _946 = fa_light_texel(param_22);\n            float _956 = _946.w;\n            int param_23 = _702 + 3;\n            float4 _961 = fa_light_texel(param_23);\n            float _962 = _961.x;\n            float cos_inner = _962;\n            if (_962 > 1.5f)\n            {\n                cos_inner = lerp(_956, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_956, cos_inner, dot(-l, normalize(_946.xyz)));\n        }\n        if (_706 && (_718 < 1.5f))\n        {\n            int param_24 = _702 + 6;\n            float4 _986 = fa_light_texel(param_24);\n            if (_986.z > 0.5f)\n            {\n                float3 _994 = -to_light;\n                int param_25 = _702 + 4;\n                int param_26 = _702 + 5;\n                float3 _1008 = fa_light_texel(param_25).xyz;\n                float3 _1012 = fa_light_texel(param_26).xyz;\n                float3 _1021 = float3(dot(_994, _1008), dot(_994, _1012), dot(_994, cross(_1008, _1012)));\n                float3 param_27 = _1021;\n                int _1025 = fa_cube_face(param_27);\n                int param_28 = _1025;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1052 = float2(dot(_1021, cross(param_29, param_30)), dot(_1021, param_30)) / max(dot(_1021, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1056 = _1025 / 3;\n                float2 param_31 = _986.xy + (float2(float(_1025 - (_1056 * 3)), float(_1056)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1052.x), 0.5f - (0.5f * _1052.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _702 + 7;\n            float4 _1086 = fa_light_texel(param_33);\n            if (_1086.z > 0.5f)\n            {\n                int param_34 = _702 + 2;\n                int param_35 = _702 + 4;\n                int param_36 = _702 + 5;\n                float2 param_37 = _1086.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_706 && _938)\n            {\n                int param_42 = _702 + 6;\n                float4 _1133 = fa_light_texel(param_42);\n                int param_43 = _702 + 7;\n                float4 _1138 = fa_light_texel(param_43);\n                bool _1141 = _1133.z > 0.5f;\n                bool _1148;\n                if (!_1141)\n                {\n                    _1148 = _1138.z > 0.5f;\n                }\n                else\n                {\n                    _1148 = _1141;\n                }\n                if (_1148)\n                {\n                    int param_44 = _702 + 2;\n                    float4 _1155 = fa_light_texel(param_44);\n                    float3 _1159 = normalize(_1155.xyz);\n                    int param_45 = _702 + 4;\n                    float4 _1164 = fa_light_texel(param_45);\n                    int param_46 = _702 + 5;\n                    float4 _1169 = fa_light_texel(param_46);\n                    if (_1141)\n                    {\n                        float3 _1177 = -to_light;\n                        float _1184 = _1155.w;\n                        float _1200 = 0.5f / max(dot(_1177, _1159) * (sqrt(max(1.0f - (_1184 * _1184), 0.0f)) / max(_1184, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1133.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1177, _1164.xyz) * _1200), 0.5f - (dot(_1177, _1169.xyz) * _1200));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1138.z > 0.5f)\n                    {\n                        float2 param_49 = _1138.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1159;\n                        float3 param_52 = _1164.xyz;\n                        float3 param_53 = _1169.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _4018 = _715.xyz * atten;\n    if (_706)\n    {\n        _4018 *= fa_light_tint;\n    }\n    int _1269;\n    if (_732)\n    {\n        _1269 = 0;\n    }\n    else\n    {\n        _1269 = ((_718 > 1.5f) && (_718 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _4029 = { l, _4018, atten, 1.0f, dist, _1269 };\n    return _4029;\n}\n\nbool fa_light_reaches(int li)\n{\n    if (_348_fa_gi_px.y < 0.5f)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5f) & (int(_348_fa_gi_px.y + 0.5f) - 1)) != 0;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1335;\n    if (i == 0)\n    {\n        _1335 = _1347_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1353;\n        if (i == 1)\n        {\n            _1353 = _1347_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1361;\n            if (i == 2)\n            {\n                _1361 = _1347_fa_shadow_split.z;\n            }\n            else\n            {\n                _1361 = _1347_fa_shadow_split.w;\n            }\n            _1353 = _1361;\n        }\n        _1335 = _1353;\n    }\n    return _1335;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_1347_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _1808 = fa_vsm_texel(param);\n    int _1811 = entry & 3;\n    float _1814;\n    if (_1811 == 0)\n    {\n        _1814 = _1808.x;\n    }\n    else\n    {\n        float _1822;\n        if (_1811 == 1)\n        {\n            _1822 = _1808.y;\n        }\n        else\n        {\n            float _1830;\n            if (_1811 == 2)\n            {\n                _1830 = _1808.z;\n            }\n            else\n            {\n                _1830 = _1808.w;\n            }\n            _1822 = _1830;\n        }\n        _1814 = _1822;\n    }\n    return _1814;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _1857 = 0.125f * exp2(float(level));\n    float _1863 = exp2(float(got - level));\n    float _1886 = _1857 * _1863;\n    return float4(_1347_fa_vsm_win[got].xy + (floor((page + floor(((_1347_fa_vsm_win[level].xy - _1347_fa_vsm_win[got].xy) / _1857.xx) + 0.5f.xx)) / _1863.xx) * _1886), _1886, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _1905 = 0.125f * exp2(float(level));\n    float2 _1914 = floor((at - _1347_fa_vsm_win[level].xy) / _1905.xx);\n    float _1916 = _1914.x;\n    bool _1917 = _1916 < 0.0f;\n    bool _1924;\n    if (!_1917)\n    {\n        _1924 = _1914.y < 0.0f;\n    }\n    else\n    {\n        _1924 = _1917;\n    }\n    bool _1931;\n    if (!_1924)\n    {\n        _1931 = _1916 >= 64.0f;\n    }\n    else\n    {\n        _1931 = _1924;\n    }\n    bool _1938;\n    if (!_1931)\n    {\n        _1938 = _1914.y >= 64.0f;\n    }\n    else\n    {\n        _1938 = _1931;\n    }\n    if (_1938)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _1955 = (int2(_1347_fa_vsm_win[level].zw + 0.5f.xx) + int2(_1914)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_1955.y * 64) + _1955.x;\n    float _1967 = fa_vsm_entry(param, param_1);\n    if (_1967 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _1981 = (int(_1967 + 0.5f) >> 14) & 15;\n    if (_1981 != level)\n    {\n        int param_2 = level;\n        int param_3 = _1981;\n        float2 param_4 = _1914;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _1967);\n    }\n    return float4(_1347_fa_vsm_win[level].xy + (_1914 * _1905), _1905, _1967);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2018 = int(found.w + 0.5f);\n    int _2026 = (_2018 & 16383) - 1;\n    int _2032 = int(_1347_fa_vsm_az.w + 0.5f);\n    float _2036 = found.z * 0.0078125f;\n    float _2041;\n    if (_1347_fa_shadow_bias.y > 0.0f)\n    {\n        _2041 = _1347_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2041 = found.z * 0.01171875f;\n    }\n    float _2054 = _2041 * b.z;\n    int _2080 = _2026 / _2032;\n    float2 _2091 = float2(float(_2026 - (_2080 * _2032)), float(_2080)) * 136.0f;\n    uv = ((_2091 + 4.0f.xx) + clamp((((a.xy + (a.zw * _2054)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1347_fa_vsm_atlas.xy;\n    rect = float4((_2091 + 0.5f.xx) / _1347_fa_vsm_atlas.xy, (_2091 + 135.5f.xx) / _1347_fa_vsm_atlas.xy);\n    float _2125 = max(_1347_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _2130;\n    if (_1347_fa_shadow_bias.x > 0.0f)\n    {\n        _2130 = _1347_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2130 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _2054)) - _1347_fa_vsm_ax.w) * _1347_fa_vsm_ay.w, 0.0f, 1.0f) - ((_2130 * (1.0f + (0.5f * b.w))) / _2125), _2036, _2125, ((_2036 * min(b.w, 3.0f)) * 0.5f) / _2125);\n    fa_vsm_fresh = float(_2018 >> 18);\n    return (_2018 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _1654 = max(_1347_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _1659 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1665 = sqrt(1.0f - (_1659 * _1659));\n    float _1673 = min(_1665 / max(_1659, 0.20000000298023223876953125f), 4.0f);\n    float _1678;\n    if (_1347_fa_shadow_bias.y > 0.0f)\n    {\n        _1678 = _1347_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1678 = 1.5f * _1347_fa_shadow_info[ci].x;\n    }\n    float4 _1703 = mul(float4(world + (n * (_1678 * _1665)), 1.0f), _1347_fa_shadow_mat[ci]);\n    rect = _1347_fa_shadow_rect[ci];\n    uv = _1703.xy;\n    z = 0.0f.xxxx;\n    float _1712 = _1703.x;\n    bool _1715 = _1712 < rect.x;\n    bool _1724;\n    if (!_1715)\n    {\n        _1724 = _1712 > rect.z;\n    }\n    else\n    {\n        _1724 = _1715;\n    }\n    bool _1733;\n    if (!_1724)\n    {\n        _1733 = _1703.y < rect.y;\n    }\n    else\n    {\n        _1733 = _1724;\n    }\n    bool _1742;\n    if (!_1733)\n    {\n        _1742 = _1703.y > rect.w;\n    }\n    else\n    {\n        _1742 = _1733;\n    }\n    bool _1749;\n    if (!_1742)\n    {\n        _1749 = _1703.z > 1.0f;\n    }\n    else\n    {\n        _1749 = _1742;\n    }\n    if (_1749)\n    {\n        return false;\n    }\n    float _1758;\n    if (_1347_fa_shadow_bias.x > 0.0f)\n    {\n        _1758 = _1347_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1758 = 1.5f * _1347_fa_shadow_info[ci].x;\n    }\n    z = float4(_1703.z - ((_1758 * (1.0f + (0.5f * _1673))) / _1654), _1347_fa_shadow_info[ci].x, _1654, ((_1347_fa_shadow_info[ci].x * min(_1673, 3.0f)) * 0.5f) / _1654);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1394 = fa_shadow_depth(param, param_1);\n    float _1398;\n    if (conv.x < 0.5f)\n    {\n        _1398 = _1394;\n    }\n    else\n    {\n        _1398 = (conv.y * conv.z) / (conv.z - (_1394 * (conv.z - conv.y)));\n    }\n    return _1398;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1296;\n    if (gl_FragCoord.x >= _348_fa_stereo_px.x)\n    {\n        _1296 = _348_fa_stereo_px.x;\n    }\n    else\n    {\n        _1296 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1296, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1444 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1450 = float2(cos(_1444), sin(_1444));\n    float2 dir = _1450;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1459;\n        if (k < 0.0f)\n        {\n            _1459 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1459 = k;\n        }\n        float _1483 = clamp((_1459 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1502 = sqrt((float(i) + 0.5f) * 0.0625f) * _1483;\n            float2 param_3 = uv + (dir * (_1347_fa_shadow_bias.zw * _1502));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1516 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1516 < (zr - (_1502 * plane)))\n            {\n                sum += _1516;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1544 = sum / cnt;\n        float _1554;\n        if (k < 0.0f)\n        {\n            _1554 = (-k) / max(_1544, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1554 = k;\n        }\n        fa_shadow_want = ((max(zr - _1544, 0.0f) * unit) * _1554) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _1450;\n    }\n    float lit = 0.0f;\n    int _1589 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1589; i_1++)\n    {\n        float _1608 = sqrt((float(i_1) + 0.5f) / float(_1589)) * radius;\n        float2 param_7 = uv + (dir * (_1347_fa_shadow_bias.zw * _1608));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1608 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1589);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_348_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3116 = int(_1347_fa_shadow_cfg.x + 0.5f);\n    if (_3116 < 1)\n    {\n        return 1.0f;\n    }\n    bool _3125 = _1347_fa_shadow_lcfg.y > 0.5f;\n    float _3135 = dot(world - _1347_fa_shadow_eye.xyz, _1347_fa_shadow_fwd.xyz);\n    float _3138;\n    if (_3125)\n    {\n        _3138 = _1347_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3116 - 1;\n        _3138 = fa_shadow_split_at(param);\n    }\n    if (_3135 > _3138)\n    {\n        return 1.0f;\n    }\n    int _3160 = int(_1347_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3125)\n    {\n        int _3177 = int(_1347_fa_vsm_sel.w + 0.5f);\n        float _3192 = log2(max(((_1347_fa_vsm_sel.x * _3135) + _1347_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _1347_fa_vsm_sel.z;\n        int _3197 = clamp(int(floor(_3192)), 0, _3177);\n        own = _3197;\n        if (((_1347_fa_shadow_cfg.y > 0.0f) && (_3192 > 0.0f)) && (_3197 < _3177))\n        {\n            t = clamp((frac(_3192) - (1.0f - _1347_fa_shadow_cfg.y)) / _1347_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _3222 = (_3160 == 2) && (own < _3177);\n        wide = _3222;\n        int _3224;\n        if (_3222)\n        {\n            _3224 = min((own + 2), _3177);\n        }\n        else\n        {\n            _3224 = own;\n        }\n        m = _3224;\n        end = _3177 + 1;\n        tries = _3177 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _3240 = _3116 > 1;\n        bool _3247;\n        if (_3240)\n        {\n            _3247 = _3135 > _1347_fa_shadow_split.x;\n        }\n        else\n        {\n            _3247 = _3240;\n        }\n        if (_3247)\n        {\n            m = 1;\n        }\n        bool _3251 = _3116 > 2;\n        bool _3258;\n        if (_3251)\n        {\n            _3258 = _3135 > _1347_fa_shadow_split.y;\n        }\n        else\n        {\n            _3258 = _3251;\n        }\n        if (_3258)\n        {\n            m = 2;\n        }\n        bool _3262 = _3116 > 3;\n        bool _3269;\n        if (_3262)\n        {\n            _3269 = _3135 > _1347_fa_shadow_split.z;\n        }\n        else\n        {\n            _3269 = _3262;\n        }\n        if (_3269)\n        {\n            m = 3;\n        }\n        int _3273 = min(_3116, 4);\n        end = _3273;\n        tries = _3273;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_3125)\n    {\n        pa = float4(dot(world, _1347_fa_vsm_ax.xyz), dot(world, _1347_fa_vsm_ay.xyz), dot(n, _1347_fa_vsm_ax.xyz), dot(n, _1347_fa_vsm_ay.xyz));\n        float _3309 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _3315 = sqrt(1.0f - (_3309 * _3309));\n        pb = float4(dot(world, _1347_fa_vsm_az.xyz), dot(n, _1347_fa_vsm_az.xyz), _3315, min(_3315 / max(_3309, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _3408;\n    int _3479;\n    float _3507;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_3125)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3362 = fa_vsm_page_at(param_1, param_2);\n            float _3364 = _3362.w;\n            bool _3365 = _3364 >= 0.0f;\n            has = _3365;\n            none = (_3364 > (-1.5f)) && (!_3365);\n            if (_3365)\n            {\n                float4 param_3 = _3362;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3385 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3385;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3401 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3401;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _3408 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _3408 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _3160;\n            float param_25 = _1347_fa_shadow_cfg.w;\n            float param_26 = _3408;\n            float _3450 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _3450;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _3479 = end;\n            }\n            else\n            {\n                _3479 = m + 1;\n            }\n            m = _3479;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3125)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_1347_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _3507 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _3507 = _1347_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _3526 = _1347_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _3507, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_3135 - (fa_shadow_split_at(param_29) - _3526)) / _3526, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_3125)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_3125)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _3575 = max(_1347_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _1347_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_3135 - (_1347_fa_shadow_split.x - _3575)) / _3575, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _3596;\n        if ((found + 1) < _3116)\n        {\n            _3596 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3596 = 1.0f;\n        }\n        s = lerp(s, _3596, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _3624 = fa_shadow_sun(param, param_1, param_2);\n    return _3624;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _2190 = int(face.y + 0.5f);\n    int _2201 = 32 >> _2190;\n    int _2204 = 32 >> ((want < _2190) ? _2190 : want);\n    int n = _2204;\n    float2 _2216 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _2228 = int2(clamp(floor(_2216 * float(_2204)), 0.0f.xx, float(_2204 - 1).xx));\n    int2 page = _2228;\n    int _2246 = (((((_2201 * _2201) - (_2204 * _2204)) * 4) / 3) + (_2228.y * _2204)) + _2228.x;\n    int param = int(face.x + 0.5f) + (_2246 >> 2);\n    float4 _2256 = fa_light_texel(param);\n    int _2259 = _2246 & 3;\n    float _2263;\n    if (_2259 == 0)\n    {\n        _2263 = _2256.x;\n    }\n    else\n    {\n        float _2271;\n        if (_2259 == 1)\n        {\n            _2271 = _2256.y;\n        }\n        else\n        {\n            float _2279;\n            if (_2259 == 2)\n            {\n                _2279 = _2256.z;\n            }\n            else\n            {\n                _2279 = _2256.w;\n            }\n            _2271 = _2279;\n        }\n        _2263 = _2271;\n    }\n    if (_2263 < 0.5f)\n    {\n        return -1;\n    }\n    int _2298 = int(_2263 + 0.5f);\n    int _2302 = (_2298 >> 14) & 15;\n    int _2304 = 32 >> _2302;\n    n = _2304;\n    float _2307 = float(_2304);\n    page = int2(clamp(floor(_2216 * _2307), 0.0f.xx, float(_2304 - 1).xx));\n    int _2319 = (_2298 & 16383) - 1;\n    int _2324 = int(_1347_fa_vsm_az.w + 0.5f);\n    float _2335 = ((2.0f * face.z) * q.z) / (_2307 * 128.0f);\n    float _2340;\n    if (biases.y > 0.0f)\n    {\n        _2340 = biases.y;\n    }\n    else\n    {\n        _2340 = 1.5f * _2335;\n    }\n    float3 _2354 = q + (dq * _2340);\n    float _2362 = _2354.z;\n    int _2382 = _2319 / _2324;\n    float2 _2392 = float2(float(_2319 - (_2382 * _2324)), float(_2382)) * 136.0f;\n    uv = ((_2392 + 4.0f.xx) + clamp(((((_2354.xy / ((2.0f * face.z) * max(_2362, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1347_fa_vsm_atlas.xy;\n    rect = float4((_2392 + 0.5f.xx) / _1347_fa_vsm_atlas.xy, (_2392 + 135.5f.xx) / _1347_fa_vsm_atlas.xy);\n    float _2422;\n    if (biases.x > 0.0f)\n    {\n        _2422 = biases.x;\n    }\n    else\n    {\n        _2422 = 1.5f * _2335;\n    }\n    z = float4(_2362 - (_2422 * (1.0f + (0.5f * biases.z))), _2335, (_2335 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_2298 >> 18);\n    return _2302;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2456 = _348_fa_pbr.z < 0.5f;\n    bool _2463;\n    if (!_2456)\n    {\n        _2463 = _1347_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2463 = _2456;\n    }\n    if (_2463)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1347_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2476 = fa_light_texel(param);\n    float _2477 = _2476.x;\n    if (_2477 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2486 = int(_2477 + 0.5f);\n    int param_1 = _2486;\n    float4 _2490 = fa_light_texel(param_1);\n    int param_2 = _2486 + 1;\n    float4 _2495 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2498 = _2490.y;\n    if (_2498 > 0.0f)\n    {\n        float _2515 = 1.0f - smoothstep(0.75f * _2498, _2498, length(world - _1347_fa_shadow_eye.xyz));\n        fade = _2515;\n        if (_2515 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _2523 = _2490.x;\n    bool _2524 = _2523 > 2.5f;\n    int face = 0;\n    bool _2528 = _2523 > 3.5f;\n    bool _2540;\n    if (!_2528)\n    {\n        bool _2533 = !_2524;\n        bool _2539;\n        if (_2533)\n        {\n            _2539 = _2523 > 1.5f;\n        }\n        else\n        {\n            _2539 = _2533;\n        }\n        _2540 = _2539;\n    }\n    else\n    {\n        _2540 = _2528;\n    }\n    if (_2540)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2554 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2560 = sqrt(1.0f - (_2554 * _2554));\n    int _2565 = int(_2490.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2524)\n    {\n        int param_4 = _2486 + 2;\n        float4 _2584 = fa_light_texel(param_4);\n        int param_5 = (_2486 + 3) + face;\n        float4 _2591 = fa_light_texel(param_5);\n        if (_2591.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _2602 = world - lpos;\n        float3 axis;\n        if (_2528)\n        {\n            int param_6 = face;\n            float3 param_7 = _2602;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2560;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2486 + 4;\n            float3 _2632 = fa_light_texel(param_12).xyz;\n            int param_13 = _2486 + 5;\n            float3 _2638 = fa_light_texel(param_13).xyz;\n            int param_14 = _2486 + 6;\n            float3 _2644 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_2602, _2632), dot(_2602, _2638), dot(_2602, _2644));\n            float3 _2664 = float3(dot(n, _2632), dot(n, _2638), dot(n, _2644));\n            axis = _2664;\n            dq = _2664 * _2560;\n        }\n        planes = _2584.xy;\n        bool _2674 = q.z < _2584.x;\n        bool _2683;\n        if (!_2674)\n        {\n            _2683 = q.z > planes.y;\n        }\n        else\n        {\n            _2683 = _2674;\n        }\n        bool _2696;\n        if (!_2683)\n        {\n            _2696 = abs(q.x) > (_2584.w * q.z);\n        }\n        else\n        {\n            _2696 = _2683;\n        }\n        bool _2709;\n        if (!_2696)\n        {\n            _2709 = abs(q.y) > (_2584.w * q.z);\n        }\n        else\n        {\n            _2709 = _2696;\n        }\n        if (_2709)\n        {\n            return 1.0f;\n        }\n        float _2716 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_2495.xy, min(sqrt(1.0f - (_2716 * _2716)) / max(abs(dot(n, _2602)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_2591.xy, _2584.w, 0.0f);\n        int _2790 = clamp(int(floor(log2(max(max((_1347_fa_vsm_sel.x * dot(world - _1347_fa_shadow_eye.xyz, _1347_fa_shadow_fwd.xyz)) + _1347_fa_vsm_sel.y, 0.0f) / max(_2584.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _2495.z)), int(_2591.z + 0.5f), 5);\n        own = _2790;\n        bool _2795 = (_2565 == 2) && (_2790 < 5);\n        wide = _2795;\n        tries = _2795 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _2804 = (_2486 + 2) + (face * 6);\n        int param_15 = _2804;\n        int param_16 = _2804 + 1;\n        int param_17 = _2804 + 3;\n        float4 _2818 = fa_light_texel(param_17);\n        int param_18 = _2804 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _2804 + 5;\n        float4 _2827 = fa_light_texel(param_19);\n        float _2839 = _2827.x * max(dot(_2818, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _2856 = clamp(dot(n, _2818.xyz), -1.0f, 1.0f);\n        float _2875 = min(sqrt(1.0f - (_2856 * _2856)) / max(abs(dot(n, world - lpos)) / max(dot(_2818, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _2878 = _2495.y;\n        float _2880;\n        if (_2878 > 0.0f)\n        {\n            _2880 = _2878;\n        }\n        else\n        {\n            _2880 = 1.5f * _2839;\n        }\n        float4 _2900 = float4(world + (n * (_2880 * _2560)), 1.0f);\n        float _2904 = dot(_2818, _2900);\n        if (_2904 < _2827.y)\n        {\n            return 1.0f;\n        }\n        float2 _2921 = float2(dot(fa_light_texel(param_15), _2900), dot(fa_light_texel(param_16), _2900)) / _2904.xx;\n        uv = _2921;\n        bool _2926 = _2921.x < rect.x;\n        bool _2935;\n        if (!_2926)\n        {\n            _2935 = uv.x > rect.z;\n        }\n        else\n        {\n            _2935 = _2926;\n        }\n        bool _2944;\n        if (!_2935)\n        {\n            _2944 = uv.y < rect.y;\n        }\n        else\n        {\n            _2944 = _2935;\n        }\n        bool _2953;\n        if (!_2944)\n        {\n            _2953 = uv.y > rect.w;\n        }\n        else\n        {\n            _2953 = _2944;\n        }\n        if (_2953)\n        {\n            return 1.0f;\n        }\n        float _2959 = _2495.x;\n        float _2961;\n        if (_2959 > 0.0f)\n        {\n            _2961 = _2959;\n        }\n        else\n        {\n            _2961 = 1.5f * _2839;\n        }\n        z = float4(_2904 - (_2961 * (1.0f + (0.5f * _2875))), _2839, (_2839 * min(_2875, 3.0f)) * 0.5f, 0.0f);\n        planes = _2827.yz;\n    }\n    float s = -1.0f;\n    int _3001;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _3033;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2524)\n        {\n            if (wide)\n            {\n                _3001 = min((own + 2), 5);\n            }\n            else\n            {\n                _3001 = own;\n            }\n            int param_20 = _3001;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3022 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3022;\n            if (_3022 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3033 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _3033 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _2565;\n        float param_37 = _2490.w;\n        float param_38 = _3033;\n        float _3076 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_3076 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _3076;\n        if (_2524)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _3096;\n    if (s < 0.0f)\n    {\n        _3096 = 1.0f;\n    }\n    else\n    {\n        _3096 = lerp(1.0f, s, fade);\n    }\n    return _3096;\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _3640 = fa_light_sample_n(param, param_1, param_2);\n    float3 _4031 = _3640.color;\n    float _4032 = _3640.attenuation;\n    float _4033 = _3640.shadow;\n    int param_3 = li;\n    if (!fa_light_reaches(param_3))\n    {\n        _4031 = 0.0f.xxx;\n        _4032 = 0.0f;\n        LightSample _4048 = { _3640.direction, 0.0f.xxx, 0.0f, _4033, _3640._distance, _3640.type };\n        return _4048;\n    }\n    if ((_3640.type == 0) && (li == 0))\n    {\n        float4 param_4 = coord;\n        float3 param_5 = gn;\n        float3 param_6 = _3640.direction;\n        float _3666 = fa_shadow(param_4, param_5, param_6);\n        _4033 = _3666;\n        _4031 *= _3666;\n    }\n    else\n    {\n        bool _3677 = _3640.type != 0;\n        bool _3683;\n        if (_3677)\n        {\n            _3683 = _4032 > 0.0f;\n        }\n        else\n        {\n            _3683 = _3677;\n        }\n        if (_3683)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _3640.direction;\n            float _3702 = fa_shadow_local(param_9, param_10, param_11, param_12, param_13);\n            _4033 = _3702;\n            _4031 *= _3702;\n        }\n    }\n    LightSample _4055 = { _3640.direction, _4031, _4032, _4033, _3640._distance, _3640.type };\n    return _4055;\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _3715 = _348_fa_fog.w > 0.0f;\n    bool _3722;\n    if (!_3715)\n    {\n        _3722 = _348_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3722 = _3715;\n    }\n    if (_3722)\n    {\n        float3 _3730 = world_pos - _348_fa_camera_pos.xyz;\n        float _3736 = dot(_3730, _348_fa_fog_c.xyz);\n        bool _3740 = _348_fa_fog_c.w > 0.5f;\n        float _3741;\n        if (_3740)\n        {\n            _3741 = _3736;\n        }\n        else\n        {\n            _3741 = length(_3730);\n        }\n        float _3753 = _3741 - _348_fa_fog_b.x;\n        if (_3753 > 0.0f)\n        {\n            float _3762 = _348_fa_fog.w * _3753;\n            float tau = _3762 * _3762;\n            if (_348_fa_fog_b.y > 0.0f)\n            {\n                float _3778;\n                if (_3740)\n                {\n                    _3778 = world_pos.y - (_348_fa_fog_c.y * _3736);\n                }\n                else\n                {\n                    _3778 = _348_fa_camera_pos.y;\n                }\n                float _3799 = lerp(_3778, world_pos.y, clamp(_348_fa_fog_b.x / _3741, 0.0f, 1.0f));\n                float _3803 = world_pos.y - _3799;\n                float _3808 = _3799 - _348_fa_fog_b.z;\n                float _3813 = world_pos.y - _348_fa_fog_b.z;\n                bool _3816 = _3808 <= 0.0f;\n                bool _3817 = !_3816;\n                bool _3823;\n                if (_3817)\n                {\n                    _3823 = _348_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3823 = _3816;\n                }\n                float _3824;\n                if (_3823)\n                {\n                    _3824 = _348_fa_fog_b.y;\n                }\n                else\n                {\n                    _3824 = _348_fa_fog_b.y * exp(-min(_348_fa_fog_b.w * _3808, 80.0f));\n                }\n                bool _3851;\n                if (_3817)\n                {\n                    _3851 = _348_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3851 = _3816;\n                }\n                float _3852;\n                if (_3851)\n                {\n                    _3852 = _348_fa_fog_b.y * _3808;\n                }\n                else\n                {\n                    _3852 = (_348_fa_fog_b.y * (1.0f - exp(-min(_348_fa_fog_b.w * _3808, 80.0f)))) / _348_fa_fog_b.w;\n                }\n                bool _3877 = _3813 <= 0.0f;\n                bool _3884;\n                if (!_3877)\n                {\n                    _3884 = _348_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3884 = _3877;\n                }\n                float _3885;\n                if (_3884)\n                {\n                    _3885 = _348_fa_fog_b.y * _3813;\n                }\n                else\n                {\n                    _3885 = (_348_fa_fog_b.y * (1.0f - exp(-min(_348_fa_fog_b.w * _3813, 80.0f)))) / _348_fa_fog_b.w;\n                }\n                float _3912;\n                if (abs(_3803) < 0.001000000047497451305389404296875f)\n                {\n                    _3912 = _3824;\n                }\n                else\n                {\n                    _3912 = (_3885 - _3852) / _3803;\n                }\n                tau += (_3753 * max(_3912, 0.0f));\n            }\n            result = lerp(result, _348_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _3950 = normalize(v_normal);\n    float3 lit = _348_fa_ambient.xyz * _3957_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3950;\n        float4 param_3 = v_shadow;\n        LightSample _3982 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_3957_base.xyz * _3982.color) * max(dot(_3950, _3982.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _4005 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_4005, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_348",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1347",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3957",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_348",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1347",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3957",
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
