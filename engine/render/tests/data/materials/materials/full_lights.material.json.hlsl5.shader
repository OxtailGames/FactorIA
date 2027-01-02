{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "11208b474ae69b8c4e1cbcff25ea808b17f3903202d392d59cfcbb4f6365f6f9",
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
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _350_fa_camera_pos : packoffset(c0);\n    float4 _350_fa_ambient : packoffset(c1);\n    float4 _350_fa_base_color : packoffset(c2);\n    float4 _350_fa_emissive : packoffset(c3);\n    float4 _350_fa_model_emissive : packoffset(c4);\n    float4 _350_fa_pbr : packoffset(c5);\n    float4 _350_fa_maps : packoffset(c6);\n    float4 _350_fa_fog : packoffset(c7);\n    float4 _350_fa_fog_b : packoffset(c8);\n    float4 _350_fa_fog_c : packoffset(c9);\n    float4 _350_fa_counts : packoffset(c10);\n    float4 _350_fa_env_sky : packoffset(c11);\n    float4 _350_fa_env_horizon : packoffset(c12);\n    float4 _350_fa_time : packoffset(c13);\n    float4 _350_fa_cl_vpx : packoffset(c14);\n    float4 _350_fa_cl_vpy : packoffset(c15);\n    float4 _350_fa_cl_vpw : packoffset(c16);\n    float4 _350_fa_cl_fwd : packoffset(c17);\n    float4 _350_fa_cl_grid : packoffset(c18);\n    float4 _350_fa_cl_info : packoffset(c19);\n    float4 _350_fa_layers_a : packoffset(c20);\n    float4 _350_fa_layers_b : packoffset(c21);\n    float4 _350_fa_layers_c : packoffset(c22);\n    float4 _350_fa_layers_d : packoffset(c23);\n    float4 _350_fa_ct_a : packoffset(c24);\n    float4 _350_fa_ct_b : packoffset(c25);\n    float4 _350_fa_ct_vpx : packoffset(c26);\n    float4 _350_fa_ct_vpy : packoffset(c27);\n    float4 _350_fa_ct_vpw : packoffset(c28);\n    float4 _350_fa_ct_fwd : packoffset(c29);\n    float4 _350_fa_tr_a : packoffset(c30);\n    float4 _350_fa_tr_b : packoffset(c31);\n    float4 _350_fa_probe_sh[9] : packoffset(c32);\n    float4 _350_fa_atlas : packoffset(c41);\n    float4 _350_fa_rpa_tile : packoffset(c42);\n    float4 _350_fa_rpa_pos : packoffset(c43);\n    float4 _350_fa_rpa_bx : packoffset(c44);\n    float4 _350_fa_rpa_by : packoffset(c45);\n    float4 _350_fa_rpa_bz : packoffset(c46);\n    float4 _350_fa_rpb_tile : packoffset(c47);\n    float4 _350_fa_rpb_pos : packoffset(c48);\n    float4 _350_fa_rpb_bx : packoffset(c49);\n    float4 _350_fa_rpb_by : packoffset(c50);\n    float4 _350_fa_rpb_bz : packoffset(c51);\n    float4 _350_fa_gi : packoffset(c52);\n    float4 _350_fa_gi_px : packoffset(c53);\n    float4 _350_fa_pv : packoffset(c54);\n    float4 _350_fa_retro : packoffset(c55);\n    float4 _350_fa_retro_b : packoffset(c56);\n    float4 _350_fa_layers_e : packoffset(c57);\n    float4 _350_fa_layers_f : packoffset(c58);\n    float4 _350_fa_leaf_a : packoffset(c59);\n    float4 _350_fa_leaf_b : packoffset(c60);\n    float4 _350_fa_weather : packoffset(c61);\n    float4 _350_fa_weather2 : packoffset(c62);\n    float4 _350_fa_vt[5] : packoffset(c63);\n    float4 _350_fa_weather3 : packoffset(c68);\n    float4 _350_fa_weather4 : packoffset(c69);\n    float4 _350_fa_camera_pos_r : packoffset(c70);\n    float4 _350_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1349_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1349_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1349_fa_shadow_info[4] : packoffset(c20);\n    float4 _1349_fa_shadow_split : packoffset(c24);\n    float4 _1349_fa_shadow_cfg : packoffset(c25);\n    float4 _1349_fa_shadow_bias : packoffset(c26);\n    float4 _1349_fa_shadow_eye : packoffset(c27);\n    float4 _1349_fa_shadow_fwd : packoffset(c28);\n    float4 _1349_fa_shadow_lcfg : packoffset(c29);\n    float4 _1349_fa_vsm_win[12] : packoffset(c30);\n    float4 _1349_fa_vsm_ax : packoffset(c42);\n    float4 _1349_fa_vsm_ay : packoffset(c43);\n    float4 _1349_fa_vsm_az : packoffset(c44);\n    float4 _1349_fa_vsm_sel : packoffset(c45);\n    float4 _1349_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _3959_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_light_tex : register(t1);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_350_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_350_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _418_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _418_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _538 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _551 = (c - (ru * hx)) - p;\n        float3 _557 = ru * (2.0f * hx);\n        float _563 = max(dot(_557, _557), 9.9999999392252902907785028219223e-09f);\n        float _567 = dot(_551, _557);\n        float t = clamp((-_567) / _563, 0.0f, 1.0f);\n        if (_538)\n        {\n            float _582 = dot(r, _557);\n            float _588 = _563 - (_582 * _582);\n            if (abs(_588) > (9.9999997473787516355514526367188e-06f * _563))\n            {\n                t = clamp(((dot(r, _551) * _582) - _567) / _588, 0.0f, 1.0f);\n            }\n        }\n        return (p + _551) + (_557 * t);\n    }\n    float3 q = p;\n    float _620 = dot(r, axis);\n    bool _628;\n    if (_538)\n    {\n        _628 = abs(_620) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _628 = _538;\n    }\n    if (_628)\n    {\n        float _638 = dot(c - p, axis) / _620;\n        if (_638 > 0.0f)\n        {\n            q = p + (r * _638);\n        }\n    }\n    float3 _651 = q - c;\n    float2 xy = float2(dot(_651, ru), dot(_651, uu));\n    if (shape > 0.5f)\n    {\n        float _666 = length(xy);\n        if (_666 > hx)\n        {\n            xy *= (hx / _666);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _215 = abs(d);\n    float _219 = _215.x;\n    float _222 = _215.y;\n    bool _223 = _219 >= _222;\n    bool _232;\n    if (_223)\n    {\n        _232 = _219 >= _215.z;\n    }\n    else\n    {\n        _232 = _223;\n    }\n    int _233;\n    if (_232)\n    {\n        _233 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _248;\n        if (_222 >= _215.z)\n        {\n            _248 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _248 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _233 = _248;\n    }\n    return _233;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _457 = dot(d, right);\n    float _461 = dot(d, up);\n    float _472;\n    if (((_457 * _457) + (_461 * _461)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _472 = atan2(_461, _457) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _472 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_472 - floor(_472)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _704 = fa_light_base(param);\n    bool _708 = _350_fa_ambient.w > 4.5f;\n    int param_1 = _704;\n    float4 _712 = fa_light_texel(param_1);\n    int param_2 = _704 + 1;\n    float4 _717 = fa_light_texel(param_2);\n    float _720 = _717.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _732 = _708 && (_720 > 2.5f);\n    fa_light_is_area = _732;\n    bool _734 = _720 < 0.5f;\n    float3 l;\n    if (_734)\n    {\n        l = normalize(_712.xyz);\n        if (_708)\n        {\n            int param_3 = _704 + 6;\n            float4 _749 = fa_light_texel(param_3);\n            if (_749.z > 0.5f)\n            {\n                int param_4 = _704 + 4;\n                float4 _759 = fa_light_texel(param_4);\n                int param_5 = _704 + 5;\n                float4 _764 = fa_light_texel(param_5);\n                float2 param_6 = _749.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _759.xyz) * _759.w, (-dot(world_pos, _764.xyz)) * _764.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _794 = _712.xyz;\n        float3 _796 = _794 - world_pos;\n        float3 to_light = _796;\n        float _799 = length(_796);\n        float reach = _799;\n        bool front = true;\n        if (_732)\n        {\n            int param_8 = _704 + 7;\n            reach = max(_799 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _704 + 4;\n            float4 _822 = fa_light_texel(param_9);\n            int param_10 = _704 + 5;\n            float4 _827 = fa_light_texel(param_10);\n            int param_11 = _704 + 6;\n            float4 _832 = fa_light_texel(param_11);\n            float _833 = _832.w;\n            int param_12 = _704 + 2;\n            float3 _840 = normalize(fa_light_texel(param_12).xyz);\n            bool _842 = _833 > 1.5f;\n            bool _850;\n            if (!_842)\n            {\n                _850 = dot(_840, to_light) < 0.0f;\n            }\n            else\n            {\n                _850 = _842;\n            }\n            front = _850;\n            float3 r = 0.0f.xxx;\n            float3 _859 = _350_fa_camera_pos.xyz - world_pos;\n            bool _863 = dot(n, n) > 0.5f;\n            bool _871;\n            if (_863)\n            {\n                _871 = dot(_859, _859) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _871 = _863;\n            }\n            if (_871)\n            {\n                r = reflect(-normalize(_859), normalize(n));\n            }\n            float3 param_13 = _794;\n            float3 param_14 = _840;\n            float3 param_15 = _822.xyz;\n            float3 param_16 = _827.xyz;\n            float param_17 = _822.w;\n            float param_18 = _827.w;\n            float param_19 = _833;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _907 = length(to_light);\n        dist = _907;\n        l = to_light / max(_907, 9.9999997473787516355514526367188e-05f).xxx;\n        float _921 = reach / max(_712.w, 0.001000000047497451305389404296875f);\n        float _927 = clamp(1.0f - (_921 * _921), 0.0f, 1.0f);\n        float _929;\n        if (front)\n        {\n            _929 = _927 * _927;\n        }\n        else\n        {\n            _929 = 0.0f;\n        }\n        atten = _929;\n        bool _940 = _720 < 2.5f;\n        if ((_720 > 1.5f) && _940)\n        {\n            int param_22 = _704 + 2;\n            float4 _948 = fa_light_texel(param_22);\n            float _958 = _948.w;\n            int param_23 = _704 + 3;\n            float4 _963 = fa_light_texel(param_23);\n            float _964 = _963.x;\n            float cos_inner = _964;\n            if (_964 > 1.5f)\n            {\n                cos_inner = lerp(_958, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_958, cos_inner, dot(-l, normalize(_948.xyz)));\n        }\n        if (_708 && (_720 < 1.5f))\n        {\n            int param_24 = _704 + 6;\n            float4 _988 = fa_light_texel(param_24);\n            if (_988.z > 0.5f)\n            {\n                float3 _996 = -to_light;\n                int param_25 = _704 + 4;\n                int param_26 = _704 + 5;\n                float3 _1010 = fa_light_texel(param_25).xyz;\n                float3 _1014 = fa_light_texel(param_26).xyz;\n                float3 _1023 = float3(dot(_996, _1010), dot(_996, _1014), dot(_996, cross(_1010, _1014)));\n                float3 param_27 = _1023;\n                int _1027 = fa_cube_face(param_27);\n                int param_28 = _1027;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1054 = float2(dot(_1023, cross(param_29, param_30)), dot(_1023, param_30)) / max(dot(_1023, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1058 = _1027 / 3;\n                float2 param_31 = _988.xy + (float2(float(_1027 - (_1058 * 3)), float(_1058)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1054.x), 0.5f - (0.5f * _1054.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _704 + 7;\n            float4 _1088 = fa_light_texel(param_33);\n            if (_1088.z > 0.5f)\n            {\n                int param_34 = _704 + 2;\n                int param_35 = _704 + 4;\n                int param_36 = _704 + 5;\n                float2 param_37 = _1088.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_708 && _940)\n            {\n                int param_42 = _704 + 6;\n                float4 _1135 = fa_light_texel(param_42);\n                int param_43 = _704 + 7;\n                float4 _1140 = fa_light_texel(param_43);\n                bool _1143 = _1135.z > 0.5f;\n                bool _1150;\n                if (!_1143)\n                {\n                    _1150 = _1140.z > 0.5f;\n                }\n                else\n                {\n                    _1150 = _1143;\n                }\n                if (_1150)\n                {\n                    int param_44 = _704 + 2;\n                    float4 _1157 = fa_light_texel(param_44);\n                    float3 _1161 = normalize(_1157.xyz);\n                    int param_45 = _704 + 4;\n                    float4 _1166 = fa_light_texel(param_45);\n                    int param_46 = _704 + 5;\n                    float4 _1171 = fa_light_texel(param_46);\n                    if (_1143)\n                    {\n                        float3 _1179 = -to_light;\n                        float _1186 = _1157.w;\n                        float _1202 = 0.5f / max(dot(_1179, _1161) * (sqrt(max(1.0f - (_1186 * _1186), 0.0f)) / max(_1186, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1135.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1179, _1166.xyz) * _1202), 0.5f - (dot(_1179, _1171.xyz) * _1202));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1140.z > 0.5f)\n                    {\n                        float2 param_49 = _1140.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1161;\n                        float3 param_52 = _1166.xyz;\n                        float3 param_53 = _1171.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _4020 = _717.xyz * atten;\n    if (_708)\n    {\n        _4020 *= fa_light_tint;\n    }\n    int _1271;\n    if (_734)\n    {\n        _1271 = 0;\n    }\n    else\n    {\n        _1271 = ((_720 > 1.5f) && (_720 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _4031 = { l, _4020, atten, 1.0f, dist, _1271 };\n    return _4031;\n}\n\nbool fa_light_reaches(int li)\n{\n    if (_350_fa_gi_px.y < 0.5f)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5f) & (int(_350_fa_gi_px.y + 0.5f) - 1)) != 0;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1337;\n    if (i == 0)\n    {\n        _1337 = _1349_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1355;\n        if (i == 1)\n        {\n            _1355 = _1349_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1363;\n            if (i == 2)\n            {\n                _1363 = _1349_fa_shadow_split.z;\n            }\n            else\n            {\n                _1363 = _1349_fa_shadow_split.w;\n            }\n            _1355 = _1363;\n        }\n        _1337 = _1355;\n    }\n    return _1337;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_1349_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _1810 = fa_vsm_texel(param);\n    int _1813 = entry & 3;\n    float _1816;\n    if (_1813 == 0)\n    {\n        _1816 = _1810.x;\n    }\n    else\n    {\n        float _1824;\n        if (_1813 == 1)\n        {\n            _1824 = _1810.y;\n        }\n        else\n        {\n            float _1832;\n            if (_1813 == 2)\n            {\n                _1832 = _1810.z;\n            }\n            else\n            {\n                _1832 = _1810.w;\n            }\n            _1824 = _1832;\n        }\n        _1816 = _1824;\n    }\n    return _1816;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _1859 = 0.125f * exp2(float(level));\n    float _1865 = exp2(float(got - level));\n    float _1888 = _1859 * _1865;\n    return float4(_1349_fa_vsm_win[got].xy + (floor((page + floor(((_1349_fa_vsm_win[level].xy - _1349_fa_vsm_win[got].xy) / _1859.xx) + 0.5f.xx)) / _1865.xx) * _1888), _1888, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _1907 = 0.125f * exp2(float(level));\n    float2 _1916 = floor((at - _1349_fa_vsm_win[level].xy) / _1907.xx);\n    float _1918 = _1916.x;\n    bool _1919 = _1918 < 0.0f;\n    bool _1926;\n    if (!_1919)\n    {\n        _1926 = _1916.y < 0.0f;\n    }\n    else\n    {\n        _1926 = _1919;\n    }\n    bool _1933;\n    if (!_1926)\n    {\n        _1933 = _1918 >= 64.0f;\n    }\n    else\n    {\n        _1933 = _1926;\n    }\n    bool _1940;\n    if (!_1933)\n    {\n        _1940 = _1916.y >= 64.0f;\n    }\n    else\n    {\n        _1940 = _1933;\n    }\n    if (_1940)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _1957 = (int2(_1349_fa_vsm_win[level].zw + 0.5f.xx) + int2(_1916)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_1957.y * 64) + _1957.x;\n    float _1969 = fa_vsm_entry(param, param_1);\n    if (_1969 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _1983 = (int(_1969 + 0.5f) >> 14) & 15;\n    if (_1983 != level)\n    {\n        int param_2 = level;\n        int param_3 = _1983;\n        float2 param_4 = _1916;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _1969);\n    }\n    return float4(_1349_fa_vsm_win[level].xy + (_1916 * _1907), _1907, _1969);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2020 = int(found.w + 0.5f);\n    int _2028 = (_2020 & 16383) - 1;\n    int _2034 = int(_1349_fa_vsm_az.w + 0.5f);\n    float _2038 = found.z * 0.0078125f;\n    float _2043;\n    if (_1349_fa_shadow_bias.y > 0.0f)\n    {\n        _2043 = _1349_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2043 = found.z * 0.01171875f;\n    }\n    float _2056 = _2043 * b.z;\n    int _2082 = _2028 / _2034;\n    float2 _2093 = float2(float(_2028 - (_2082 * _2034)), float(_2082)) * 136.0f;\n    uv = ((_2093 + 4.0f.xx) + clamp((((a.xy + (a.zw * _2056)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1349_fa_vsm_atlas.xy;\n    rect = float4((_2093 + 0.5f.xx) / _1349_fa_vsm_atlas.xy, (_2093 + 135.5f.xx) / _1349_fa_vsm_atlas.xy);\n    float _2127 = max(_1349_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _2132;\n    if (_1349_fa_shadow_bias.x > 0.0f)\n    {\n        _2132 = _1349_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2132 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _2056)) - _1349_fa_vsm_ax.w) * _1349_fa_vsm_ay.w, 0.0f, 1.0f) - ((_2132 * (1.0f + (0.5f * b.w))) / _2127), _2038, _2127, ((_2038 * min(b.w, 3.0f)) * 0.5f) / _2127);\n    fa_vsm_fresh = float(_2020 >> 18);\n    return (_2020 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _1656 = max(_1349_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _1661 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1667 = sqrt(1.0f - (_1661 * _1661));\n    float _1675 = min(_1667 / max(_1661, 0.20000000298023223876953125f), 4.0f);\n    float _1680;\n    if (_1349_fa_shadow_bias.y > 0.0f)\n    {\n        _1680 = _1349_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1680 = 1.5f * _1349_fa_shadow_info[ci].x;\n    }\n    float4 _1705 = mul(float4(world + (n * (_1680 * _1667)), 1.0f), _1349_fa_shadow_mat[ci]);\n    rect = _1349_fa_shadow_rect[ci];\n    uv = _1705.xy;\n    z = 0.0f.xxxx;\n    float _1714 = _1705.x;\n    bool _1717 = _1714 < rect.x;\n    bool _1726;\n    if (!_1717)\n    {\n        _1726 = _1714 > rect.z;\n    }\n    else\n    {\n        _1726 = _1717;\n    }\n    bool _1735;\n    if (!_1726)\n    {\n        _1735 = _1705.y < rect.y;\n    }\n    else\n    {\n        _1735 = _1726;\n    }\n    bool _1744;\n    if (!_1735)\n    {\n        _1744 = _1705.y > rect.w;\n    }\n    else\n    {\n        _1744 = _1735;\n    }\n    bool _1751;\n    if (!_1744)\n    {\n        _1751 = _1705.z > 1.0f;\n    }\n    else\n    {\n        _1751 = _1744;\n    }\n    if (_1751)\n    {\n        return false;\n    }\n    float _1760;\n    if (_1349_fa_shadow_bias.x > 0.0f)\n    {\n        _1760 = _1349_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1760 = 1.5f * _1349_fa_shadow_info[ci].x;\n    }\n    z = float4(_1705.z - ((_1760 * (1.0f + (0.5f * _1675))) / _1656), _1349_fa_shadow_info[ci].x, _1656, ((_1349_fa_shadow_info[ci].x * min(_1675, 3.0f)) * 0.5f) / _1656);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1396 = fa_shadow_depth(param, param_1);\n    float _1400;\n    if (conv.x < 0.5f)\n    {\n        _1400 = _1396;\n    }\n    else\n    {\n        _1400 = (conv.y * conv.z) / (conv.z - (_1396 * (conv.z - conv.y)));\n    }\n    return _1400;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1298;\n    if (gl_FragCoord.x >= _350_fa_stereo_px.x)\n    {\n        _1298 = _350_fa_stereo_px.x;\n    }\n    else\n    {\n        _1298 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1298, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1446 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1452 = float2(cos(_1446), sin(_1446));\n    float2 dir = _1452;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1461;\n        if (k < 0.0f)\n        {\n            _1461 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1461 = k;\n        }\n        float _1485 = clamp((_1461 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1504 = sqrt((float(i) + 0.5f) * 0.0625f) * _1485;\n            float2 param_3 = uv + (dir * (_1349_fa_shadow_bias.zw * _1504));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1518 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1518 < (zr - (_1504 * plane)))\n            {\n                sum += _1518;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1546 = sum / cnt;\n        float _1556;\n        if (k < 0.0f)\n        {\n            _1556 = (-k) / max(_1546, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1556 = k;\n        }\n        fa_shadow_want = ((max(zr - _1546, 0.0f) * unit) * _1556) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _1452;\n    }\n    float lit = 0.0f;\n    int _1591 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1591; i_1++)\n    {\n        float _1610 = sqrt((float(i_1) + 0.5f) / float(_1591)) * radius;\n        float2 param_7 = uv + (dir * (_1349_fa_shadow_bias.zw * _1610));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1610 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1591);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_350_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3118 = int(_1349_fa_shadow_cfg.x + 0.5f);\n    if (_3118 < 1)\n    {\n        return 1.0f;\n    }\n    bool _3127 = _1349_fa_shadow_lcfg.y > 0.5f;\n    float _3137 = dot(world - _1349_fa_shadow_eye.xyz, _1349_fa_shadow_fwd.xyz);\n    float _3140;\n    if (_3127)\n    {\n        _3140 = _1349_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3118 - 1;\n        _3140 = fa_shadow_split_at(param);\n    }\n    if (_3137 > _3140)\n    {\n        return 1.0f;\n    }\n    int _3162 = int(_1349_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3127)\n    {\n        int _3179 = int(_1349_fa_vsm_sel.w + 0.5f);\n        float _3194 = log2(max(((_1349_fa_vsm_sel.x * _3137) + _1349_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _1349_fa_vsm_sel.z;\n        int _3199 = clamp(int(floor(_3194)), 0, _3179);\n        own = _3199;\n        if (((_1349_fa_shadow_cfg.y > 0.0f) && (_3194 > 0.0f)) && (_3199 < _3179))\n        {\n            t = clamp((frac(_3194) - (1.0f - _1349_fa_shadow_cfg.y)) / _1349_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _3224 = (_3162 == 2) && (own < _3179);\n        wide = _3224;\n        int _3226;\n        if (_3224)\n        {\n            _3226 = min((own + 2), _3179);\n        }\n        else\n        {\n            _3226 = own;\n        }\n        m = _3226;\n        end = _3179 + 1;\n        tries = _3179 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _3242 = _3118 > 1;\n        bool _3249;\n        if (_3242)\n        {\n            _3249 = _3137 > _1349_fa_shadow_split.x;\n        }\n        else\n        {\n            _3249 = _3242;\n        }\n        if (_3249)\n        {\n            m = 1;\n        }\n        bool _3253 = _3118 > 2;\n        bool _3260;\n        if (_3253)\n        {\n            _3260 = _3137 > _1349_fa_shadow_split.y;\n        }\n        else\n        {\n            _3260 = _3253;\n        }\n        if (_3260)\n        {\n            m = 2;\n        }\n        bool _3264 = _3118 > 3;\n        bool _3271;\n        if (_3264)\n        {\n            _3271 = _3137 > _1349_fa_shadow_split.z;\n        }\n        else\n        {\n            _3271 = _3264;\n        }\n        if (_3271)\n        {\n            m = 3;\n        }\n        int _3275 = min(_3118, 4);\n        end = _3275;\n        tries = _3275;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_3127)\n    {\n        pa = float4(dot(world, _1349_fa_vsm_ax.xyz), dot(world, _1349_fa_vsm_ay.xyz), dot(n, _1349_fa_vsm_ax.xyz), dot(n, _1349_fa_vsm_ay.xyz));\n        float _3311 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _3317 = sqrt(1.0f - (_3311 * _3311));\n        pb = float4(dot(world, _1349_fa_vsm_az.xyz), dot(n, _1349_fa_vsm_az.xyz), _3317, min(_3317 / max(_3311, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _3410;\n    int _3481;\n    float _3509;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_3127)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3364 = fa_vsm_page_at(param_1, param_2);\n            float _3366 = _3364.w;\n            bool _3367 = _3366 >= 0.0f;\n            has = _3367;\n            none = (_3366 > (-1.5f)) && (!_3367);\n            if (_3367)\n            {\n                float4 param_3 = _3364;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3387 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3387;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3403 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3403;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _3410 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _3410 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _3162;\n            float param_25 = _1349_fa_shadow_cfg.w;\n            float param_26 = _3410;\n            float _3452 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _3452;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _3481 = end;\n            }\n            else\n            {\n                _3481 = m + 1;\n            }\n            m = _3481;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3127)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_1349_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _3509 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _3509 = _1349_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _3528 = _1349_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _3509, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_3137 - (fa_shadow_split_at(param_29) - _3528)) / _3528, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_3127)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_3127)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _3577 = max(_1349_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _1349_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_3137 - (_1349_fa_shadow_split.x - _3577)) / _3577, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _3598;\n        if ((found + 1) < _3118)\n        {\n            _3598 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3598 = 1.0f;\n        }\n        s = lerp(s, _3598, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _3626 = fa_shadow_sun(param, param_1, param_2);\n    return _3626;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _2192 = int(face.y + 0.5f);\n    int _2203 = 32 >> _2192;\n    int _2206 = 32 >> ((want < _2192) ? _2192 : want);\n    int n = _2206;\n    float2 _2218 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _2230 = int2(clamp(floor(_2218 * float(_2206)), 0.0f.xx, float(_2206 - 1).xx));\n    int2 page = _2230;\n    int _2248 = (((((_2203 * _2203) - (_2206 * _2206)) * 4) / 3) + (_2230.y * _2206)) + _2230.x;\n    int param = int(face.x + 0.5f) + (_2248 >> 2);\n    float4 _2258 = fa_light_texel(param);\n    int _2261 = _2248 & 3;\n    float _2265;\n    if (_2261 == 0)\n    {\n        _2265 = _2258.x;\n    }\n    else\n    {\n        float _2273;\n        if (_2261 == 1)\n        {\n            _2273 = _2258.y;\n        }\n        else\n        {\n            float _2281;\n            if (_2261 == 2)\n            {\n                _2281 = _2258.z;\n            }\n            else\n            {\n                _2281 = _2258.w;\n            }\n            _2273 = _2281;\n        }\n        _2265 = _2273;\n    }\n    if (_2265 < 0.5f)\n    {\n        return -1;\n    }\n    int _2300 = int(_2265 + 0.5f);\n    int _2304 = (_2300 >> 14) & 15;\n    int _2306 = 32 >> _2304;\n    n = _2306;\n    float _2309 = float(_2306);\n    page = int2(clamp(floor(_2218 * _2309), 0.0f.xx, float(_2306 - 1).xx));\n    int _2321 = (_2300 & 16383) - 1;\n    int _2326 = int(_1349_fa_vsm_az.w + 0.5f);\n    float _2337 = ((2.0f * face.z) * q.z) / (_2309 * 128.0f);\n    float _2342;\n    if (biases.y > 0.0f)\n    {\n        _2342 = biases.y;\n    }\n    else\n    {\n        _2342 = 1.5f * _2337;\n    }\n    float3 _2356 = q + (dq * _2342);\n    float _2364 = _2356.z;\n    int _2384 = _2321 / _2326;\n    float2 _2394 = float2(float(_2321 - (_2384 * _2326)), float(_2384)) * 136.0f;\n    uv = ((_2394 + 4.0f.xx) + clamp(((((_2356.xy / ((2.0f * face.z) * max(_2364, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1349_fa_vsm_atlas.xy;\n    rect = float4((_2394 + 0.5f.xx) / _1349_fa_vsm_atlas.xy, (_2394 + 135.5f.xx) / _1349_fa_vsm_atlas.xy);\n    float _2424;\n    if (biases.x > 0.0f)\n    {\n        _2424 = biases.x;\n    }\n    else\n    {\n        _2424 = 1.5f * _2337;\n    }\n    z = float4(_2364 - (_2424 * (1.0f + (0.5f * biases.z))), _2337, (_2337 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_2300 >> 18);\n    return _2304;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2458 = _350_fa_pbr.z < 0.5f;\n    bool _2465;\n    if (!_2458)\n    {\n        _2465 = _1349_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2465 = _2458;\n    }\n    if (_2465)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1349_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2478 = fa_light_texel(param);\n    float _2479 = _2478.x;\n    if (_2479 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2488 = int(_2479 + 0.5f);\n    int param_1 = _2488;\n    float4 _2492 = fa_light_texel(param_1);\n    int param_2 = _2488 + 1;\n    float4 _2497 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2500 = _2492.y;\n    if (_2500 > 0.0f)\n    {\n        float _2517 = 1.0f - smoothstep(0.75f * _2500, _2500, length(world - _1349_fa_shadow_eye.xyz));\n        fade = _2517;\n        if (_2517 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _2525 = _2492.x;\n    bool _2526 = _2525 > 2.5f;\n    int face = 0;\n    bool _2530 = _2525 > 3.5f;\n    bool _2542;\n    if (!_2530)\n    {\n        bool _2535 = !_2526;\n        bool _2541;\n        if (_2535)\n        {\n            _2541 = _2525 > 1.5f;\n        }\n        else\n        {\n            _2541 = _2535;\n        }\n        _2542 = _2541;\n    }\n    else\n    {\n        _2542 = _2530;\n    }\n    if (_2542)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2556 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2562 = sqrt(1.0f - (_2556 * _2556));\n    int _2567 = int(_2492.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2526)\n    {\n        int param_4 = _2488 + 2;\n        float4 _2586 = fa_light_texel(param_4);\n        int param_5 = (_2488 + 3) + face;\n        float4 _2593 = fa_light_texel(param_5);\n        if (_2593.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _2604 = world - lpos;\n        float3 axis;\n        if (_2530)\n        {\n            int param_6 = face;\n            float3 param_7 = _2604;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2562;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2488 + 4;\n            float3 _2634 = fa_light_texel(param_12).xyz;\n            int param_13 = _2488 + 5;\n            float3 _2640 = fa_light_texel(param_13).xyz;\n            int param_14 = _2488 + 6;\n            float3 _2646 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_2604, _2634), dot(_2604, _2640), dot(_2604, _2646));\n            float3 _2666 = float3(dot(n, _2634), dot(n, _2640), dot(n, _2646));\n            axis = _2666;\n            dq = _2666 * _2562;\n        }\n        planes = _2586.xy;\n        bool _2676 = q.z < _2586.x;\n        bool _2685;\n        if (!_2676)\n        {\n            _2685 = q.z > planes.y;\n        }\n        else\n        {\n            _2685 = _2676;\n        }\n        bool _2698;\n        if (!_2685)\n        {\n            _2698 = abs(q.x) > (_2586.w * q.z);\n        }\n        else\n        {\n            _2698 = _2685;\n        }\n        bool _2711;\n        if (!_2698)\n        {\n            _2711 = abs(q.y) > (_2586.w * q.z);\n        }\n        else\n        {\n            _2711 = _2698;\n        }\n        if (_2711)\n        {\n            return 1.0f;\n        }\n        float _2718 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_2497.xy, min(sqrt(1.0f - (_2718 * _2718)) / max(abs(dot(n, _2604)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_2593.xy, _2586.w, 0.0f);\n        int _2792 = clamp(int(floor(log2(max(max((_1349_fa_vsm_sel.x * dot(world - _1349_fa_shadow_eye.xyz, _1349_fa_shadow_fwd.xyz)) + _1349_fa_vsm_sel.y, 0.0f) / max(_2586.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _2497.z)), int(_2593.z + 0.5f), 5);\n        own = _2792;\n        bool _2797 = (_2567 == 2) && (_2792 < 5);\n        wide = _2797;\n        tries = _2797 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _2806 = (_2488 + 2) + (face * 6);\n        int param_15 = _2806;\n        int param_16 = _2806 + 1;\n        int param_17 = _2806 + 3;\n        float4 _2820 = fa_light_texel(param_17);\n        int param_18 = _2806 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _2806 + 5;\n        float4 _2829 = fa_light_texel(param_19);\n        float _2841 = _2829.x * max(dot(_2820, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _2858 = clamp(dot(n, _2820.xyz), -1.0f, 1.0f);\n        float _2877 = min(sqrt(1.0f - (_2858 * _2858)) / max(abs(dot(n, world - lpos)) / max(dot(_2820, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _2880 = _2497.y;\n        float _2882;\n        if (_2880 > 0.0f)\n        {\n            _2882 = _2880;\n        }\n        else\n        {\n            _2882 = 1.5f * _2841;\n        }\n        float4 _2902 = float4(world + (n * (_2882 * _2562)), 1.0f);\n        float _2906 = dot(_2820, _2902);\n        if (_2906 < _2829.y)\n        {\n            return 1.0f;\n        }\n        float2 _2923 = float2(dot(fa_light_texel(param_15), _2902), dot(fa_light_texel(param_16), _2902)) / _2906.xx;\n        uv = _2923;\n        bool _2928 = _2923.x < rect.x;\n        bool _2937;\n        if (!_2928)\n        {\n            _2937 = uv.x > rect.z;\n        }\n        else\n        {\n            _2937 = _2928;\n        }\n        bool _2946;\n        if (!_2937)\n        {\n            _2946 = uv.y < rect.y;\n        }\n        else\n        {\n            _2946 = _2937;\n        }\n        bool _2955;\n        if (!_2946)\n        {\n            _2955 = uv.y > rect.w;\n        }\n        else\n        {\n            _2955 = _2946;\n        }\n        if (_2955)\n        {\n            return 1.0f;\n        }\n        float _2961 = _2497.x;\n        float _2963;\n        if (_2961 > 0.0f)\n        {\n            _2963 = _2961;\n        }\n        else\n        {\n            _2963 = 1.5f * _2841;\n        }\n        z = float4(_2906 - (_2963 * (1.0f + (0.5f * _2877))), _2841, (_2841 * min(_2877, 3.0f)) * 0.5f, 0.0f);\n        planes = _2829.yz;\n    }\n    float s = -1.0f;\n    int _3003;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _3035;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2526)\n        {\n            if (wide)\n            {\n                _3003 = min((own + 2), 5);\n            }\n            else\n            {\n                _3003 = own;\n            }\n            int param_20 = _3003;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3024 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3024;\n            if (_3024 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3035 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _3035 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _2567;\n        float param_37 = _2492.w;\n        float param_38 = _3035;\n        float _3078 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_3078 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _3078;\n        if (_2526)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _3098;\n    if (s < 0.0f)\n    {\n        _3098 = 1.0f;\n    }\n    else\n    {\n        _3098 = lerp(1.0f, s, fade);\n    }\n    return _3098;\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _3642 = fa_light_sample_n(param, param_1, param_2);\n    float3 _4033 = _3642.color;\n    float _4034 = _3642.attenuation;\n    float _4035 = _3642.shadow;\n    int param_3 = li;\n    if (!fa_light_reaches(param_3))\n    {\n        _4033 = 0.0f.xxx;\n        _4034 = 0.0f;\n        LightSample _4050 = { _3642.direction, 0.0f.xxx, 0.0f, _4035, _3642._distance, _3642.type };\n        return _4050;\n    }\n    if ((_3642.type == 0) && (li == 0))\n    {\n        float4 param_4 = coord;\n        float3 param_5 = gn;\n        float3 param_6 = _3642.direction;\n        float _3668 = fa_shadow(param_4, param_5, param_6);\n        _4035 = _3668;\n        _4033 *= _3668;\n    }\n    else\n    {\n        bool _3679 = _3642.type != 0;\n        bool _3685;\n        if (_3679)\n        {\n            _3685 = _4034 > 0.0f;\n        }\n        else\n        {\n            _3685 = _3679;\n        }\n        if (_3685)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _3642.direction;\n            float _3704 = fa_shadow_local(param_9, param_10, param_11, param_12, param_13);\n            _4035 = _3704;\n            _4033 *= _3704;\n        }\n    }\n    LightSample _4057 = { _3642.direction, _4033, _4034, _4035, _3642._distance, _3642.type };\n    return _4057;\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _3717 = _350_fa_fog.w > 0.0f;\n    bool _3724;\n    if (!_3717)\n    {\n        _3724 = _350_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _3724 = _3717;\n    }\n    if (_3724)\n    {\n        float3 _3732 = world_pos - _350_fa_camera_pos.xyz;\n        float _3738 = dot(_3732, _350_fa_fog_c.xyz);\n        bool _3742 = _350_fa_fog_c.w > 0.5f;\n        float _3743;\n        if (_3742)\n        {\n            _3743 = _3738;\n        }\n        else\n        {\n            _3743 = length(_3732);\n        }\n        float _3755 = _3743 - _350_fa_fog_b.x;\n        if (_3755 > 0.0f)\n        {\n            float _3764 = _350_fa_fog.w * _3755;\n            float tau = _3764 * _3764;\n            if (_350_fa_fog_b.y > 0.0f)\n            {\n                float _3780;\n                if (_3742)\n                {\n                    _3780 = world_pos.y - (_350_fa_fog_c.y * _3738);\n                }\n                else\n                {\n                    _3780 = _350_fa_camera_pos.y;\n                }\n                float _3801 = lerp(_3780, world_pos.y, clamp(_350_fa_fog_b.x / _3743, 0.0f, 1.0f));\n                float _3805 = world_pos.y - _3801;\n                float _3810 = _3801 - _350_fa_fog_b.z;\n                float _3815 = world_pos.y - _350_fa_fog_b.z;\n                bool _3818 = _3810 <= 0.0f;\n                bool _3819 = !_3818;\n                bool _3825;\n                if (_3819)\n                {\n                    _3825 = _350_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3825 = _3818;\n                }\n                float _3826;\n                if (_3825)\n                {\n                    _3826 = _350_fa_fog_b.y;\n                }\n                else\n                {\n                    _3826 = _350_fa_fog_b.y * exp(-min(_350_fa_fog_b.w * _3810, 80.0f));\n                }\n                bool _3853;\n                if (_3819)\n                {\n                    _3853 = _350_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3853 = _3818;\n                }\n                float _3854;\n                if (_3853)\n                {\n                    _3854 = _350_fa_fog_b.y * _3810;\n                }\n                else\n                {\n                    _3854 = (_350_fa_fog_b.y * (1.0f - exp(-min(_350_fa_fog_b.w * _3810, 80.0f)))) / _350_fa_fog_b.w;\n                }\n                bool _3879 = _3815 <= 0.0f;\n                bool _3886;\n                if (!_3879)\n                {\n                    _3886 = _350_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3886 = _3879;\n                }\n                float _3887;\n                if (_3886)\n                {\n                    _3887 = _350_fa_fog_b.y * _3815;\n                }\n                else\n                {\n                    _3887 = (_350_fa_fog_b.y * (1.0f - exp(-min(_350_fa_fog_b.w * _3815, 80.0f)))) / _350_fa_fog_b.w;\n                }\n                float _3914;\n                if (abs(_3805) < 0.001000000047497451305389404296875f)\n                {\n                    _3914 = _3826;\n                }\n                else\n                {\n                    _3914 = (_3887 - _3854) / _3805;\n                }\n                tau += (_3755 * max(_3914, 0.0f));\n            }\n            result = lerp(result, _350_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _3952 = normalize(v_normal);\n    float3 lit = _350_fa_ambient.xyz * _3959_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3952;\n        float4 param_3 = v_shadow;\n        LightSample _3984 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_3959_base.xyz * _3984.color) * max(dot(_3952, _3984.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _4007 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_4007, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_350",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1349",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3959",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_350",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1349",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3959",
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
