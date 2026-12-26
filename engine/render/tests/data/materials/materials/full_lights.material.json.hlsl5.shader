{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ce227c59cecbcee0bdd843b990aaaf3a17d2df9d29da633736e1b2b48699910",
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
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _235_fa_camera_pos : packoffset(c0);\n    float4 _235_fa_ambient : packoffset(c1);\n    float4 _235_fa_base_color : packoffset(c2);\n    float4 _235_fa_emissive : packoffset(c3);\n    float4 _235_fa_model_emissive : packoffset(c4);\n    float4 _235_fa_pbr : packoffset(c5);\n    float4 _235_fa_maps : packoffset(c6);\n    float4 _235_fa_fog : packoffset(c7);\n    float4 _235_fa_fog_b : packoffset(c8);\n    float4 _235_fa_fog_c : packoffset(c9);\n    float4 _235_fa_counts : packoffset(c10);\n    float4 _235_fa_env_sky : packoffset(c11);\n    float4 _235_fa_env_horizon : packoffset(c12);\n    float4 _235_fa_time : packoffset(c13);\n    float4 _235_fa_cl_vpx : packoffset(c14);\n    float4 _235_fa_cl_vpy : packoffset(c15);\n    float4 _235_fa_cl_vpw : packoffset(c16);\n    float4 _235_fa_cl_fwd : packoffset(c17);\n    float4 _235_fa_cl_grid : packoffset(c18);\n    float4 _235_fa_cl_info : packoffset(c19);\n    float4 _235_fa_layers_a : packoffset(c20);\n    float4 _235_fa_layers_b : packoffset(c21);\n    float4 _235_fa_layers_c : packoffset(c22);\n    float4 _235_fa_layers_d : packoffset(c23);\n    float4 _235_fa_ct_a : packoffset(c24);\n    float4 _235_fa_ct_b : packoffset(c25);\n    float4 _235_fa_ct_vpx : packoffset(c26);\n    float4 _235_fa_ct_vpy : packoffset(c27);\n    float4 _235_fa_ct_vpw : packoffset(c28);\n    float4 _235_fa_ct_fwd : packoffset(c29);\n    float4 _235_fa_tr_a : packoffset(c30);\n    float4 _235_fa_tr_b : packoffset(c31);\n    float4 _235_fa_probe_sh[9] : packoffset(c32);\n    float4 _235_fa_atlas : packoffset(c41);\n    float4 _235_fa_rpa_tile : packoffset(c42);\n    float4 _235_fa_rpa_pos : packoffset(c43);\n    float4 _235_fa_rpa_bx : packoffset(c44);\n    float4 _235_fa_rpa_by : packoffset(c45);\n    float4 _235_fa_rpa_bz : packoffset(c46);\n    float4 _235_fa_rpb_tile : packoffset(c47);\n    float4 _235_fa_rpb_pos : packoffset(c48);\n    float4 _235_fa_rpb_bx : packoffset(c49);\n    float4 _235_fa_rpb_by : packoffset(c50);\n    float4 _235_fa_rpb_bz : packoffset(c51);\n    float4 _235_fa_gi : packoffset(c52);\n    float4 _235_fa_gi_px : packoffset(c53);\n    float4 _235_fa_retro : packoffset(c54);\n    float4 _235_fa_retro_b : packoffset(c55);\n    float4 _235_fa_layers_e : packoffset(c56);\n    float4 _235_fa_layers_f : packoffset(c57);\n    float4 _235_fa_leaf_a : packoffset(c58);\n    float4 _235_fa_leaf_b : packoffset(c59);\n    float4 _235_fa_weather : packoffset(c60);\n    float4 _235_fa_weather2 : packoffset(c61);\n    float4 _235_fa_weather3 : packoffset(c62);\n    float4 _235_fa_weather4 : packoffset(c63);\n    float4 _235_fa_camera_pos_r : packoffset(c64);\n    float4 _235_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1207_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1207_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1207_fa_shadow_info[4] : packoffset(c20);\n    float4 _1207_fa_shadow_split : packoffset(c24);\n    float4 _1207_fa_shadow_cfg : packoffset(c25);\n    float4 _1207_fa_shadow_bias : packoffset(c26);\n    float4 _1207_fa_shadow_eye : packoffset(c27);\n    float4 _1207_fa_shadow_fwd : packoffset(c28);\n    float4 _1207_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _3090_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_light_tex : register(t1);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_235_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_235_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _276_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _276_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _397 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _410 = (c - (ru * hx)) - p;\n        float3 _416 = ru * (2.0f * hx);\n        float _422 = max(dot(_416, _416), 9.9999999392252902907785028219223e-09f);\n        float _426 = dot(_410, _416);\n        float t = clamp((-_426) / _422, 0.0f, 1.0f);\n        if (_397)\n        {\n            float _441 = dot(r, _416);\n            float _447 = _422 - (_441 * _441);\n            if (abs(_447) > (9.9999997473787516355514526367188e-06f * _422))\n            {\n                t = clamp(((dot(r, _410) * _441) - _426) / _447, 0.0f, 1.0f);\n            }\n        }\n        return (p + _410) + (_416 * t);\n    }\n    float3 q = p;\n    float _479 = dot(r, axis);\n    bool _487;\n    if (_397)\n    {\n        _487 = abs(_479) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _487 = _397;\n    }\n    if (_487)\n    {\n        float _497 = dot(c - p, axis) / _479;\n        if (_497 > 0.0f)\n        {\n            q = p + (r * _497);\n        }\n    }\n    float3 _510 = q - c;\n    float2 xy = float2(dot(_510, ru), dot(_510, uu));\n    if (shape > 0.5f)\n    {\n        float _525 = length(xy);\n        if (_525 > hx)\n        {\n            xy *= (hx / _525);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _176 = abs(d);\n    float _181 = _176.x;\n    float _184 = _176.y;\n    bool _185 = _181 >= _184;\n    bool _194;\n    if (_185)\n    {\n        _194 = _181 >= _176.z;\n    }\n    else\n    {\n        _194 = _185;\n    }\n    int _195;\n    if (_194)\n    {\n        _195 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _210;\n        if (_184 >= _176.z)\n        {\n            _210 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _210 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _195 = _210;\n    }\n    return _195;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _315 = dot(d, right);\n    float _319 = dot(d, up);\n    float _330;\n    if (((_315 * _315) + (_319 * _319)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _330 = atan2(_319, _315) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _330 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_330 - floor(_330)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _563 = fa_light_base(param);\n    bool _567 = _235_fa_ambient.w > 4.5f;\n    int param_1 = _563;\n    float4 _571 = fa_light_texel(param_1);\n    int param_2 = _563 + 1;\n    float4 _576 = fa_light_texel(param_2);\n    float _579 = _576.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _591 = _567 && (_579 > 2.5f);\n    fa_light_is_area = _591;\n    bool _593 = _579 < 0.5f;\n    float3 l;\n    if (_593)\n    {\n        l = normalize(_571.xyz);\n        if (_567)\n        {\n            int param_3 = _563 + 6;\n            float4 _608 = fa_light_texel(param_3);\n            if (_608.z > 0.5f)\n            {\n                int param_4 = _563 + 4;\n                float4 _618 = fa_light_texel(param_4);\n                int param_5 = _563 + 5;\n                float4 _623 = fa_light_texel(param_5);\n                float2 param_6 = _608.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _618.xyz) * _618.w, (-dot(world_pos, _623.xyz)) * _623.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _653 = _571.xyz;\n        float3 _655 = _653 - world_pos;\n        float3 to_light = _655;\n        float _658 = length(_655);\n        float reach = _658;\n        bool front = true;\n        if (_591)\n        {\n            int param_8 = _563 + 7;\n            reach = max(_658 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _563 + 4;\n            float4 _682 = fa_light_texel(param_9);\n            int param_10 = _563 + 5;\n            float4 _687 = fa_light_texel(param_10);\n            int param_11 = _563 + 6;\n            float4 _692 = fa_light_texel(param_11);\n            float _693 = _692.w;\n            int param_12 = _563 + 2;\n            float3 _700 = normalize(fa_light_texel(param_12).xyz);\n            bool _702 = _693 > 1.5f;\n            bool _710;\n            if (!_702)\n            {\n                _710 = dot(_700, to_light) < 0.0f;\n            }\n            else\n            {\n                _710 = _702;\n            }\n            front = _710;\n            float3 r = 0.0f.xxx;\n            float3 _719 = _235_fa_camera_pos.xyz - world_pos;\n            bool _723 = dot(n, n) > 0.5f;\n            bool _731;\n            if (_723)\n            {\n                _731 = dot(_719, _719) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _731 = _723;\n            }\n            if (_731)\n            {\n                r = reflect(-normalize(_719), normalize(n));\n            }\n            float3 param_13 = _653;\n            float3 param_14 = _700;\n            float3 param_15 = _682.xyz;\n            float3 param_16 = _687.xyz;\n            float param_17 = _682.w;\n            float param_18 = _687.w;\n            float param_19 = _693;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _767 = length(to_light);\n        dist = _767;\n        l = to_light / max(_767, 9.9999997473787516355514526367188e-05f).xxx;\n        float _781 = reach / max(_571.w, 0.001000000047497451305389404296875f);\n        float _787 = clamp(1.0f - (_781 * _781), 0.0f, 1.0f);\n        float _789;\n        if (front)\n        {\n            _789 = _787 * _787;\n        }\n        else\n        {\n            _789 = 0.0f;\n        }\n        atten = _789;\n        bool _800 = _579 < 2.5f;\n        if ((_579 > 1.5f) && _800)\n        {\n            int param_22 = _563 + 2;\n            float4 _808 = fa_light_texel(param_22);\n            float _818 = _808.w;\n            int param_23 = _563 + 3;\n            float4 _823 = fa_light_texel(param_23);\n            float _824 = _823.x;\n            float cos_inner = _824;\n            if (_824 > 1.5f)\n            {\n                cos_inner = lerp(_818, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_818, cos_inner, dot(-l, normalize(_808.xyz)));\n        }\n        if (_567 && (_579 < 1.5f))\n        {\n            int param_24 = _563 + 6;\n            float4 _848 = fa_light_texel(param_24);\n            if (_848.z > 0.5f)\n            {\n                float3 _856 = -to_light;\n                int param_25 = _563 + 4;\n                int param_26 = _563 + 5;\n                float3 _870 = fa_light_texel(param_25).xyz;\n                float3 _874 = fa_light_texel(param_26).xyz;\n                float3 _883 = float3(dot(_856, _870), dot(_856, _874), dot(_856, cross(_870, _874)));\n                float3 param_27 = _883;\n                int _887 = fa_cube_face(param_27);\n                int param_28 = _887;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _914 = float2(dot(_883, cross(param_29, param_30)), dot(_883, param_30)) / max(dot(_883, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _918 = _887 / 3;\n                float2 param_31 = _848.xy + (float2(float(_887 - (_918 * 3)), float(_918)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _914.x), 0.5f - (0.5f * _914.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _563 + 7;\n            float4 _948 = fa_light_texel(param_33);\n            if (_948.z > 0.5f)\n            {\n                int param_34 = _563 + 2;\n                int param_35 = _563 + 4;\n                int param_36 = _563 + 5;\n                float2 param_37 = _948.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_567 && _800)\n            {\n                int param_42 = _563 + 6;\n                float4 _995 = fa_light_texel(param_42);\n                int param_43 = _563 + 7;\n                float4 _1000 = fa_light_texel(param_43);\n                bool _1003 = _995.z > 0.5f;\n                bool _1010;\n                if (!_1003)\n                {\n                    _1010 = _1000.z > 0.5f;\n                }\n                else\n                {\n                    _1010 = _1003;\n                }\n                if (_1010)\n                {\n                    int param_44 = _563 + 2;\n                    float4 _1017 = fa_light_texel(param_44);\n                    float3 _1021 = normalize(_1017.xyz);\n                    int param_45 = _563 + 4;\n                    float4 _1026 = fa_light_texel(param_45);\n                    int param_46 = _563 + 5;\n                    float4 _1031 = fa_light_texel(param_46);\n                    if (_1003)\n                    {\n                        float3 _1039 = -to_light;\n                        float _1046 = _1017.w;\n                        float _1062 = 0.5f / max(dot(_1039, _1021) * (sqrt(max(1.0f - (_1046 * _1046), 0.0f)) / max(_1046, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _995.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1039, _1026.xyz) * _1062), 0.5f - (dot(_1039, _1031.xyz) * _1062));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1000.z > 0.5f)\n                    {\n                        float2 param_49 = _1000.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1021;\n                        float3 param_52 = _1026.xyz;\n                        float3 param_53 = _1031.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _3151 = _576.xyz * atten;\n    if (_567)\n    {\n        _3151 *= fa_light_tint;\n    }\n    int _1131;\n    if (_593)\n    {\n        _1131 = 0;\n    }\n    else\n    {\n        _1131 = ((_579 > 1.5f) && (_579 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _3162 = { l, _3151, atten, 1.0f, dist, _1131 };\n    return _3162;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_1207_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1254 = fa_shadow_depth(param, param_1);\n    float _1258;\n    if (conv.x < 0.5f)\n    {\n        _1258 = _1254;\n    }\n    else\n    {\n        _1258 = (conv.y * conv.z) / (conv.z - (_1254 * (conv.z - conv.y)));\n    }\n    return _1258;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1158;\n    if (gl_FragCoord.x >= _235_fa_stereo_px.x)\n    {\n        _1158 = _235_fa_stereo_px.x;\n    }\n    else\n    {\n        _1158 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1158, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1304 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1310 = float2(cos(_1304), sin(_1304));\n    float2 dir = _1310;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1319;\n        if (k < 0.0f)\n        {\n            _1319 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1319 = k;\n        }\n        float _1343 = clamp((_1319 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1362 = sqrt((float(i) + 0.5f) * 0.0625f) * _1343;\n            float2 param_3 = uv + (dir * (_1207_fa_shadow_bias.zw * _1362));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1376 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1376 < (zr - (_1362 * plane)))\n            {\n                sum += _1376;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1404 = sum / cnt;\n        float _1414;\n        if (k < 0.0f)\n        {\n            _1414 = (-k) / max(_1404, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1414 = k;\n        }\n        fa_shadow_want = ((max(zr - _1404, 0.0f) * unit) * _1414) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _1310;\n    }\n    float lit = 0.0f;\n    int _1443 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1443; i_1++)\n    {\n        float _1462 = sqrt((float(i_1) + 0.5f) / float(_1443)) * radius;\n        float2 param_7 = uv + (dir * (_1207_fa_shadow_bias.zw * _1462));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1462 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1443);\n}\n\nfloat fa_vsm_sample(int level, float3 world, float3 n, float3 l)\n{\n    int param = level;\n    float4 _1679 = fa_vsm_texel(param);\n    int param_1 = 12;\n    float4 _1683 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    float4 _1687 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    float4 _1691 = fa_vsm_texel(param_3);\n    float _1696 = exp2(float(level));\n    float3 _1701 = _1683.xyz;\n    float3 _1705 = _1687.xyz;\n    float2 _1709 = _1679.xy;\n    float2 _1712 = (0.125f * _1696).xx;\n    float2 _1714 = floor((float2(dot(world, _1701), dot(world, _1705)) - _1709) / _1712);\n    float _1716 = _1714.x;\n    bool _1717 = _1716 < 0.0f;\n    bool _1724;\n    if (!_1717)\n    {\n        _1724 = _1714.y < 0.0f;\n    }\n    else\n    {\n        _1724 = _1717;\n    }\n    bool _1731;\n    if (!_1724)\n    {\n        _1731 = _1716 >= 64.0f;\n    }\n    else\n    {\n        _1731 = _1724;\n    }\n    bool _1738;\n    if (!_1731)\n    {\n        _1738 = _1714.y >= 64.0f;\n    }\n    else\n    {\n        _1738 = _1731;\n    }\n    if (_1738)\n    {\n        return -1.0f;\n    }\n    int2 _1753 = (int2(_1679.zw + 0.5f.xx) + int2(_1714)) & int2(63, 63);\n    int _1761 = (_1753.y * 64) + _1753.x;\n    int param_4 = (1024 * (1 + level)) + (_1761 >> 2);\n    float4 _1771 = fa_vsm_texel(param_4);\n    int _1774 = _1761 & 3;\n    float _1778;\n    if (_1774 == 0)\n    {\n        _1778 = _1771.x;\n    }\n    else\n    {\n        float _1786;\n        if (_1774 == 1)\n        {\n            _1786 = _1771.y;\n        }\n        else\n        {\n            float _1794;\n            if (_1774 == 2)\n            {\n                _1794 = _1771.z;\n            }\n            else\n            {\n                _1794 = _1771.w;\n            }\n            _1786 = _1794;\n        }\n        _1778 = _1786;\n    }\n    if (_1778 < 0.5f)\n    {\n        return -1.0f;\n    }\n    float _1814 = float(_1778 > 8191.5f);\n    int _1823 = int((_1778 - (_1814 * 8192.0f)) + 0.5f) - 1;\n    int _1828 = int(_1691.w + 0.5f);\n    int param_5 = 16;\n    float4 _1831 = fa_vsm_texel(param_5);\n    float _1835 = _1696 * 0.0009765625f;\n    float _1840 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1846 = sqrt(1.0f - (_1840 * _1840));\n    float _1852 = min(_1846 / max(_1840, 0.20000000298023223876953125f), 4.0f);\n    float _1857;\n    if (_1207_fa_shadow_bias.y > 0.0f)\n    {\n        _1857 = _1207_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1857 = _1696 * 0.00146484375f;\n    }\n    float3 _1873 = world + (n * (_1857 * _1846));\n    int _1903 = _1823 / _1828;\n    float2 _1919 = (float2(float(_1823 - (_1903 * _1828)), float(_1903)) * 136.0f) + float2(4.0f, 4.0f + _1831.w);\n    float2 _1925 = _1831.xy;\n    float _1950 = max(_1831.z, 0.001000000047497451305389404296875f);\n    float _1955;\n    if (_1207_fa_shadow_bias.x > 0.0f)\n    {\n        _1955 = _1207_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1955 = _1696 * 0.00146484375f;\n    }\n    fa_vsm_fresh = _1814;\n    float2 param_6 = (_1919 + clamp((((float2(dot(_1873, _1701), dot(_1873, _1705)) - _1709) / _1712) - _1714) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1925;\n    float4 param_7 = float4((_1919 - 3.5f.xx) / _1925, (_1919 + 131.5f.xx) / _1925);\n    float param_8 = clamp((dot(_1873, _1691.xyz) - _1683.w) * _1687.w, 0.0f, 1.0f) - ((_1955 * (1.0f + (0.5f * _1852))) / _1950);\n    float param_9 = _1835;\n    float param_10 = _1950;\n    float param_11 = _1950 * 0.25f;\n    float param_12 = ((_1835 * min(_1852, 3.0f)) * 0.5f) / _1950;\n    float3 param_13 = 0.0f.xxx;\n    int param_14 = int(_1207_fa_shadow_cfg.z + 0.5f);\n    float param_15 = _1207_fa_shadow_cfg.w;\n    float _2017 = fa_shadow_filter(param_6, param_7, param_8, param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n    return _2017;\n}\n\nfloat fa_vsm_sun(float3 world, float3 n, float3 l)\n{\n    float _2029 = dot(world - _1207_fa_shadow_eye.xyz, _1207_fa_shadow_fwd.xyz);\n    if (_2029 > _1207_fa_shadow_split.x)\n    {\n        return 1.0f;\n    }\n    int param = 15;\n    float4 _2042 = fa_vsm_texel(param);\n    int _2047 = int(_2042.w + 0.5f);\n    float _2063 = log2(max(((_2042.x * _2029) + _2042.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2042.z;\n    int _2069 = clamp(int(floor(_2063)), 0, _2047);\n    bool _2081 = _2069 < _2047;\n    float _2083;\n    if (((_1207_fa_shadow_cfg.y > 0.0f) && (_2063 > 0.0f)) && _2081)\n    {\n        _2083 = clamp((frac(_2063) - (1.0f - _1207_fa_shadow_cfg.y)) / _1207_fa_shadow_cfg.y, 0.0f, 1.0f);\n    }\n    else\n    {\n        _2083 = 0.0f;\n    }\n    bool _2105 = (int(_1207_fa_shadow_cfg.z + 0.5f) == 2) && _2081;\n    bool wide = _2105;\n    int _2108;\n    if (_2105)\n    {\n        _2108 = min((_2069 + 2), _2047);\n    }\n    else\n    {\n        _2108 = _2069;\n    }\n    int level = _2108;\n    fa_shadow_rmax = 3.5f;\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int shown = -1;\n    float shown_fresh = 0.0f;\n    int _2124 = _2047 + 3;\n    for (int i = 0; i < _2124; i++)\n    {\n        if (level > _2047)\n        {\n            break;\n        }\n        int param_1 = level;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2149 = fa_vsm_sample(param_1, param_2, param_3, param_4);\n        if (wide)\n        {\n            wide = false;\n            bool _2159 = (_2149 >= 0.0f) && (_2149 < 1.0f);\n            bool _2170;\n            if (_2159)\n            {\n                _2170 = (fa_shadow_want * exp2(float(level - _2069))) > 3.5f;\n            }\n            else\n            {\n                _2170 = _2159;\n            }\n            if (!_2170)\n            {\n                level = _2069;\n                continue;\n            }\n            s = _2149;\n            shown = level;\n            shown_fresh = fa_vsm_fresh;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = _2149;\n            break;\n        }\n        if (_2149 < 0.0f)\n        {\n            level++;\n            continue;\n        }\n        s = _2149;\n        shown = level;\n        shown_fresh = fa_vsm_fresh;\n        if ((_2083 <= 0.0f) || (level != _2069))\n        {\n            break;\n        }\n        level++;\n    }\n    fa_shadow_rmax = 16.0f;\n    fa_vsm_level = shown;\n    fa_vsm_fresh = shown_fresh;\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (s2 >= 0.0f)\n    {\n        s = lerp(s, s2, _2083);\n    }\n    float _2230 = max(_1207_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _1207_fa_shadow_split.x;\n    return lerp(s, 1.0f, clamp((_2029 - (_1207_fa_shadow_split.x - _2230)) / _2230, 0.0f, 1.0f));\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1197;\n    if (i == 0)\n    {\n        _1197 = _1207_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1213;\n        if (i == 1)\n        {\n            _1213 = _1207_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1221;\n            if (i == 2)\n            {\n                _1221 = _1207_fa_shadow_split.z;\n            }\n            else\n            {\n                _1221 = _1207_fa_shadow_split.w;\n            }\n            _1213 = _1221;\n        }\n        _1197 = _1213;\n    }\n    return _1197;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _1508 = max(_1207_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _1513 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1519 = sqrt(1.0f - (_1513 * _1513));\n    float _1527 = min(_1519 / max(_1513, 0.20000000298023223876953125f), 4.0f);\n    float _1532;\n    if (_1207_fa_shadow_bias.y > 0.0f)\n    {\n        _1532 = _1207_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1532 = 1.5f * _1207_fa_shadow_info[ci].x;\n    }\n    float4 _1557 = mul(float4(world + (n * (_1532 * _1519)), 1.0f), _1207_fa_shadow_mat[ci]);\n    float _1564 = _1557.x;\n    bool _1567 = _1564 < _1207_fa_shadow_rect[ci].x;\n    bool _1576;\n    if (!_1567)\n    {\n        _1576 = _1564 > _1207_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _1576 = _1567;\n    }\n    bool _1585;\n    if (!_1576)\n    {\n        _1585 = _1557.y < _1207_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _1585 = _1576;\n    }\n    bool _1594;\n    if (!_1585)\n    {\n        _1594 = _1557.y > _1207_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _1594 = _1585;\n    }\n    bool _1601;\n    if (!_1594)\n    {\n        _1601 = _1557.z > 1.0f;\n    }\n    else\n    {\n        _1601 = _1594;\n    }\n    if (_1601)\n    {\n        return -1.0f;\n    }\n    float _1609;\n    if (_1207_fa_shadow_bias.x > 0.0f)\n    {\n        _1609 = _1207_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1609 = 1.5f * _1207_fa_shadow_info[ci].x;\n    }\n    float2 param = _1557.xy;\n    float4 param_1 = _1207_fa_shadow_rect[ci];\n    float param_2 = _1557.z - ((_1609 * (1.0f + (0.5f * _1527))) / _1508);\n    float param_3 = _1207_fa_shadow_info[ci].x;\n    float param_4 = _1508;\n    float param_5 = _1508 * 0.25f;\n    float param_6 = ((_1207_fa_shadow_info[ci].x * min(_1527, 3.0f)) * 0.5f) / _1508;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_1207_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _1207_fa_shadow_cfg.w;\n    float _1662 = fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n    return _1662;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_235_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2565 = int(_1207_fa_shadow_cfg.x + 0.5f);\n    if (_2565 < 1)\n    {\n        return 1.0f;\n    }\n    if (_1207_fa_shadow_lcfg.y > 0.5f)\n    {\n        float3 param = world;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _2582 = fa_vsm_sun(param, param_1, param_2);\n        return _2582;\n    }\n    float _2593 = dot(world - _1207_fa_shadow_eye.xyz, _1207_fa_shadow_fwd.xyz);\n    int param_3 = _2565 - 1;\n    if (_2593 > fa_shadow_split_at(param_3))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2605 = _2565 > 1;\n    bool _2612;\n    if (_2605)\n    {\n        _2612 = _2593 > _1207_fa_shadow_split.x;\n    }\n    else\n    {\n        _2612 = _2605;\n    }\n    if (_2612)\n    {\n        ci = 1;\n    }\n    bool _2616 = _2565 > 2;\n    bool _2623;\n    if (_2616)\n    {\n        _2623 = _2593 > _1207_fa_shadow_split.y;\n    }\n    else\n    {\n        _2623 = _2616;\n    }\n    if (_2623)\n    {\n        ci = 2;\n    }\n    bool _2627 = _2565 > 3;\n    bool _2634;\n    if (_2627)\n    {\n        _2634 = _2593 > _1207_fa_shadow_split.z;\n    }\n    else\n    {\n        _2634 = _2627;\n    }\n    if (_2634)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2645 = min(_2565, 4);\n    float _2686;\n    for (int c = ci; c < _2645; c++)\n    {\n        int param_4 = c;\n        float3 param_5 = world;\n        float3 param_6 = n;\n        float3 param_7 = l;\n        float _2665 = fa_shadow_cascade(param_4, param_5, param_6, param_7);\n        if (s >= 0.0f)\n        {\n            s2 = _2665;\n            break;\n        }\n        if (_2665 < 0.0f)\n        {\n            continue;\n        }\n        s = _2665;\n        ci = c;\n        if (_1207_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_8 = ci - 1;\n                _2686 = fa_shadow_split_at(param_8);\n            }\n            else\n            {\n                _2686 = _1207_fa_shadow_fwd.w;\n            }\n            int param_9 = ci;\n            float _2705 = _1207_fa_shadow_cfg.y * max(fa_shadow_split_at(param_9) - _2686, 9.9999997473787516355514526367188e-05f);\n            int param_10 = ci;\n            t = clamp((_2593 - (fa_shadow_split_at(param_10) - _2705)) / _2705, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _2737;\n        if ((ci + 1) < _2565)\n        {\n            _2737 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _2737 = 1.0f;\n        }\n        s = lerp(s, _2737, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _2765 = fa_shadow_sun(param, param_1, param_2);\n    return _2765;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2245 = _235_fa_pbr.z < 0.5f;\n    bool _2252;\n    if (!_2245)\n    {\n        _2252 = _1207_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2252 = _2245;\n    }\n    if (_2252)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1207_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2265 = fa_light_texel(param);\n    float _2266 = _2265.x;\n    if (_2266 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2275 = int(_2266 + 0.5f);\n    int param_1 = _2275;\n    float4 _2279 = fa_light_texel(param_1);\n    int param_2 = _2275 + 1;\n    float4 _2284 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2287 = _2279.y;\n    if (_2287 > 0.0f)\n    {\n        float _2304 = 1.0f - smoothstep(0.75f * _2287, _2287, length(world - _1207_fa_shadow_eye.xyz));\n        fade = _2304;\n        if (_2304 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2279.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2328 = (_2275 + 2) + (face * 6);\n    int param_4 = _2328;\n    int param_5 = _2328 + 1;\n    int param_6 = _2328 + 3;\n    float4 _2342 = fa_light_texel(param_6);\n    int param_7 = _2328 + 4;\n    float4 _2347 = fa_light_texel(param_7);\n    int param_8 = _2328 + 5;\n    float4 _2352 = fa_light_texel(param_8);\n    float _2364 = _2352.x * max(dot(_2342, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2369 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2392 = clamp(dot(n, _2342.xyz), -1.0f, 1.0f);\n    float _2411 = min(sqrt(1.0f - (_2392 * _2392)) / max(abs(dot(n, world - lpos)) / max(dot(_2342, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2414 = _2284.y;\n    float _2416;\n    if (_2414 > 0.0f)\n    {\n        _2416 = _2414;\n    }\n    else\n    {\n        _2416 = 1.5f * _2364;\n    }\n    float4 _2436 = float4(world + (n * (_2416 * sqrt(1.0f - (_2369 * _2369)))), 1.0f);\n    float _2440 = dot(_2342, _2436);\n    float _2443 = _2352.y;\n    if (_2440 < _2443)\n    {\n        return 1.0f;\n    }\n    float2 _2458 = float2(dot(fa_light_texel(param_4), _2436), dot(fa_light_texel(param_5), _2436)) / _2440.xx;\n    float _2460 = _2458.x;\n    bool _2463 = _2460 < _2347.x;\n    bool _2472;\n    if (!_2463)\n    {\n        _2472 = _2460 > _2347.z;\n    }\n    else\n    {\n        _2472 = _2463;\n    }\n    bool _2481;\n    if (!_2472)\n    {\n        _2481 = _2458.y < _2347.y;\n    }\n    else\n    {\n        _2481 = _2472;\n    }\n    bool _2490;\n    if (!_2481)\n    {\n        _2490 = _2458.y > _2347.w;\n    }\n    else\n    {\n        _2490 = _2481;\n    }\n    if (_2490)\n    {\n        return 1.0f;\n    }\n    float _2496 = _2284.x;\n    float _2498;\n    if (_2496 > 0.0f)\n    {\n        _2498 = _2496;\n    }\n    else\n    {\n        _2498 = 1.5f * _2364;\n    }\n    float2 param_9 = _2458;\n    float4 param_10 = _2347;\n    float param_11 = _2440 - (_2498 * (1.0f + (0.5f * _2411)));\n    float param_12 = _2364;\n    float param_13 = 1.0f;\n    float param_14 = _2352.z * 0.25f;\n    float param_15 = (_2364 * min(_2411, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2443, _2352.z);\n    int param_17 = int(_2279.z + 0.5f);\n    float param_18 = _2279.w;\n    float _2549 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return lerp(1.0f, _2549, fade);\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _2782 = fa_light_sample_n(param, param_1, param_2);\n    float3 _3164 = _2782.color;\n    float _3166 = _2782.shadow;\n    if ((_2782.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _2782.direction;\n        float _2798 = fa_shadow(param_3, param_4, param_5);\n        _3166 = _2798;\n        _3164 *= _2798;\n    }\n    else\n    {\n        bool _2809 = _2782.type != 0;\n        bool _2815;\n        if (_2809)\n        {\n            _2815 = _2782.attenuation > 0.0f;\n        }\n        else\n        {\n            _2815 = _2809;\n        }\n        if (_2815)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _2782.direction;\n            float _2834 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _3166 = _2834;\n            _3164 *= _2834;\n        }\n    }\n    LightSample _3181 = { _2782.direction, _3164, _2782.attenuation, _3166, _2782._distance, _2782.type };\n    return _3181;\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _2847 = _235_fa_fog.w > 0.0f;\n    bool _2854;\n    if (!_2847)\n    {\n        _2854 = _235_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _2854 = _2847;\n    }\n    if (_2854)\n    {\n        float3 _2862 = world_pos - _235_fa_camera_pos.xyz;\n        float _2869 = dot(_2862, _235_fa_fog_c.xyz);\n        bool _2873 = _235_fa_fog_c.w > 0.5f;\n        float _2874;\n        if (_2873)\n        {\n            _2874 = _2869;\n        }\n        else\n        {\n            _2874 = length(_2862);\n        }\n        float _2886 = _2874 - _235_fa_fog_b.x;\n        if (_2886 > 0.0f)\n        {\n            float _2895 = _235_fa_fog.w * _2886;\n            float tau = _2895 * _2895;\n            if (_235_fa_fog_b.y > 0.0f)\n            {\n                float _2911;\n                if (_2873)\n                {\n                    _2911 = world_pos.y - (_235_fa_fog_c.y * _2869);\n                }\n                else\n                {\n                    _2911 = _235_fa_camera_pos.y;\n                }\n                float _2932 = lerp(_2911, world_pos.y, clamp(_235_fa_fog_b.x / _2874, 0.0f, 1.0f));\n                float _2936 = world_pos.y - _2932;\n                float _2941 = _2932 - _235_fa_fog_b.z;\n                float _2946 = world_pos.y - _235_fa_fog_b.z;\n                bool _2949 = _2941 <= 0.0f;\n                bool _2950 = !_2949;\n                bool _2956;\n                if (_2950)\n                {\n                    _2956 = _235_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2956 = _2949;\n                }\n                float _2957;\n                if (_2956)\n                {\n                    _2957 = _235_fa_fog_b.y;\n                }\n                else\n                {\n                    _2957 = _235_fa_fog_b.y * exp(-min(_235_fa_fog_b.w * _2941, 80.0f));\n                }\n                bool _2984;\n                if (_2950)\n                {\n                    _2984 = _235_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2984 = _2949;\n                }\n                float _2985;\n                if (_2984)\n                {\n                    _2985 = _235_fa_fog_b.y * _2941;\n                }\n                else\n                {\n                    _2985 = (_235_fa_fog_b.y * (1.0f - exp(-min(_235_fa_fog_b.w * _2941, 80.0f)))) / _235_fa_fog_b.w;\n                }\n                bool _3010 = _2946 <= 0.0f;\n                bool _3017;\n                if (!_3010)\n                {\n                    _3017 = _235_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3017 = _3010;\n                }\n                float _3018;\n                if (_3017)\n                {\n                    _3018 = _235_fa_fog_b.y * _2946;\n                }\n                else\n                {\n                    _3018 = (_235_fa_fog_b.y * (1.0f - exp(-min(_235_fa_fog_b.w * _2946, 80.0f)))) / _235_fa_fog_b.w;\n                }\n                float _3045;\n                if (abs(_2936) < 0.001000000047497451305389404296875f)\n                {\n                    _3045 = _2957;\n                }\n                else\n                {\n                    _3045 = (_3018 - _2985) / _2936;\n                }\n                tau += (_2886 * max(_3045, 0.0f));\n            }\n            result = lerp(result, _235_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _3083 = normalize(v_normal);\n    float3 lit = _235_fa_ambient.xyz * _3090_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3083;\n        float4 param_3 = v_shadow;\n        LightSample _3115 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_3090_base.xyz * _3115.color) * max(dot(_3083, _3115.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _3138 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_3138, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_235",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1207",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3090",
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
            "inst_name": "_235",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1207",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3090",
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
