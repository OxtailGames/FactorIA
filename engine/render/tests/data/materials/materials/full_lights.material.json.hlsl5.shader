{
  "format": "factoria.shader/1",
  "engine": "0.47.0",
  "template": "2b4854b563dc4df239beb025aa63b84a03affe596d7d4a2074b3a6a04cd1271e",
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
      "vs": "cbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _129_fa_view_proj : packoffset(c0);\n    row_major float4x4 _129_fa_light_vp : packoffset(c4);\n    float4 _129_fa_uv_scale : packoffset(c8);\n    float4 _129_fa_time : packoffset(c9);\n    float4 _129_fa_lm_so : packoffset(c10);\n    float4 _129_fa_retro : packoffset(c11);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_position;\nstatic float3 v_pos;\nstatic float3 v_normal;\nstatic float3 fa_normal;\nstatic float4 v_shadow;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_tangent;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4x4 fa_model;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat3 fa_world_position(float3 p)\n{\n    return mul(float4(p, 1.0f), fa_model).xyz;\n}\n\nfloat3 fa_world_direction(float3 n)\n{\n    float3 _61 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_61 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _61) < 0.0f) ? (-1.0f) : 1.0f));\n}\n\nfloat4 fa_shadow_coord(float3 world)\n{\n    return float4(world, 1.0f);\n}\n\nvoid fa_user_main()\n{\n    float3 param = fa_position;\n    float3 _109 = fa_world_position(param);\n    v_pos = _109;\n    float3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    float3 param_2 = _109;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = mul(float4(_109, 1.0f), _129_fa_view_proj);\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    fa_model = float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_tangent = stage_input.fa_tangent;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.v_pos = v_pos;\n    stage_output.v_normal = v_normal;\n    stage_output.v_shadow = v_shadow;\n    return stage_output;\n}\n",
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _213_fa_camera_pos : packoffset(c0);\n    float4 _213_fa_ambient : packoffset(c1);\n    float4 _213_fa_base_color : packoffset(c2);\n    float4 _213_fa_emissive : packoffset(c3);\n    float4 _213_fa_model_emissive : packoffset(c4);\n    float4 _213_fa_pbr : packoffset(c5);\n    float4 _213_fa_maps : packoffset(c6);\n    float4 _213_fa_fog : packoffset(c7);\n    float4 _213_fa_fog_b : packoffset(c8);\n    float4 _213_fa_fog_c : packoffset(c9);\n    float4 _213_fa_counts : packoffset(c10);\n    float4 _213_fa_env_sky : packoffset(c11);\n    float4 _213_fa_env_horizon : packoffset(c12);\n    float4 _213_fa_time : packoffset(c13);\n    float4 _213_fa_cl_vpx : packoffset(c14);\n    float4 _213_fa_cl_vpy : packoffset(c15);\n    float4 _213_fa_cl_vpw : packoffset(c16);\n    float4 _213_fa_cl_fwd : packoffset(c17);\n    float4 _213_fa_cl_grid : packoffset(c18);\n    float4 _213_fa_cl_info : packoffset(c19);\n    float4 _213_fa_layers_a : packoffset(c20);\n    float4 _213_fa_layers_b : packoffset(c21);\n    float4 _213_fa_layers_c : packoffset(c22);\n    float4 _213_fa_layers_d : packoffset(c23);\n    float4 _213_fa_ct_a : packoffset(c24);\n    float4 _213_fa_ct_b : packoffset(c25);\n    float4 _213_fa_ct_vpx : packoffset(c26);\n    float4 _213_fa_ct_vpy : packoffset(c27);\n    float4 _213_fa_ct_vpw : packoffset(c28);\n    float4 _213_fa_ct_fwd : packoffset(c29);\n    float4 _213_fa_tr_a : packoffset(c30);\n    float4 _213_fa_tr_b : packoffset(c31);\n    float4 _213_fa_probe_sh[9] : packoffset(c32);\n    float4 _213_fa_atlas : packoffset(c41);\n    float4 _213_fa_rpa_tile : packoffset(c42);\n    float4 _213_fa_rpa_pos : packoffset(c43);\n    float4 _213_fa_rpa_bx : packoffset(c44);\n    float4 _213_fa_rpa_by : packoffset(c45);\n    float4 _213_fa_rpa_bz : packoffset(c46);\n    float4 _213_fa_rpb_tile : packoffset(c47);\n    float4 _213_fa_rpb_pos : packoffset(c48);\n    float4 _213_fa_rpb_bx : packoffset(c49);\n    float4 _213_fa_rpb_by : packoffset(c50);\n    float4 _213_fa_rpb_bz : packoffset(c51);\n    float4 _213_fa_gi : packoffset(c52);\n    float4 _213_fa_gi_px : packoffset(c53);\n    float4 _213_fa_retro : packoffset(c54);\n    float4 _213_fa_retro_b : packoffset(c55);\n    float4 _213_fa_layers_e : packoffset(c56);\n    float4 _213_fa_layers_f : packoffset(c57);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1169_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1169_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1169_fa_shadow_info[4] : packoffset(c20);\n    float4 _1169_fa_shadow_split : packoffset(c24);\n    float4 _1169_fa_shadow_cfg : packoffset(c25);\n    float4 _1169_fa_shadow_bias : packoffset(c26);\n    float4 _1169_fa_shadow_eye : packoffset(c27);\n    float4 _1169_fa_shadow_fwd : packoffset(c28);\n    float4 _1169_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _2456_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_light_tex : register(t1);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_213_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_213_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _254_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _254_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _375 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _388 = (c - (ru * hx)) - p;\n        float3 _394 = ru * (2.0f * hx);\n        float _400 = max(dot(_394, _394), 9.9999999392252902907785028219223e-09f);\n        float _404 = dot(_388, _394);\n        float t = clamp((-_404) / _400, 0.0f, 1.0f);\n        if (_375)\n        {\n            float _419 = dot(r, _394);\n            float _425 = _400 - (_419 * _419);\n            if (abs(_425) > (9.9999997473787516355514526367188e-06f * _400))\n            {\n                t = clamp(((dot(r, _388) * _419) - _404) / _425, 0.0f, 1.0f);\n            }\n        }\n        return (p + _388) + (_394 * t);\n    }\n    float3 q = p;\n    float _457 = dot(r, axis);\n    bool _465;\n    if (_375)\n    {\n        _465 = abs(_457) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _465 = _375;\n    }\n    if (_465)\n    {\n        float _475 = dot(c - p, axis) / _457;\n        if (_475 > 0.0f)\n        {\n            q = p + (r * _475);\n        }\n    }\n    float3 _488 = q - c;\n    float2 xy = float2(dot(_488, ru), dot(_488, uu));\n    if (shape > 0.5f)\n    {\n        float _503 = length(xy);\n        if (_503 > hx)\n        {\n            xy *= (hx / _503);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _153 = abs(d);\n    float _158 = _153.x;\n    float _161 = _153.y;\n    bool _162 = _158 >= _161;\n    bool _171;\n    if (_162)\n    {\n        _171 = _158 >= _153.z;\n    }\n    else\n    {\n        _171 = _162;\n    }\n    int _172;\n    if (_171)\n    {\n        _172 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _188;\n        if (_161 >= _153.z)\n        {\n            _188 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _188 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _172 = _188;\n    }\n    return _172;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _293 = dot(d, right);\n    float _297 = dot(d, up);\n    float _308;\n    if (((_293 * _293) + (_297 * _297)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _308 = atan2(_297, _293) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _308 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_308 - floor(_308)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _541 = fa_light_base(param);\n    bool _545 = _213_fa_ambient.w > 4.5f;\n    int param_1 = _541;\n    float4 _549 = fa_light_texel(param_1);\n    int param_2 = _541 + 1;\n    float4 _554 = fa_light_texel(param_2);\n    float _557 = _554.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _569 = _545 && (_557 > 2.5f);\n    fa_light_is_area = _569;\n    bool _571 = _557 < 0.5f;\n    float3 l;\n    if (_571)\n    {\n        l = normalize(_549.xyz);\n        if (_545)\n        {\n            int param_3 = _541 + 6;\n            float4 _586 = fa_light_texel(param_3);\n            if (_586.z > 0.5f)\n            {\n                int param_4 = _541 + 4;\n                float4 _596 = fa_light_texel(param_4);\n                int param_5 = _541 + 5;\n                float4 _601 = fa_light_texel(param_5);\n                float2 param_6 = _586.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _596.xyz) * _596.w, (-dot(world_pos, _601.xyz)) * _601.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _631 = _549.xyz;\n        float3 _633 = _631 - world_pos;\n        float3 to_light = _633;\n        float _636 = length(_633);\n        float reach = _636;\n        bool front = true;\n        if (_569)\n        {\n            int param_8 = _541 + 7;\n            reach = max(_636 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _541 + 4;\n            float4 _660 = fa_light_texel(param_9);\n            int param_10 = _541 + 5;\n            float4 _665 = fa_light_texel(param_10);\n            int param_11 = _541 + 6;\n            float4 _670 = fa_light_texel(param_11);\n            float _671 = _670.w;\n            int param_12 = _541 + 2;\n            float3 _678 = normalize(fa_light_texel(param_12).xyz);\n            bool _680 = _671 > 1.5f;\n            bool _688;\n            if (!_680)\n            {\n                _688 = dot(_678, to_light) < 0.0f;\n            }\n            else\n            {\n                _688 = _680;\n            }\n            front = _688;\n            float3 r = 0.0f.xxx;\n            float3 _697 = _213_fa_camera_pos.xyz - world_pos;\n            bool _701 = dot(n, n) > 0.5f;\n            bool _709;\n            if (_701)\n            {\n                _709 = dot(_697, _697) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _709 = _701;\n            }\n            if (_709)\n            {\n                r = reflect(-normalize(_697), normalize(n));\n            }\n            float3 param_13 = _631;\n            float3 param_14 = _678;\n            float3 param_15 = _660.xyz;\n            float3 param_16 = _665.xyz;\n            float param_17 = _660.w;\n            float param_18 = _665.w;\n            float param_19 = _671;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _745 = length(to_light);\n        dist = _745;\n        l = to_light / max(_745, 9.9999997473787516355514526367188e-05f).xxx;\n        float _759 = reach / max(_549.w, 0.001000000047497451305389404296875f);\n        float _765 = clamp(1.0f - (_759 * _759), 0.0f, 1.0f);\n        float _767;\n        if (front)\n        {\n            _767 = _765 * _765;\n        }\n        else\n        {\n            _767 = 0.0f;\n        }\n        atten = _767;\n        bool _778 = _557 < 2.5f;\n        if ((_557 > 1.5f) && _778)\n        {\n            int param_22 = _541 + 2;\n            float4 _786 = fa_light_texel(param_22);\n            float _796 = _786.w;\n            int param_23 = _541 + 3;\n            float4 _801 = fa_light_texel(param_23);\n            float _802 = _801.x;\n            float cos_inner = _802;\n            if (_802 > 1.5f)\n            {\n                cos_inner = lerp(_796, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_796, cos_inner, dot(-l, normalize(_786.xyz)));\n        }\n        if (_545 && (_557 < 1.5f))\n        {\n            int param_24 = _541 + 6;\n            float4 _826 = fa_light_texel(param_24);\n            if (_826.z > 0.5f)\n            {\n                float3 _834 = -to_light;\n                int param_25 = _541 + 4;\n                int param_26 = _541 + 5;\n                float3 _848 = fa_light_texel(param_25).xyz;\n                float3 _852 = fa_light_texel(param_26).xyz;\n                float3 _861 = float3(dot(_834, _848), dot(_834, _852), dot(_834, cross(_848, _852)));\n                float3 param_27 = _861;\n                int _865 = fa_cube_face(param_27);\n                int param_28 = _865;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _892 = float2(dot(_861, cross(param_29, param_30)), dot(_861, param_30)) / max(dot(_861, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _896 = _865 / 3;\n                float2 param_31 = _826.xy + (float2(float(_865 - (_896 * 3)), float(_896)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _892.x), 0.5f - (0.5f * _892.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _541 + 7;\n            float4 _926 = fa_light_texel(param_33);\n            if (_926.z > 0.5f)\n            {\n                int param_34 = _541 + 2;\n                int param_35 = _541 + 4;\n                int param_36 = _541 + 5;\n                float2 param_37 = _926.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_545 && _778)\n            {\n                int param_42 = _541 + 6;\n                float4 _973 = fa_light_texel(param_42);\n                int param_43 = _541 + 7;\n                float4 _978 = fa_light_texel(param_43);\n                bool _981 = _973.z > 0.5f;\n                bool _988;\n                if (!_981)\n                {\n                    _988 = _978.z > 0.5f;\n                }\n                else\n                {\n                    _988 = _981;\n                }\n                if (_988)\n                {\n                    int param_44 = _541 + 2;\n                    float4 _995 = fa_light_texel(param_44);\n                    float3 _999 = normalize(_995.xyz);\n                    int param_45 = _541 + 4;\n                    float4 _1004 = fa_light_texel(param_45);\n                    int param_46 = _541 + 5;\n                    float4 _1009 = fa_light_texel(param_46);\n                    if (_981)\n                    {\n                        float3 _1017 = -to_light;\n                        float _1024 = _995.w;\n                        float _1040 = 0.5f / max(dot(_1017, _999) * (sqrt(max(1.0f - (_1024 * _1024), 0.0f)) / max(_1024, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _973.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1017, _1004.xyz) * _1040), 0.5f - (dot(_1017, _1009.xyz) * _1040));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_978.z > 0.5f)\n                    {\n                        float2 param_49 = _978.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _999;\n                        float3 param_52 = _1004.xyz;\n                        float3 param_53 = _1009.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _2517 = _554.xyz * atten;\n    if (_545)\n    {\n        _2517 *= fa_light_tint;\n    }\n    int _1109;\n    if (_571)\n    {\n        _1109 = 0;\n    }\n    else\n    {\n        _1109 = ((_557 > 1.5f) && (_557 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _2528 = { l, _2517, atten, 1.0f, dist, _1109 };\n    return _2528;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1159;\n    if (i == 0)\n    {\n        _1159 = _1169_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1175;\n        if (i == 1)\n        {\n            _1175 = _1169_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1183;\n            if (i == 2)\n            {\n                _1183 = _1169_fa_shadow_split.z;\n            }\n            else\n            {\n                _1183 = _1169_fa_shadow_split.w;\n            }\n            _1175 = _1183;\n        }\n        _1159 = _1175;\n    }\n    return _1159;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1216 = fa_shadow_depth(param, param_1);\n    float _1220;\n    if (conv.x < 0.5f)\n    {\n        _1220 = _1216;\n    }\n    else\n    {\n        _1220 = (conv.y * conv.z) / (conv.z - (_1216 * (conv.z - conv.y)));\n    }\n    return _1220;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1266 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1272 = float2(cos(_1266), sin(_1266));\n    float2 dir = _1272;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1281;\n        if (k < 0.0f)\n        {\n            _1281 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1281 = k;\n        }\n        float _1301 = clamp((_1281 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1321 = sqrt((float(i) + 0.5f) * 0.0625f) * _1301;\n            float2 param_3 = uv + (dir * (_1169_fa_shadow_bias.zw * _1321));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1335 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1335 < (zr - (_1321 * plane)))\n            {\n                sum += _1335;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1363 = sum / cnt;\n        float _1373;\n        if (k < 0.0f)\n        {\n            _1373 = (-k) / max(_1363, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1373 = k;\n        }\n        radius = clamp(((max(zr - _1363, 0.0f) * unit) * _1373) / texel_m, 1.5f, 16.0f);\n        dir = _1272;\n    }\n    float lit = 0.0f;\n    int _1400 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1400; i_1++)\n    {\n        float _1419 = sqrt((float(i_1) + 0.5f) / float(_1400)) * radius;\n        float2 param_7 = uv + (dir * (_1169_fa_shadow_bias.zw * _1419));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1419 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1400);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _1465 = max(_1169_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _1470 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1476 = sqrt(1.0f - (_1470 * _1470));\n    float _1484 = min(_1476 / max(_1470, 0.20000000298023223876953125f), 4.0f);\n    float _1489;\n    if (_1169_fa_shadow_bias.y > 0.0f)\n    {\n        _1489 = _1169_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1489 = 1.5f * _1169_fa_shadow_info[ci].x;\n    }\n    float4 _1514 = mul(float4(world + (n * (_1489 * _1476)), 1.0f), _1169_fa_shadow_mat[ci]);\n    float _1521 = _1514.x;\n    bool _1524 = _1521 < _1169_fa_shadow_rect[ci].x;\n    bool _1533;\n    if (!_1524)\n    {\n        _1533 = _1521 > _1169_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _1533 = _1524;\n    }\n    bool _1542;\n    if (!_1533)\n    {\n        _1542 = _1514.y < _1169_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _1542 = _1533;\n    }\n    bool _1551;\n    if (!_1542)\n    {\n        _1551 = _1514.y > _1169_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _1551 = _1542;\n    }\n    bool _1558;\n    if (!_1551)\n    {\n        _1558 = _1514.z > 1.0f;\n    }\n    else\n    {\n        _1558 = _1551;\n    }\n    if (_1558)\n    {\n        return -1.0f;\n    }\n    float _1566;\n    if (_1169_fa_shadow_bias.x > 0.0f)\n    {\n        _1566 = _1169_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1566 = 1.5f * _1169_fa_shadow_info[ci].x;\n    }\n    float2 param = _1514.xy;\n    float4 param_1 = _1169_fa_shadow_rect[ci];\n    float param_2 = _1514.z - ((_1566 * (1.0f + (0.5f * _1484))) / _1465);\n    float param_3 = _1169_fa_shadow_info[ci].x;\n    float param_4 = _1465;\n    float param_5 = _1465 * 0.25f;\n    float param_6 = ((_1169_fa_shadow_info[ci].x * min(_1484, 3.0f)) * 0.5f) / _1465;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_1169_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _1169_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_213_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _1944 = int(_1169_fa_shadow_cfg.x + 0.5f);\n    if (_1944 < 1)\n    {\n        return 1.0f;\n    }\n    float _1959 = dot(world - _1169_fa_shadow_eye.xyz, _1169_fa_shadow_fwd.xyz);\n    int param = _1944 - 1;\n    if (_1959 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _1971 = _1944 > 1;\n    bool _1978;\n    if (_1971)\n    {\n        _1978 = _1959 > _1169_fa_shadow_split.x;\n    }\n    else\n    {\n        _1978 = _1971;\n    }\n    if (_1978)\n    {\n        ci = 1;\n    }\n    bool _1982 = _1944 > 2;\n    bool _1989;\n    if (_1982)\n    {\n        _1989 = _1959 > _1169_fa_shadow_split.y;\n    }\n    else\n    {\n        _1989 = _1982;\n    }\n    if (_1989)\n    {\n        ci = 2;\n    }\n    bool _1993 = _1944 > 3;\n    bool _2000;\n    if (_1993)\n    {\n        _2000 = _1959 > _1169_fa_shadow_split.z;\n    }\n    else\n    {\n        _2000 = _1993;\n    }\n    if (_2000)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2011 = min(_1944, 4);\n    float _2052;\n    for (int c = ci; c < _2011; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2031 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _2031;\n            break;\n        }\n        if (_2031 < 0.0f)\n        {\n            continue;\n        }\n        s = _2031;\n        ci = c;\n        if (_1169_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2052 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2052 = _1169_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _2071 = _1169_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _2052, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_1959 - (fa_shadow_split_at(param_7) - _2071)) / _2071, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _2103;\n        if ((ci + 1) < _1944)\n        {\n            _2103 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _2103 = 1.0f;\n        }\n        s = lerp(s, _2103, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    return fa_shadow_sun(param, param_1, param_2);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _1624 = _213_fa_pbr.z < 0.5f;\n    bool _1631;\n    if (!_1624)\n    {\n        _1631 = _1169_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _1631 = _1624;\n    }\n    if (_1631)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1169_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _1644 = fa_light_texel(param);\n    float _1645 = _1644.x;\n    if (_1645 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _1654 = int(_1645 + 0.5f);\n    int param_1 = _1654;\n    float4 _1658 = fa_light_texel(param_1);\n    int param_2 = _1654 + 1;\n    float4 _1663 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _1666 = _1658.y;\n    if (_1666 > 0.0f)\n    {\n        float _1683 = 1.0f - smoothstep(0.75f * _1666, _1666, length(world - _1169_fa_shadow_eye.xyz));\n        fade = _1683;\n        if (_1683 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_1658.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _1707 = (_1654 + 2) + (face * 6);\n    int param_4 = _1707;\n    int param_5 = _1707 + 1;\n    int param_6 = _1707 + 3;\n    float4 _1721 = fa_light_texel(param_6);\n    int param_7 = _1707 + 4;\n    float4 _1726 = fa_light_texel(param_7);\n    int param_8 = _1707 + 5;\n    float4 _1731 = fa_light_texel(param_8);\n    float _1743 = _1731.x * max(dot(_1721, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _1748 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1771 = clamp(dot(n, _1721.xyz), -1.0f, 1.0f);\n    float _1790 = min(sqrt(1.0f - (_1771 * _1771)) / max(abs(dot(n, world - lpos)) / max(dot(_1721, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _1793 = _1663.y;\n    float _1795;\n    if (_1793 > 0.0f)\n    {\n        _1795 = _1793;\n    }\n    else\n    {\n        _1795 = 1.5f * _1743;\n    }\n    float4 _1815 = float4(world + (n * (_1795 * sqrt(1.0f - (_1748 * _1748)))), 1.0f);\n    float _1819 = dot(_1721, _1815);\n    float _1822 = _1731.y;\n    if (_1819 < _1822)\n    {\n        return 1.0f;\n    }\n    float2 _1837 = float2(dot(fa_light_texel(param_4), _1815), dot(fa_light_texel(param_5), _1815)) / _1819.xx;\n    float _1839 = _1837.x;\n    bool _1842 = _1839 < _1726.x;\n    bool _1851;\n    if (!_1842)\n    {\n        _1851 = _1839 > _1726.z;\n    }\n    else\n    {\n        _1851 = _1842;\n    }\n    bool _1860;\n    if (!_1851)\n    {\n        _1860 = _1837.y < _1726.y;\n    }\n    else\n    {\n        _1860 = _1851;\n    }\n    bool _1869;\n    if (!_1860)\n    {\n        _1869 = _1837.y > _1726.w;\n    }\n    else\n    {\n        _1869 = _1860;\n    }\n    if (_1869)\n    {\n        return 1.0f;\n    }\n    float _1875 = _1663.x;\n    float _1877;\n    if (_1875 > 0.0f)\n    {\n        _1877 = _1875;\n    }\n    else\n    {\n        _1877 = 1.5f * _1743;\n    }\n    float2 param_9 = _1837;\n    float4 param_10 = _1726;\n    float param_11 = _1819 - (_1877 * (1.0f + (0.5f * _1790)));\n    float param_12 = _1743;\n    float param_13 = 1.0f;\n    float param_14 = _1731.z * 0.25f;\n    float param_15 = (_1743 * min(_1790, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _1822, _1731.z);\n    int param_17 = int(_1658.z + 0.5f);\n    float param_18 = _1658.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _2148 = fa_light_sample_n(param, param_1, param_2);\n    float3 _2530 = _2148.color;\n    float _2532 = _2148.shadow;\n    if ((_2148.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _2148.direction;\n        float _2164 = fa_shadow(param_3, param_4, param_5);\n        _2532 = _2164;\n        _2530 *= _2164;\n    }\n    else\n    {\n        bool _2175 = _2148.type != 0;\n        bool _2181;\n        if (_2175)\n        {\n            _2181 = _2148.attenuation > 0.0f;\n        }\n        else\n        {\n            _2181 = _2175;\n        }\n        if (_2181)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _2148.direction;\n            float _2200 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _2532 = _2200;\n            _2530 *= _2200;\n        }\n    }\n    LightSample _2547 = { _2148.direction, _2530, _2148.attenuation, _2532, _2148._distance, _2148.type };\n    return _2547;\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _2213 = _213_fa_fog.w > 0.0f;\n    bool _2220;\n    if (!_2213)\n    {\n        _2220 = _213_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _2220 = _2213;\n    }\n    if (_2220)\n    {\n        float3 _2228 = world_pos - _213_fa_camera_pos.xyz;\n        float _2235 = dot(_2228, _213_fa_fog_c.xyz);\n        bool _2239 = _213_fa_fog_c.w > 0.5f;\n        float _2240;\n        if (_2239)\n        {\n            _2240 = _2235;\n        }\n        else\n        {\n            _2240 = length(_2228);\n        }\n        float _2252 = _2240 - _213_fa_fog_b.x;\n        if (_2252 > 0.0f)\n        {\n            float _2261 = _213_fa_fog.w * _2252;\n            float tau = _2261 * _2261;\n            if (_213_fa_fog_b.y > 0.0f)\n            {\n                float _2277;\n                if (_2239)\n                {\n                    _2277 = world_pos.y - (_213_fa_fog_c.y * _2235);\n                }\n                else\n                {\n                    _2277 = _213_fa_camera_pos.y;\n                }\n                float _2298 = lerp(_2277, world_pos.y, clamp(_213_fa_fog_b.x / _2240, 0.0f, 1.0f));\n                float _2302 = world_pos.y - _2298;\n                float _2307 = _2298 - _213_fa_fog_b.z;\n                float _2312 = world_pos.y - _213_fa_fog_b.z;\n                bool _2315 = _2307 <= 0.0f;\n                bool _2316 = !_2315;\n                bool _2322;\n                if (_2316)\n                {\n                    _2322 = _213_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2322 = _2315;\n                }\n                float _2323;\n                if (_2322)\n                {\n                    _2323 = _213_fa_fog_b.y;\n                }\n                else\n                {\n                    _2323 = _213_fa_fog_b.y * exp(-min(_213_fa_fog_b.w * _2307, 80.0f));\n                }\n                bool _2350;\n                if (_2316)\n                {\n                    _2350 = _213_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2350 = _2315;\n                }\n                float _2351;\n                if (_2350)\n                {\n                    _2351 = _213_fa_fog_b.y * _2307;\n                }\n                else\n                {\n                    _2351 = (_213_fa_fog_b.y * (1.0f - exp(-min(_213_fa_fog_b.w * _2307, 80.0f)))) / _213_fa_fog_b.w;\n                }\n                bool _2376 = _2312 <= 0.0f;\n                bool _2383;\n                if (!_2376)\n                {\n                    _2383 = _213_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2383 = _2376;\n                }\n                float _2384;\n                if (_2383)\n                {\n                    _2384 = _213_fa_fog_b.y * _2312;\n                }\n                else\n                {\n                    _2384 = (_213_fa_fog_b.y * (1.0f - exp(-min(_213_fa_fog_b.w * _2312, 80.0f)))) / _213_fa_fog_b.w;\n                }\n                float _2411;\n                if (abs(_2302) < 0.001000000047497451305389404296875f)\n                {\n                    _2411 = _2323;\n                }\n                else\n                {\n                    _2411 = (_2384 - _2351) / _2302;\n                }\n                tau += (_2252 * max(_2411, 0.0f));\n            }\n            result = lerp(result, _213_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _2449 = normalize(v_normal);\n    float3 lit = _213_fa_ambient.xyz * _2456_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _2449;\n        float4 param_3 = v_shadow;\n        LightSample _2481 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_2456_base.xyz * _2481.color) * max(dot(_2449, _2481.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _2504 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_2504, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_129",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1169",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_2456",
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
      "vs": "cbuffer fa_skin : register(b3)\n{\n    float4 _64_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _289_fa_view_proj : packoffset(c0);\n    row_major float4x4 _289_fa_light_vp : packoffset(c4);\n    float4 _289_fa_uv_scale : packoffset(c8);\n    float4 _289_fa_time : packoffset(c9);\n    float4 _289_fa_lm_so : packoffset(c10);\n    float4 _289_fa_retro : packoffset(c11);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_position;\nstatic float3 v_pos;\nstatic float3 v_normal;\nstatic float3 fa_normal;\nstatic float4 v_shadow;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_tangent;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4x4 fa_model;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights)\n{\n    int _70 = int(_64_fa_skin_info.x);\n    if (_70 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _112 = _70 + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _112;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _112 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _112 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_world_position(float3 p)\n{\n    return mul(float4(p, 1.0f), fa_model).xyz;\n}\n\nfloat3 fa_world_direction(float3 n)\n{\n    float3 _227 = cross(fa_model[1].xyz, fa_model[2].xyz);\n    return normalize((((_227 * n.x) + (cross(fa_model[2].xyz, fa_model[0].xyz) * n.y)) + (cross(fa_model[0].xyz, fa_model[1].xyz) * n.z)) * ((dot(fa_model[0].xyz, _227) < 0.0f) ? (-1.0f) : 1.0f));\n}\n\nfloat4 fa_shadow_coord(float3 world)\n{\n    return float4(world, 1.0f);\n}\n\nvoid fa_user_main()\n{\n    float3 param = fa_position;\n    float3 _269 = fa_world_position(param);\n    v_pos = _269;\n    float3 param_1 = fa_normal;\n    v_normal = fa_world_direction(param_1);\n    float3 param_2 = _269;\n    v_shadow = fa_shadow_coord(param_2);\n    gl_Position = mul(float4(_269, 1.0f), _289_fa_view_proj);\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    fa_model = mul(fa_skin_matrix(param, param_1), float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3));\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_tangent = stage_input.fa_tangent;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.v_pos = v_pos;\n    stage_output.v_normal = v_normal;\n    stage_output.v_shadow = v_shadow;\n    return stage_output;\n}\n",
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _213_fa_camera_pos : packoffset(c0);\n    float4 _213_fa_ambient : packoffset(c1);\n    float4 _213_fa_base_color : packoffset(c2);\n    float4 _213_fa_emissive : packoffset(c3);\n    float4 _213_fa_model_emissive : packoffset(c4);\n    float4 _213_fa_pbr : packoffset(c5);\n    float4 _213_fa_maps : packoffset(c6);\n    float4 _213_fa_fog : packoffset(c7);\n    float4 _213_fa_fog_b : packoffset(c8);\n    float4 _213_fa_fog_c : packoffset(c9);\n    float4 _213_fa_counts : packoffset(c10);\n    float4 _213_fa_env_sky : packoffset(c11);\n    float4 _213_fa_env_horizon : packoffset(c12);\n    float4 _213_fa_time : packoffset(c13);\n    float4 _213_fa_cl_vpx : packoffset(c14);\n    float4 _213_fa_cl_vpy : packoffset(c15);\n    float4 _213_fa_cl_vpw : packoffset(c16);\n    float4 _213_fa_cl_fwd : packoffset(c17);\n    float4 _213_fa_cl_grid : packoffset(c18);\n    float4 _213_fa_cl_info : packoffset(c19);\n    float4 _213_fa_layers_a : packoffset(c20);\n    float4 _213_fa_layers_b : packoffset(c21);\n    float4 _213_fa_layers_c : packoffset(c22);\n    float4 _213_fa_layers_d : packoffset(c23);\n    float4 _213_fa_ct_a : packoffset(c24);\n    float4 _213_fa_ct_b : packoffset(c25);\n    float4 _213_fa_ct_vpx : packoffset(c26);\n    float4 _213_fa_ct_vpy : packoffset(c27);\n    float4 _213_fa_ct_vpw : packoffset(c28);\n    float4 _213_fa_ct_fwd : packoffset(c29);\n    float4 _213_fa_tr_a : packoffset(c30);\n    float4 _213_fa_tr_b : packoffset(c31);\n    float4 _213_fa_probe_sh[9] : packoffset(c32);\n    float4 _213_fa_atlas : packoffset(c41);\n    float4 _213_fa_rpa_tile : packoffset(c42);\n    float4 _213_fa_rpa_pos : packoffset(c43);\n    float4 _213_fa_rpa_bx : packoffset(c44);\n    float4 _213_fa_rpa_by : packoffset(c45);\n    float4 _213_fa_rpa_bz : packoffset(c46);\n    float4 _213_fa_rpb_tile : packoffset(c47);\n    float4 _213_fa_rpb_pos : packoffset(c48);\n    float4 _213_fa_rpb_bx : packoffset(c49);\n    float4 _213_fa_rpb_by : packoffset(c50);\n    float4 _213_fa_rpb_bz : packoffset(c51);\n    float4 _213_fa_gi : packoffset(c52);\n    float4 _213_fa_gi_px : packoffset(c53);\n    float4 _213_fa_retro : packoffset(c54);\n    float4 _213_fa_retro_b : packoffset(c55);\n    float4 _213_fa_layers_e : packoffset(c56);\n    float4 _213_fa_layers_f : packoffset(c57);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1169_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1169_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1169_fa_shadow_info[4] : packoffset(c20);\n    float4 _1169_fa_shadow_split : packoffset(c24);\n    float4 _1169_fa_shadow_cfg : packoffset(c25);\n    float4 _1169_fa_shadow_bias : packoffset(c26);\n    float4 _1169_fa_shadow_eye : packoffset(c27);\n    float4 _1169_fa_shadow_fwd : packoffset(c28);\n    float4 _1169_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _2456_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_light_tex : register(t1);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_213_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_213_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _254_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _254_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _375 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _388 = (c - (ru * hx)) - p;\n        float3 _394 = ru * (2.0f * hx);\n        float _400 = max(dot(_394, _394), 9.9999999392252902907785028219223e-09f);\n        float _404 = dot(_388, _394);\n        float t = clamp((-_404) / _400, 0.0f, 1.0f);\n        if (_375)\n        {\n            float _419 = dot(r, _394);\n            float _425 = _400 - (_419 * _419);\n            if (abs(_425) > (9.9999997473787516355514526367188e-06f * _400))\n            {\n                t = clamp(((dot(r, _388) * _419) - _404) / _425, 0.0f, 1.0f);\n            }\n        }\n        return (p + _388) + (_394 * t);\n    }\n    float3 q = p;\n    float _457 = dot(r, axis);\n    bool _465;\n    if (_375)\n    {\n        _465 = abs(_457) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _465 = _375;\n    }\n    if (_465)\n    {\n        float _475 = dot(c - p, axis) / _457;\n        if (_475 > 0.0f)\n        {\n            q = p + (r * _475);\n        }\n    }\n    float3 _488 = q - c;\n    float2 xy = float2(dot(_488, ru), dot(_488, uu));\n    if (shape > 0.5f)\n    {\n        float _503 = length(xy);\n        if (_503 > hx)\n        {\n            xy *= (hx / _503);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _153 = abs(d);\n    float _158 = _153.x;\n    float _161 = _153.y;\n    bool _162 = _158 >= _161;\n    bool _171;\n    if (_162)\n    {\n        _171 = _158 >= _153.z;\n    }\n    else\n    {\n        _171 = _162;\n    }\n    int _172;\n    if (_171)\n    {\n        _172 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _188;\n        if (_161 >= _153.z)\n        {\n            _188 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _188 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _172 = _188;\n    }\n    return _172;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _293 = dot(d, right);\n    float _297 = dot(d, up);\n    float _308;\n    if (((_293 * _293) + (_297 * _297)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _308 = atan2(_297, _293) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _308 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_308 - floor(_308)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _541 = fa_light_base(param);\n    bool _545 = _213_fa_ambient.w > 4.5f;\n    int param_1 = _541;\n    float4 _549 = fa_light_texel(param_1);\n    int param_2 = _541 + 1;\n    float4 _554 = fa_light_texel(param_2);\n    float _557 = _554.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _569 = _545 && (_557 > 2.5f);\n    fa_light_is_area = _569;\n    bool _571 = _557 < 0.5f;\n    float3 l;\n    if (_571)\n    {\n        l = normalize(_549.xyz);\n        if (_545)\n        {\n            int param_3 = _541 + 6;\n            float4 _586 = fa_light_texel(param_3);\n            if (_586.z > 0.5f)\n            {\n                int param_4 = _541 + 4;\n                float4 _596 = fa_light_texel(param_4);\n                int param_5 = _541 + 5;\n                float4 _601 = fa_light_texel(param_5);\n                float2 param_6 = _586.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _596.xyz) * _596.w, (-dot(world_pos, _601.xyz)) * _601.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _631 = _549.xyz;\n        float3 _633 = _631 - world_pos;\n        float3 to_light = _633;\n        float _636 = length(_633);\n        float reach = _636;\n        bool front = true;\n        if (_569)\n        {\n            int param_8 = _541 + 7;\n            reach = max(_636 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _541 + 4;\n            float4 _660 = fa_light_texel(param_9);\n            int param_10 = _541 + 5;\n            float4 _665 = fa_light_texel(param_10);\n            int param_11 = _541 + 6;\n            float4 _670 = fa_light_texel(param_11);\n            float _671 = _670.w;\n            int param_12 = _541 + 2;\n            float3 _678 = normalize(fa_light_texel(param_12).xyz);\n            bool _680 = _671 > 1.5f;\n            bool _688;\n            if (!_680)\n            {\n                _688 = dot(_678, to_light) < 0.0f;\n            }\n            else\n            {\n                _688 = _680;\n            }\n            front = _688;\n            float3 r = 0.0f.xxx;\n            float3 _697 = _213_fa_camera_pos.xyz - world_pos;\n            bool _701 = dot(n, n) > 0.5f;\n            bool _709;\n            if (_701)\n            {\n                _709 = dot(_697, _697) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _709 = _701;\n            }\n            if (_709)\n            {\n                r = reflect(-normalize(_697), normalize(n));\n            }\n            float3 param_13 = _631;\n            float3 param_14 = _678;\n            float3 param_15 = _660.xyz;\n            float3 param_16 = _665.xyz;\n            float param_17 = _660.w;\n            float param_18 = _665.w;\n            float param_19 = _671;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _745 = length(to_light);\n        dist = _745;\n        l = to_light / max(_745, 9.9999997473787516355514526367188e-05f).xxx;\n        float _759 = reach / max(_549.w, 0.001000000047497451305389404296875f);\n        float _765 = clamp(1.0f - (_759 * _759), 0.0f, 1.0f);\n        float _767;\n        if (front)\n        {\n            _767 = _765 * _765;\n        }\n        else\n        {\n            _767 = 0.0f;\n        }\n        atten = _767;\n        bool _778 = _557 < 2.5f;\n        if ((_557 > 1.5f) && _778)\n        {\n            int param_22 = _541 + 2;\n            float4 _786 = fa_light_texel(param_22);\n            float _796 = _786.w;\n            int param_23 = _541 + 3;\n            float4 _801 = fa_light_texel(param_23);\n            float _802 = _801.x;\n            float cos_inner = _802;\n            if (_802 > 1.5f)\n            {\n                cos_inner = lerp(_796, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_796, cos_inner, dot(-l, normalize(_786.xyz)));\n        }\n        if (_545 && (_557 < 1.5f))\n        {\n            int param_24 = _541 + 6;\n            float4 _826 = fa_light_texel(param_24);\n            if (_826.z > 0.5f)\n            {\n                float3 _834 = -to_light;\n                int param_25 = _541 + 4;\n                int param_26 = _541 + 5;\n                float3 _848 = fa_light_texel(param_25).xyz;\n                float3 _852 = fa_light_texel(param_26).xyz;\n                float3 _861 = float3(dot(_834, _848), dot(_834, _852), dot(_834, cross(_848, _852)));\n                float3 param_27 = _861;\n                int _865 = fa_cube_face(param_27);\n                int param_28 = _865;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _892 = float2(dot(_861, cross(param_29, param_30)), dot(_861, param_30)) / max(dot(_861, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _896 = _865 / 3;\n                float2 param_31 = _826.xy + (float2(float(_865 - (_896 * 3)), float(_896)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _892.x), 0.5f - (0.5f * _892.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _541 + 7;\n            float4 _926 = fa_light_texel(param_33);\n            if (_926.z > 0.5f)\n            {\n                int param_34 = _541 + 2;\n                int param_35 = _541 + 4;\n                int param_36 = _541 + 5;\n                float2 param_37 = _926.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_545 && _778)\n            {\n                int param_42 = _541 + 6;\n                float4 _973 = fa_light_texel(param_42);\n                int param_43 = _541 + 7;\n                float4 _978 = fa_light_texel(param_43);\n                bool _981 = _973.z > 0.5f;\n                bool _988;\n                if (!_981)\n                {\n                    _988 = _978.z > 0.5f;\n                }\n                else\n                {\n                    _988 = _981;\n                }\n                if (_988)\n                {\n                    int param_44 = _541 + 2;\n                    float4 _995 = fa_light_texel(param_44);\n                    float3 _999 = normalize(_995.xyz);\n                    int param_45 = _541 + 4;\n                    float4 _1004 = fa_light_texel(param_45);\n                    int param_46 = _541 + 5;\n                    float4 _1009 = fa_light_texel(param_46);\n                    if (_981)\n                    {\n                        float3 _1017 = -to_light;\n                        float _1024 = _995.w;\n                        float _1040 = 0.5f / max(dot(_1017, _999) * (sqrt(max(1.0f - (_1024 * _1024), 0.0f)) / max(_1024, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _973.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1017, _1004.xyz) * _1040), 0.5f - (dot(_1017, _1009.xyz) * _1040));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_978.z > 0.5f)\n                    {\n                        float2 param_49 = _978.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _999;\n                        float3 param_52 = _1004.xyz;\n                        float3 param_53 = _1009.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _2517 = _554.xyz * atten;\n    if (_545)\n    {\n        _2517 *= fa_light_tint;\n    }\n    int _1109;\n    if (_571)\n    {\n        _1109 = 0;\n    }\n    else\n    {\n        _1109 = ((_557 > 1.5f) && (_557 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _2528 = { l, _2517, atten, 1.0f, dist, _1109 };\n    return _2528;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1159;\n    if (i == 0)\n    {\n        _1159 = _1169_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1175;\n        if (i == 1)\n        {\n            _1175 = _1169_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1183;\n            if (i == 2)\n            {\n                _1183 = _1169_fa_shadow_split.z;\n            }\n            else\n            {\n                _1183 = _1169_fa_shadow_split.w;\n            }\n            _1175 = _1183;\n        }\n        _1159 = _1175;\n    }\n    return _1159;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1216 = fa_shadow_depth(param, param_1);\n    float _1220;\n    if (conv.x < 0.5f)\n    {\n        _1220 = _1216;\n    }\n    else\n    {\n        _1220 = (conv.y * conv.z) / (conv.z - (_1216 * (conv.z - conv.y)));\n    }\n    return _1220;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1266 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1272 = float2(cos(_1266), sin(_1266));\n    float2 dir = _1272;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1281;\n        if (k < 0.0f)\n        {\n            _1281 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1281 = k;\n        }\n        float _1301 = clamp((_1281 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1321 = sqrt((float(i) + 0.5f) * 0.0625f) * _1301;\n            float2 param_3 = uv + (dir * (_1169_fa_shadow_bias.zw * _1321));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1335 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1335 < (zr - (_1321 * plane)))\n            {\n                sum += _1335;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1363 = sum / cnt;\n        float _1373;\n        if (k < 0.0f)\n        {\n            _1373 = (-k) / max(_1363, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1373 = k;\n        }\n        radius = clamp(((max(zr - _1363, 0.0f) * unit) * _1373) / texel_m, 1.5f, 16.0f);\n        dir = _1272;\n    }\n    float lit = 0.0f;\n    int _1400 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1400; i_1++)\n    {\n        float _1419 = sqrt((float(i_1) + 0.5f) / float(_1400)) * radius;\n        float2 param_7 = uv + (dir * (_1169_fa_shadow_bias.zw * _1419));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1419 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1400);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _1465 = max(_1169_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _1470 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1476 = sqrt(1.0f - (_1470 * _1470));\n    float _1484 = min(_1476 / max(_1470, 0.20000000298023223876953125f), 4.0f);\n    float _1489;\n    if (_1169_fa_shadow_bias.y > 0.0f)\n    {\n        _1489 = _1169_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1489 = 1.5f * _1169_fa_shadow_info[ci].x;\n    }\n    float4 _1514 = mul(float4(world + (n * (_1489 * _1476)), 1.0f), _1169_fa_shadow_mat[ci]);\n    float _1521 = _1514.x;\n    bool _1524 = _1521 < _1169_fa_shadow_rect[ci].x;\n    bool _1533;\n    if (!_1524)\n    {\n        _1533 = _1521 > _1169_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _1533 = _1524;\n    }\n    bool _1542;\n    if (!_1533)\n    {\n        _1542 = _1514.y < _1169_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _1542 = _1533;\n    }\n    bool _1551;\n    if (!_1542)\n    {\n        _1551 = _1514.y > _1169_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _1551 = _1542;\n    }\n    bool _1558;\n    if (!_1551)\n    {\n        _1558 = _1514.z > 1.0f;\n    }\n    else\n    {\n        _1558 = _1551;\n    }\n    if (_1558)\n    {\n        return -1.0f;\n    }\n    float _1566;\n    if (_1169_fa_shadow_bias.x > 0.0f)\n    {\n        _1566 = _1169_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1566 = 1.5f * _1169_fa_shadow_info[ci].x;\n    }\n    float2 param = _1514.xy;\n    float4 param_1 = _1169_fa_shadow_rect[ci];\n    float param_2 = _1514.z - ((_1566 * (1.0f + (0.5f * _1484))) / _1465);\n    float param_3 = _1169_fa_shadow_info[ci].x;\n    float param_4 = _1465;\n    float param_5 = _1465 * 0.25f;\n    float param_6 = ((_1169_fa_shadow_info[ci].x * min(_1484, 3.0f)) * 0.5f) / _1465;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_1169_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _1169_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_213_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _1944 = int(_1169_fa_shadow_cfg.x + 0.5f);\n    if (_1944 < 1)\n    {\n        return 1.0f;\n    }\n    float _1959 = dot(world - _1169_fa_shadow_eye.xyz, _1169_fa_shadow_fwd.xyz);\n    int param = _1944 - 1;\n    if (_1959 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _1971 = _1944 > 1;\n    bool _1978;\n    if (_1971)\n    {\n        _1978 = _1959 > _1169_fa_shadow_split.x;\n    }\n    else\n    {\n        _1978 = _1971;\n    }\n    if (_1978)\n    {\n        ci = 1;\n    }\n    bool _1982 = _1944 > 2;\n    bool _1989;\n    if (_1982)\n    {\n        _1989 = _1959 > _1169_fa_shadow_split.y;\n    }\n    else\n    {\n        _1989 = _1982;\n    }\n    if (_1989)\n    {\n        ci = 2;\n    }\n    bool _1993 = _1944 > 3;\n    bool _2000;\n    if (_1993)\n    {\n        _2000 = _1959 > _1169_fa_shadow_split.z;\n    }\n    else\n    {\n        _2000 = _1993;\n    }\n    if (_2000)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2011 = min(_1944, 4);\n    float _2052;\n    for (int c = ci; c < _2011; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2031 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _2031;\n            break;\n        }\n        if (_2031 < 0.0f)\n        {\n            continue;\n        }\n        s = _2031;\n        ci = c;\n        if (_1169_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2052 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2052 = _1169_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _2071 = _1169_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _2052, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_1959 - (fa_shadow_split_at(param_7) - _2071)) / _2071, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _2103;\n        if ((ci + 1) < _1944)\n        {\n            _2103 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _2103 = 1.0f;\n        }\n        s = lerp(s, _2103, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    return fa_shadow_sun(param, param_1, param_2);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _1624 = _213_fa_pbr.z < 0.5f;\n    bool _1631;\n    if (!_1624)\n    {\n        _1631 = _1169_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _1631 = _1624;\n    }\n    if (_1631)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1169_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _1644 = fa_light_texel(param);\n    float _1645 = _1644.x;\n    if (_1645 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _1654 = int(_1645 + 0.5f);\n    int param_1 = _1654;\n    float4 _1658 = fa_light_texel(param_1);\n    int param_2 = _1654 + 1;\n    float4 _1663 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _1666 = _1658.y;\n    if (_1666 > 0.0f)\n    {\n        float _1683 = 1.0f - smoothstep(0.75f * _1666, _1666, length(world - _1169_fa_shadow_eye.xyz));\n        fade = _1683;\n        if (_1683 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_1658.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _1707 = (_1654 + 2) + (face * 6);\n    int param_4 = _1707;\n    int param_5 = _1707 + 1;\n    int param_6 = _1707 + 3;\n    float4 _1721 = fa_light_texel(param_6);\n    int param_7 = _1707 + 4;\n    float4 _1726 = fa_light_texel(param_7);\n    int param_8 = _1707 + 5;\n    float4 _1731 = fa_light_texel(param_8);\n    float _1743 = _1731.x * max(dot(_1721, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _1748 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1771 = clamp(dot(n, _1721.xyz), -1.0f, 1.0f);\n    float _1790 = min(sqrt(1.0f - (_1771 * _1771)) / max(abs(dot(n, world - lpos)) / max(dot(_1721, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _1793 = _1663.y;\n    float _1795;\n    if (_1793 > 0.0f)\n    {\n        _1795 = _1793;\n    }\n    else\n    {\n        _1795 = 1.5f * _1743;\n    }\n    float4 _1815 = float4(world + (n * (_1795 * sqrt(1.0f - (_1748 * _1748)))), 1.0f);\n    float _1819 = dot(_1721, _1815);\n    float _1822 = _1731.y;\n    if (_1819 < _1822)\n    {\n        return 1.0f;\n    }\n    float2 _1837 = float2(dot(fa_light_texel(param_4), _1815), dot(fa_light_texel(param_5), _1815)) / _1819.xx;\n    float _1839 = _1837.x;\n    bool _1842 = _1839 < _1726.x;\n    bool _1851;\n    if (!_1842)\n    {\n        _1851 = _1839 > _1726.z;\n    }\n    else\n    {\n        _1851 = _1842;\n    }\n    bool _1860;\n    if (!_1851)\n    {\n        _1860 = _1837.y < _1726.y;\n    }\n    else\n    {\n        _1860 = _1851;\n    }\n    bool _1869;\n    if (!_1860)\n    {\n        _1869 = _1837.y > _1726.w;\n    }\n    else\n    {\n        _1869 = _1860;\n    }\n    if (_1869)\n    {\n        return 1.0f;\n    }\n    float _1875 = _1663.x;\n    float _1877;\n    if (_1875 > 0.0f)\n    {\n        _1877 = _1875;\n    }\n    else\n    {\n        _1877 = 1.5f * _1743;\n    }\n    float2 param_9 = _1837;\n    float4 param_10 = _1726;\n    float param_11 = _1819 - (_1877 * (1.0f + (0.5f * _1790)));\n    float param_12 = _1743;\n    float param_13 = 1.0f;\n    float param_14 = _1731.z * 0.25f;\n    float param_15 = (_1743 * min(_1790, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _1822, _1731.z);\n    int param_17 = int(_1658.z + 0.5f);\n    float param_18 = _1658.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _2148 = fa_light_sample_n(param, param_1, param_2);\n    float3 _2530 = _2148.color;\n    float _2532 = _2148.shadow;\n    if ((_2148.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _2148.direction;\n        float _2164 = fa_shadow(param_3, param_4, param_5);\n        _2532 = _2164;\n        _2530 *= _2164;\n    }\n    else\n    {\n        bool _2175 = _2148.type != 0;\n        bool _2181;\n        if (_2175)\n        {\n            _2181 = _2148.attenuation > 0.0f;\n        }\n        else\n        {\n            _2181 = _2175;\n        }\n        if (_2181)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _2148.direction;\n            float _2200 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _2532 = _2200;\n            _2530 *= _2200;\n        }\n    }\n    LightSample _2547 = { _2148.direction, _2530, _2148.attenuation, _2532, _2148._distance, _2148.type };\n    return _2547;\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _2213 = _213_fa_fog.w > 0.0f;\n    bool _2220;\n    if (!_2213)\n    {\n        _2220 = _213_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _2220 = _2213;\n    }\n    if (_2220)\n    {\n        float3 _2228 = world_pos - _213_fa_camera_pos.xyz;\n        float _2235 = dot(_2228, _213_fa_fog_c.xyz);\n        bool _2239 = _213_fa_fog_c.w > 0.5f;\n        float _2240;\n        if (_2239)\n        {\n            _2240 = _2235;\n        }\n        else\n        {\n            _2240 = length(_2228);\n        }\n        float _2252 = _2240 - _213_fa_fog_b.x;\n        if (_2252 > 0.0f)\n        {\n            float _2261 = _213_fa_fog.w * _2252;\n            float tau = _2261 * _2261;\n            if (_213_fa_fog_b.y > 0.0f)\n            {\n                float _2277;\n                if (_2239)\n                {\n                    _2277 = world_pos.y - (_213_fa_fog_c.y * _2235);\n                }\n                else\n                {\n                    _2277 = _213_fa_camera_pos.y;\n                }\n                float _2298 = lerp(_2277, world_pos.y, clamp(_213_fa_fog_b.x / _2240, 0.0f, 1.0f));\n                float _2302 = world_pos.y - _2298;\n                float _2307 = _2298 - _213_fa_fog_b.z;\n                float _2312 = world_pos.y - _213_fa_fog_b.z;\n                bool _2315 = _2307 <= 0.0f;\n                bool _2316 = !_2315;\n                bool _2322;\n                if (_2316)\n                {\n                    _2322 = _213_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2322 = _2315;\n                }\n                float _2323;\n                if (_2322)\n                {\n                    _2323 = _213_fa_fog_b.y;\n                }\n                else\n                {\n                    _2323 = _213_fa_fog_b.y * exp(-min(_213_fa_fog_b.w * _2307, 80.0f));\n                }\n                bool _2350;\n                if (_2316)\n                {\n                    _2350 = _213_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2350 = _2315;\n                }\n                float _2351;\n                if (_2350)\n                {\n                    _2351 = _213_fa_fog_b.y * _2307;\n                }\n                else\n                {\n                    _2351 = (_213_fa_fog_b.y * (1.0f - exp(-min(_213_fa_fog_b.w * _2307, 80.0f)))) / _213_fa_fog_b.w;\n                }\n                bool _2376 = _2312 <= 0.0f;\n                bool _2383;\n                if (!_2376)\n                {\n                    _2383 = _213_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _2383 = _2376;\n                }\n                float _2384;\n                if (_2383)\n                {\n                    _2384 = _213_fa_fog_b.y * _2312;\n                }\n                else\n                {\n                    _2384 = (_213_fa_fog_b.y * (1.0f - exp(-min(_213_fa_fog_b.w * _2312, 80.0f)))) / _213_fa_fog_b.w;\n                }\n                float _2411;\n                if (abs(_2302) < 0.001000000047497451305389404296875f)\n                {\n                    _2411 = _2323;\n                }\n                else\n                {\n                    _2411 = (_2384 - _2351) / _2302;\n                }\n                tau += (_2252 * max(_2411, 0.0f));\n            }\n            result = lerp(result, _213_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _2449 = normalize(v_normal);\n    float3 lit = _213_fa_ambient.xyz * _2456_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _2449;\n        float4 param_3 = v_shadow;\n        LightSample _2481 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_2456_base.xyz * _2481.color) * max(dot(_2449, _2481.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _2504 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_2504, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 9
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 10
          }
        ],
        "uniform_blocks": [
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_64",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_289",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_1169",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_2456",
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
      }
    }
  }
}
