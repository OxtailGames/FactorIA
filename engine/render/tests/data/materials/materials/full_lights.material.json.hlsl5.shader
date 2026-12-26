{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "cd56ce8bc0fdc11a25642cf2036a9cf8d09a05337fca99554012887b7f535ab9",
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
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _252_fa_camera_pos : packoffset(c0);\n    float4 _252_fa_ambient : packoffset(c1);\n    float4 _252_fa_base_color : packoffset(c2);\n    float4 _252_fa_emissive : packoffset(c3);\n    float4 _252_fa_model_emissive : packoffset(c4);\n    float4 _252_fa_pbr : packoffset(c5);\n    float4 _252_fa_maps : packoffset(c6);\n    float4 _252_fa_fog : packoffset(c7);\n    float4 _252_fa_fog_b : packoffset(c8);\n    float4 _252_fa_fog_c : packoffset(c9);\n    float4 _252_fa_counts : packoffset(c10);\n    float4 _252_fa_env_sky : packoffset(c11);\n    float4 _252_fa_env_horizon : packoffset(c12);\n    float4 _252_fa_time : packoffset(c13);\n    float4 _252_fa_cl_vpx : packoffset(c14);\n    float4 _252_fa_cl_vpy : packoffset(c15);\n    float4 _252_fa_cl_vpw : packoffset(c16);\n    float4 _252_fa_cl_fwd : packoffset(c17);\n    float4 _252_fa_cl_grid : packoffset(c18);\n    float4 _252_fa_cl_info : packoffset(c19);\n    float4 _252_fa_layers_a : packoffset(c20);\n    float4 _252_fa_layers_b : packoffset(c21);\n    float4 _252_fa_layers_c : packoffset(c22);\n    float4 _252_fa_layers_d : packoffset(c23);\n    float4 _252_fa_ct_a : packoffset(c24);\n    float4 _252_fa_ct_b : packoffset(c25);\n    float4 _252_fa_ct_vpx : packoffset(c26);\n    float4 _252_fa_ct_vpy : packoffset(c27);\n    float4 _252_fa_ct_vpw : packoffset(c28);\n    float4 _252_fa_ct_fwd : packoffset(c29);\n    float4 _252_fa_tr_a : packoffset(c30);\n    float4 _252_fa_tr_b : packoffset(c31);\n    float4 _252_fa_probe_sh[9] : packoffset(c32);\n    float4 _252_fa_atlas : packoffset(c41);\n    float4 _252_fa_rpa_tile : packoffset(c42);\n    float4 _252_fa_rpa_pos : packoffset(c43);\n    float4 _252_fa_rpa_bx : packoffset(c44);\n    float4 _252_fa_rpa_by : packoffset(c45);\n    float4 _252_fa_rpa_bz : packoffset(c46);\n    float4 _252_fa_rpb_tile : packoffset(c47);\n    float4 _252_fa_rpb_pos : packoffset(c48);\n    float4 _252_fa_rpb_bx : packoffset(c49);\n    float4 _252_fa_rpb_by : packoffset(c50);\n    float4 _252_fa_rpb_bz : packoffset(c51);\n    float4 _252_fa_gi : packoffset(c52);\n    float4 _252_fa_gi_px : packoffset(c53);\n    float4 _252_fa_retro : packoffset(c54);\n    float4 _252_fa_retro_b : packoffset(c55);\n    float4 _252_fa_layers_e : packoffset(c56);\n    float4 _252_fa_layers_f : packoffset(c57);\n    float4 _252_fa_leaf_a : packoffset(c58);\n    float4 _252_fa_leaf_b : packoffset(c59);\n    float4 _252_fa_weather : packoffset(c60);\n    float4 _252_fa_weather2 : packoffset(c61);\n    float4 _252_fa_weather3 : packoffset(c62);\n    float4 _252_fa_weather4 : packoffset(c63);\n    float4 _252_fa_camera_pos_r : packoffset(c64);\n    float4 _252_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1226_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1226_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1226_fa_shadow_info[4] : packoffset(c20);\n    float4 _1226_fa_shadow_split : packoffset(c24);\n    float4 _1226_fa_shadow_cfg : packoffset(c25);\n    float4 _1226_fa_shadow_bias : packoffset(c26);\n    float4 _1226_fa_shadow_eye : packoffset(c27);\n    float4 _1226_fa_shadow_fwd : packoffset(c28);\n    float4 _1226_fa_shadow_lcfg : packoffset(c29);\n    float4 _1226_fa_vsm_win[12] : packoffset(c30);\n    float4 _1226_fa_vsm_ax : packoffset(c42);\n    float4 _1226_fa_vsm_ay : packoffset(c43);\n    float4 _1226_fa_vsm_az : packoffset(c44);\n    float4 _1226_fa_vsm_sel : packoffset(c45);\n    float4 _1226_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _3216_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_light_tex : register(t1);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_252_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_252_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _293_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _293_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _414 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _427 = (c - (ru * hx)) - p;\n        float3 _433 = ru * (2.0f * hx);\n        float _439 = max(dot(_433, _433), 9.9999999392252902907785028219223e-09f);\n        float _443 = dot(_427, _433);\n        float t = clamp((-_443) / _439, 0.0f, 1.0f);\n        if (_414)\n        {\n            float _458 = dot(r, _433);\n            float _464 = _439 - (_458 * _458);\n            if (abs(_464) > (9.9999997473787516355514526367188e-06f * _439))\n            {\n                t = clamp(((dot(r, _427) * _458) - _443) / _464, 0.0f, 1.0f);\n            }\n        }\n        return (p + _427) + (_433 * t);\n    }\n    float3 q = p;\n    float _496 = dot(r, axis);\n    bool _504;\n    if (_414)\n    {\n        _504 = abs(_496) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _504 = _414;\n    }\n    if (_504)\n    {\n        float _514 = dot(c - p, axis) / _496;\n        if (_514 > 0.0f)\n        {\n            q = p + (r * _514);\n        }\n    }\n    float3 _527 = q - c;\n    float2 xy = float2(dot(_527, ru), dot(_527, uu));\n    if (shape > 0.5f)\n    {\n        float _542 = length(xy);\n        if (_542 > hx)\n        {\n            xy *= (hx / _542);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _194 = abs(d);\n    float _198 = _194.x;\n    float _201 = _194.y;\n    bool _202 = _198 >= _201;\n    bool _211;\n    if (_202)\n    {\n        _211 = _198 >= _194.z;\n    }\n    else\n    {\n        _211 = _202;\n    }\n    int _212;\n    if (_211)\n    {\n        _212 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _227;\n        if (_201 >= _194.z)\n        {\n            _227 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _227 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _212 = _227;\n    }\n    return _212;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _332 = dot(d, right);\n    float _336 = dot(d, up);\n    float _347;\n    if (((_332 * _332) + (_336 * _336)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _347 = atan2(_336, _332) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _347 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_347 - floor(_347)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _580 = fa_light_base(param);\n    bool _584 = _252_fa_ambient.w > 4.5f;\n    int param_1 = _580;\n    float4 _588 = fa_light_texel(param_1);\n    int param_2 = _580 + 1;\n    float4 _593 = fa_light_texel(param_2);\n    float _596 = _593.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _608 = _584 && (_596 > 2.5f);\n    fa_light_is_area = _608;\n    bool _610 = _596 < 0.5f;\n    float3 l;\n    if (_610)\n    {\n        l = normalize(_588.xyz);\n        if (_584)\n        {\n            int param_3 = _580 + 6;\n            float4 _625 = fa_light_texel(param_3);\n            if (_625.z > 0.5f)\n            {\n                int param_4 = _580 + 4;\n                float4 _635 = fa_light_texel(param_4);\n                int param_5 = _580 + 5;\n                float4 _640 = fa_light_texel(param_5);\n                float2 param_6 = _625.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _635.xyz) * _635.w, (-dot(world_pos, _640.xyz)) * _640.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _670 = _588.xyz;\n        float3 _672 = _670 - world_pos;\n        float3 to_light = _672;\n        float _675 = length(_672);\n        float reach = _675;\n        bool front = true;\n        if (_608)\n        {\n            int param_8 = _580 + 7;\n            reach = max(_675 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _580 + 4;\n            float4 _699 = fa_light_texel(param_9);\n            int param_10 = _580 + 5;\n            float4 _704 = fa_light_texel(param_10);\n            int param_11 = _580 + 6;\n            float4 _709 = fa_light_texel(param_11);\n            float _710 = _709.w;\n            int param_12 = _580 + 2;\n            float3 _717 = normalize(fa_light_texel(param_12).xyz);\n            bool _719 = _710 > 1.5f;\n            bool _727;\n            if (!_719)\n            {\n                _727 = dot(_717, to_light) < 0.0f;\n            }\n            else\n            {\n                _727 = _719;\n            }\n            front = _727;\n            float3 r = 0.0f.xxx;\n            float3 _736 = _252_fa_camera_pos.xyz - world_pos;\n            bool _740 = dot(n, n) > 0.5f;\n            bool _748;\n            if (_740)\n            {\n                _748 = dot(_736, _736) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _748 = _740;\n            }\n            if (_748)\n            {\n                r = reflect(-normalize(_736), normalize(n));\n            }\n            float3 param_13 = _670;\n            float3 param_14 = _717;\n            float3 param_15 = _699.xyz;\n            float3 param_16 = _704.xyz;\n            float param_17 = _699.w;\n            float param_18 = _704.w;\n            float param_19 = _710;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _784 = length(to_light);\n        dist = _784;\n        l = to_light / max(_784, 9.9999997473787516355514526367188e-05f).xxx;\n        float _798 = reach / max(_588.w, 0.001000000047497451305389404296875f);\n        float _804 = clamp(1.0f - (_798 * _798), 0.0f, 1.0f);\n        float _806;\n        if (front)\n        {\n            _806 = _804 * _804;\n        }\n        else\n        {\n            _806 = 0.0f;\n        }\n        atten = _806;\n        bool _817 = _596 < 2.5f;\n        if ((_596 > 1.5f) && _817)\n        {\n            int param_22 = _580 + 2;\n            float4 _825 = fa_light_texel(param_22);\n            float _835 = _825.w;\n            int param_23 = _580 + 3;\n            float4 _840 = fa_light_texel(param_23);\n            float _841 = _840.x;\n            float cos_inner = _841;\n            if (_841 > 1.5f)\n            {\n                cos_inner = lerp(_835, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_835, cos_inner, dot(-l, normalize(_825.xyz)));\n        }\n        if (_584 && (_596 < 1.5f))\n        {\n            int param_24 = _580 + 6;\n            float4 _865 = fa_light_texel(param_24);\n            if (_865.z > 0.5f)\n            {\n                float3 _873 = -to_light;\n                int param_25 = _580 + 4;\n                int param_26 = _580 + 5;\n                float3 _887 = fa_light_texel(param_25).xyz;\n                float3 _891 = fa_light_texel(param_26).xyz;\n                float3 _900 = float3(dot(_873, _887), dot(_873, _891), dot(_873, cross(_887, _891)));\n                float3 param_27 = _900;\n                int _904 = fa_cube_face(param_27);\n                int param_28 = _904;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _931 = float2(dot(_900, cross(param_29, param_30)), dot(_900, param_30)) / max(dot(_900, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _935 = _904 / 3;\n                float2 param_31 = _865.xy + (float2(float(_904 - (_935 * 3)), float(_935)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _931.x), 0.5f - (0.5f * _931.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _580 + 7;\n            float4 _965 = fa_light_texel(param_33);\n            if (_965.z > 0.5f)\n            {\n                int param_34 = _580 + 2;\n                int param_35 = _580 + 4;\n                int param_36 = _580 + 5;\n                float2 param_37 = _965.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_584 && _817)\n            {\n                int param_42 = _580 + 6;\n                float4 _1012 = fa_light_texel(param_42);\n                int param_43 = _580 + 7;\n                float4 _1017 = fa_light_texel(param_43);\n                bool _1020 = _1012.z > 0.5f;\n                bool _1027;\n                if (!_1020)\n                {\n                    _1027 = _1017.z > 0.5f;\n                }\n                else\n                {\n                    _1027 = _1020;\n                }\n                if (_1027)\n                {\n                    int param_44 = _580 + 2;\n                    float4 _1034 = fa_light_texel(param_44);\n                    float3 _1038 = normalize(_1034.xyz);\n                    int param_45 = _580 + 4;\n                    float4 _1043 = fa_light_texel(param_45);\n                    int param_46 = _580 + 5;\n                    float4 _1048 = fa_light_texel(param_46);\n                    if (_1020)\n                    {\n                        float3 _1056 = -to_light;\n                        float _1063 = _1034.w;\n                        float _1079 = 0.5f / max(dot(_1056, _1038) * (sqrt(max(1.0f - (_1063 * _1063), 0.0f)) / max(_1063, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1012.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1056, _1043.xyz) * _1079), 0.5f - (dot(_1056, _1048.xyz) * _1079));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1017.z > 0.5f)\n                    {\n                        float2 param_49 = _1017.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1038;\n                        float3 param_52 = _1043.xyz;\n                        float3 param_53 = _1048.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _3277 = _593.xyz * atten;\n    if (_584)\n    {\n        _3277 *= fa_light_tint;\n    }\n    int _1148;\n    if (_610)\n    {\n        _1148 = 0;\n    }\n    else\n    {\n        _1148 = ((_596 > 1.5f) && (_596 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _3288 = { l, _3277, atten, 1.0f, dist, _1148 };\n    return _3288;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1214;\n    if (i == 0)\n    {\n        _1214 = _1226_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1232;\n        if (i == 1)\n        {\n            _1232 = _1226_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1240;\n            if (i == 2)\n            {\n                _1240 = _1226_fa_shadow_split.z;\n            }\n            else\n            {\n                _1240 = _1226_fa_shadow_split.w;\n            }\n            _1232 = _1240;\n        }\n        _1214 = _1232;\n    }\n    return _1214;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_1226_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _1681 = fa_vsm_texel(param);\n    int _1684 = entry & 3;\n    float _1687;\n    if (_1684 == 0)\n    {\n        _1687 = _1681.x;\n    }\n    else\n    {\n        float _1695;\n        if (_1684 == 1)\n        {\n            _1695 = _1681.y;\n        }\n        else\n        {\n            float _1703;\n            if (_1684 == 2)\n            {\n                _1703 = _1681.z;\n            }\n            else\n            {\n                _1703 = _1681.w;\n            }\n            _1695 = _1703;\n        }\n        _1687 = _1695;\n    }\n    return _1687;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _1730 = 0.125f * exp2(float(level));\n    float _1736 = exp2(float(got - level));\n    float _1759 = _1730 * _1736;\n    return float4(_1226_fa_vsm_win[got].xy + (floor((page + floor(((_1226_fa_vsm_win[level].xy - _1226_fa_vsm_win[got].xy) / _1730.xx) + 0.5f.xx)) / _1736.xx) * _1759), _1759, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _1778 = 0.125f * exp2(float(level));\n    float2 _1787 = floor((at - _1226_fa_vsm_win[level].xy) / _1778.xx);\n    float _1789 = _1787.x;\n    bool _1790 = _1789 < 0.0f;\n    bool _1797;\n    if (!_1790)\n    {\n        _1797 = _1787.y < 0.0f;\n    }\n    else\n    {\n        _1797 = _1790;\n    }\n    bool _1804;\n    if (!_1797)\n    {\n        _1804 = _1789 >= 64.0f;\n    }\n    else\n    {\n        _1804 = _1797;\n    }\n    bool _1811;\n    if (!_1804)\n    {\n        _1811 = _1787.y >= 64.0f;\n    }\n    else\n    {\n        _1811 = _1804;\n    }\n    if (_1811)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _1828 = (int2(_1226_fa_vsm_win[level].zw + 0.5f.xx) + int2(_1787)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_1828.y * 64) + _1828.x;\n    float _1840 = fa_vsm_entry(param, param_1);\n    if (_1840 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _1854 = (int(_1840 + 0.5f) >> 14) & 15;\n    if (_1854 != level)\n    {\n        int param_2 = level;\n        int param_3 = _1854;\n        float2 param_4 = _1787;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _1840);\n    }\n    return float4(_1226_fa_vsm_win[level].xy + (_1787 * _1778), _1778, _1840);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _1891 = int(found.w + 0.5f);\n    int _1899 = (_1891 & 16383) - 1;\n    int _1905 = int(_1226_fa_vsm_az.w + 0.5f);\n    float _1909 = found.z * 0.0078125f;\n    float _1914;\n    if (_1226_fa_shadow_bias.y > 0.0f)\n    {\n        _1914 = _1226_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1914 = found.z * 0.01171875f;\n    }\n    float _1927 = _1914 * b.z;\n    int _1953 = _1899 / _1905;\n    float2 _1969 = (float2(float(_1899 - (_1953 * _1905)), float(_1953)) * 136.0f) + float2(4.0f, 4.0f + _1226_fa_vsm_atlas.w);\n    uv = (_1969 + clamp((((a.xy + (a.zw * _1927)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1226_fa_vsm_atlas.xy;\n    rect = float4((_1969 - 3.5f.xx) / _1226_fa_vsm_atlas.xy, (_1969 + 131.5f.xx) / _1226_fa_vsm_atlas.xy);\n    float _2001 = max(_1226_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _2006;\n    if (_1226_fa_shadow_bias.x > 0.0f)\n    {\n        _2006 = _1226_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2006 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _1927)) - _1226_fa_vsm_ax.w) * _1226_fa_vsm_ay.w, 0.0f, 1.0f) - ((_2006 * (1.0f + (0.5f * b.w))) / _2001), _1909, _2001, ((_1909 * min(b.w, 3.0f)) * 0.5f) / _2001);\n    fa_vsm_fresh = float(_1891 >> 18);\n    return (_1891 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _1527 = max(_1226_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _1532 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _1538 = sqrt(1.0f - (_1532 * _1532));\n    float _1546 = min(_1538 / max(_1532, 0.20000000298023223876953125f), 4.0f);\n    float _1551;\n    if (_1226_fa_shadow_bias.y > 0.0f)\n    {\n        _1551 = _1226_fa_shadow_bias.y;\n    }\n    else\n    {\n        _1551 = 1.5f * _1226_fa_shadow_info[ci].x;\n    }\n    float4 _1576 = mul(float4(world + (n * (_1551 * _1538)), 1.0f), _1226_fa_shadow_mat[ci]);\n    rect = _1226_fa_shadow_rect[ci];\n    uv = _1576.xy;\n    z = 0.0f.xxxx;\n    float _1585 = _1576.x;\n    bool _1588 = _1585 < rect.x;\n    bool _1597;\n    if (!_1588)\n    {\n        _1597 = _1585 > rect.z;\n    }\n    else\n    {\n        _1597 = _1588;\n    }\n    bool _1606;\n    if (!_1597)\n    {\n        _1606 = _1576.y < rect.y;\n    }\n    else\n    {\n        _1606 = _1597;\n    }\n    bool _1615;\n    if (!_1606)\n    {\n        _1615 = _1576.y > rect.w;\n    }\n    else\n    {\n        _1615 = _1606;\n    }\n    bool _1622;\n    if (!_1615)\n    {\n        _1622 = _1576.z > 1.0f;\n    }\n    else\n    {\n        _1622 = _1615;\n    }\n    if (_1622)\n    {\n        return false;\n    }\n    float _1631;\n    if (_1226_fa_shadow_bias.x > 0.0f)\n    {\n        _1631 = _1226_fa_shadow_bias.x;\n    }\n    else\n    {\n        _1631 = 1.5f * _1226_fa_shadow_info[ci].x;\n    }\n    z = float4(_1576.z - ((_1631 * (1.0f + (0.5f * _1546))) / _1527), _1226_fa_shadow_info[ci].x, _1527, ((_1226_fa_shadow_info[ci].x * min(_1546, 3.0f)) * 0.5f) / _1527);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1273 = fa_shadow_depth(param, param_1);\n    float _1277;\n    if (conv.x < 0.5f)\n    {\n        _1277 = _1273;\n    }\n    else\n    {\n        _1277 = (conv.y * conv.z) / (conv.z - (_1273 * (conv.z - conv.y)));\n    }\n    return _1277;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1175;\n    if (gl_FragCoord.x >= _252_fa_stereo_px.x)\n    {\n        _1175 = _252_fa_stereo_px.x;\n    }\n    else\n    {\n        _1175 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1175, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1323 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1329 = float2(cos(_1323), sin(_1323));\n    float2 dir = _1329;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1338;\n        if (k < 0.0f)\n        {\n            _1338 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1338 = k;\n        }\n        float _1362 = clamp((_1338 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1381 = sqrt((float(i) + 0.5f) * 0.0625f) * _1362;\n            float2 param_3 = uv + (dir * (_1226_fa_shadow_bias.zw * _1381));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1395 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1395 < (zr - (_1381 * plane)))\n            {\n                sum += _1395;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1423 = sum / cnt;\n        float _1433;\n        if (k < 0.0f)\n        {\n            _1433 = (-k) / max(_1423, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1433 = k;\n        }\n        fa_shadow_want = ((max(zr - _1423, 0.0f) * unit) * _1433) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _1329;\n    }\n    float lit = 0.0f;\n    int _1462 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _1462; i_1++)\n    {\n        float _1481 = sqrt((float(i_1) + 0.5f) / float(_1462)) * radius;\n        float2 param_7 = uv + (dir * (_1226_fa_shadow_bias.zw * _1481));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_1481 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_1462);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_252_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2383 = int(_1226_fa_shadow_cfg.x + 0.5f);\n    if (_2383 < 1)\n    {\n        return 1.0f;\n    }\n    bool _2392 = _1226_fa_shadow_lcfg.y > 0.5f;\n    float _2402 = dot(world - _1226_fa_shadow_eye.xyz, _1226_fa_shadow_fwd.xyz);\n    float _2405;\n    if (_2392)\n    {\n        _2405 = _1226_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _2383 - 1;\n        _2405 = fa_shadow_split_at(param);\n    }\n    if (_2402 > _2405)\n    {\n        return 1.0f;\n    }\n    int _2427 = int(_1226_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_2392)\n    {\n        int _2445 = int(_1226_fa_vsm_sel.w + 0.5f);\n        float _2461 = log2(max(((_1226_fa_vsm_sel.x * _2402) + _1226_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _1226_fa_vsm_sel.z;\n        int _2466 = clamp(int(floor(_2461)), 0, _2445);\n        own = _2466;\n        if (((_1226_fa_shadow_cfg.y > 0.0f) && (_2461 > 0.0f)) && (_2466 < _2445))\n        {\n            t = clamp((frac(_2461) - (1.0f - _1226_fa_shadow_cfg.y)) / _1226_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _2491 = (_2427 == 2) && (own < _2445);\n        wide = _2491;\n        int _2493;\n        if (_2491)\n        {\n            _2493 = min((own + 2), _2445);\n        }\n        else\n        {\n            _2493 = own;\n        }\n        m = _2493;\n        end = _2445 + 1;\n        tries = _2445 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _2509 = _2383 > 1;\n        bool _2516;\n        if (_2509)\n        {\n            _2516 = _2402 > _1226_fa_shadow_split.x;\n        }\n        else\n        {\n            _2516 = _2509;\n        }\n        if (_2516)\n        {\n            m = 1;\n        }\n        bool _2520 = _2383 > 2;\n        bool _2527;\n        if (_2520)\n        {\n            _2527 = _2402 > _1226_fa_shadow_split.y;\n        }\n        else\n        {\n            _2527 = _2520;\n        }\n        if (_2527)\n        {\n            m = 2;\n        }\n        bool _2531 = _2383 > 3;\n        bool _2538;\n        if (_2531)\n        {\n            _2538 = _2402 > _1226_fa_shadow_split.z;\n        }\n        else\n        {\n            _2538 = _2531;\n        }\n        if (_2538)\n        {\n            m = 3;\n        }\n        int _2542 = min(_2383, 4);\n        end = _2542;\n        tries = _2542;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_2392)\n    {\n        pa = float4(dot(world, _1226_fa_vsm_ax.xyz), dot(world, _1226_fa_vsm_ay.xyz), dot(n, _1226_fa_vsm_ax.xyz), dot(n, _1226_fa_vsm_ay.xyz));\n        float _2578 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _2584 = sqrt(1.0f - (_2578 * _2578));\n        pb = float4(dot(world, _1226_fa_vsm_az.xyz), dot(n, _1226_fa_vsm_az.xyz), _2584, min(_2584 / max(_2578, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _2747;\n    float _2775;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_2392)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _2632 = fa_vsm_page_at(param_1, param_2);\n            float _2634 = _2632.w;\n            bool _2635 = _2634 >= 0.0f;\n            has = _2635;\n            none = (_2634 > (-1.5f)) && (!_2635);\n            if (_2635)\n            {\n                float4 param_3 = _2632;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _2655 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _2655;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _2671 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _2671;\n        }\n        float v = -1.0f;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _2427;\n            float param_25 = _1226_fa_shadow_cfg.w;\n            float _2705 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _2705;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _2714 = (v >= 0.0f) && (v < 1.0f);\n            bool _2725;\n            if (_2714)\n            {\n                _2725 = (fa_shadow_want * exp2(float(m - own))) > 3.5f;\n            }\n            else\n            {\n                _2725 = _2714;\n            }\n            if (!_2725)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _2747 = end;\n            }\n            else\n            {\n                _2747 = m + 1;\n            }\n            m = _2747;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_2392)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_1226_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _2775 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _2775 = _1226_fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _2794 = _1226_fa_shadow_cfg.y * max(fa_shadow_split_at(param_27) - _2775, 9.9999997473787516355514526367188e-05f);\n                int param_28 = m;\n                t = clamp((_2402 - (fa_shadow_split_at(param_28) - _2794)) / _2794, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_2392)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_2392)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _2843 = max(_1226_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _1226_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_2402 - (_1226_fa_shadow_split.x - _2843)) / _2843, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _2864;\n        if ((found + 1) < _2383)\n        {\n            _2864 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _2864 = 1.0f;\n        }\n        s = lerp(s, _2864, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _2892 = fa_shadow_sun(param, param_1, param_2);\n    return _2892;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2063 = _252_fa_pbr.z < 0.5f;\n    bool _2070;\n    if (!_2063)\n    {\n        _2070 = _1226_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2070 = _2063;\n    }\n    if (_2070)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1226_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2083 = fa_light_texel(param);\n    float _2084 = _2083.x;\n    if (_2084 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2093 = int(_2084 + 0.5f);\n    int param_1 = _2093;\n    float4 _2097 = fa_light_texel(param_1);\n    int param_2 = _2093 + 1;\n    float4 _2102 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2105 = _2097.y;\n    if (_2105 > 0.0f)\n    {\n        float _2122 = 1.0f - smoothstep(0.75f * _2105, _2105, length(world - _1226_fa_shadow_eye.xyz));\n        fade = _2122;\n        if (_2122 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2097.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2146 = (_2093 + 2) + (face * 6);\n    int param_4 = _2146;\n    int param_5 = _2146 + 1;\n    int param_6 = _2146 + 3;\n    float4 _2160 = fa_light_texel(param_6);\n    int param_7 = _2146 + 4;\n    float4 _2165 = fa_light_texel(param_7);\n    int param_8 = _2146 + 5;\n    float4 _2170 = fa_light_texel(param_8);\n    float _2182 = _2170.x * max(dot(_2160, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2187 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2210 = clamp(dot(n, _2160.xyz), -1.0f, 1.0f);\n    float _2229 = min(sqrt(1.0f - (_2210 * _2210)) / max(abs(dot(n, world - lpos)) / max(dot(_2160, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2232 = _2102.y;\n    float _2234;\n    if (_2232 > 0.0f)\n    {\n        _2234 = _2232;\n    }\n    else\n    {\n        _2234 = 1.5f * _2182;\n    }\n    float4 _2254 = float4(world + (n * (_2234 * sqrt(1.0f - (_2187 * _2187)))), 1.0f);\n    float _2258 = dot(_2160, _2254);\n    float _2261 = _2170.y;\n    if (_2258 < _2261)\n    {\n        return 1.0f;\n    }\n    float2 _2276 = float2(dot(fa_light_texel(param_4), _2254), dot(fa_light_texel(param_5), _2254)) / _2258.xx;\n    float _2278 = _2276.x;\n    bool _2281 = _2278 < _2165.x;\n    bool _2290;\n    if (!_2281)\n    {\n        _2290 = _2278 > _2165.z;\n    }\n    else\n    {\n        _2290 = _2281;\n    }\n    bool _2299;\n    if (!_2290)\n    {\n        _2299 = _2276.y < _2165.y;\n    }\n    else\n    {\n        _2299 = _2290;\n    }\n    bool _2308;\n    if (!_2299)\n    {\n        _2308 = _2276.y > _2165.w;\n    }\n    else\n    {\n        _2308 = _2299;\n    }\n    if (_2308)\n    {\n        return 1.0f;\n    }\n    float _2314 = _2102.x;\n    float _2316;\n    if (_2314 > 0.0f)\n    {\n        _2316 = _2314;\n    }\n    else\n    {\n        _2316 = 1.5f * _2182;\n    }\n    float2 param_9 = _2276;\n    float4 param_10 = _2165;\n    float param_11 = _2258 - (_2316 * (1.0f + (0.5f * _2229)));\n    float param_12 = _2182;\n    float param_13 = 1.0f;\n    float param_14 = _2170.z * 0.25f;\n    float param_15 = (_2182 * min(_2229, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2261, _2170.z);\n    int param_17 = int(_2097.z + 0.5f);\n    float param_18 = _2097.w;\n    float _2367 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return lerp(1.0f, _2367, fade);\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _2909 = fa_light_sample_n(param, param_1, param_2);\n    float3 _3290 = _2909.color;\n    float _3292 = _2909.shadow;\n    if ((_2909.type == 0) && (li == 0))\n    {\n        float4 param_3 = coord;\n        float3 param_4 = gn;\n        float3 param_5 = _2909.direction;\n        float _2925 = fa_shadow(param_3, param_4, param_5);\n        _3292 = _2925;\n        _3290 *= _2925;\n    }\n    else\n    {\n        bool _2936 = _2909.type != 0;\n        bool _2942;\n        if (_2936)\n        {\n            _2942 = _2909.attenuation > 0.0f;\n        }\n        else\n        {\n            _2942 = _2936;\n        }\n        if (_2942)\n        {\n            int param_6 = li;\n            int param_7 = fa_light_base(param_6);\n            int param_8 = li;\n            float3 param_9 = fa_light_texel(param_7).xyz;\n            float3 param_10 = world_pos;\n            float3 param_11 = gn;\n            float3 param_12 = _2909.direction;\n            float _2961 = fa_shadow_local(param_8, param_9, param_10, param_11, param_12);\n            _3292 = _2961;\n            _3290 *= _2961;\n        }\n    }\n    LightSample _3307 = { _2909.direction, _3290, _2909.attenuation, _3292, _2909._distance, _2909.type };\n    return _3307;\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _2974 = _252_fa_fog.w > 0.0f;\n    bool _2981;\n    if (!_2974)\n    {\n        _2981 = _252_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _2981 = _2974;\n    }\n    if (_2981)\n    {\n        float3 _2989 = world_pos - _252_fa_camera_pos.xyz;\n        float _2995 = dot(_2989, _252_fa_fog_c.xyz);\n        bool _2999 = _252_fa_fog_c.w > 0.5f;\n        float _3000;\n        if (_2999)\n        {\n            _3000 = _2995;\n        }\n        else\n        {\n            _3000 = length(_2989);\n        }\n        float _3012 = _3000 - _252_fa_fog_b.x;\n        if (_3012 > 0.0f)\n        {\n            float _3021 = _252_fa_fog.w * _3012;\n            float tau = _3021 * _3021;\n            if (_252_fa_fog_b.y > 0.0f)\n            {\n                float _3037;\n                if (_2999)\n                {\n                    _3037 = world_pos.y - (_252_fa_fog_c.y * _2995);\n                }\n                else\n                {\n                    _3037 = _252_fa_camera_pos.y;\n                }\n                float _3058 = lerp(_3037, world_pos.y, clamp(_252_fa_fog_b.x / _3000, 0.0f, 1.0f));\n                float _3062 = world_pos.y - _3058;\n                float _3067 = _3058 - _252_fa_fog_b.z;\n                float _3072 = world_pos.y - _252_fa_fog_b.z;\n                bool _3075 = _3067 <= 0.0f;\n                bool _3076 = !_3075;\n                bool _3082;\n                if (_3076)\n                {\n                    _3082 = _252_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3082 = _3075;\n                }\n                float _3083;\n                if (_3082)\n                {\n                    _3083 = _252_fa_fog_b.y;\n                }\n                else\n                {\n                    _3083 = _252_fa_fog_b.y * exp(-min(_252_fa_fog_b.w * _3067, 80.0f));\n                }\n                bool _3110;\n                if (_3076)\n                {\n                    _3110 = _252_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3110 = _3075;\n                }\n                float _3111;\n                if (_3110)\n                {\n                    _3111 = _252_fa_fog_b.y * _3067;\n                }\n                else\n                {\n                    _3111 = (_252_fa_fog_b.y * (1.0f - exp(-min(_252_fa_fog_b.w * _3067, 80.0f)))) / _252_fa_fog_b.w;\n                }\n                bool _3136 = _3072 <= 0.0f;\n                bool _3143;\n                if (!_3136)\n                {\n                    _3143 = _252_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _3143 = _3136;\n                }\n                float _3144;\n                if (_3143)\n                {\n                    _3144 = _252_fa_fog_b.y * _3072;\n                }\n                else\n                {\n                    _3144 = (_252_fa_fog_b.y * (1.0f - exp(-min(_252_fa_fog_b.w * _3072, 80.0f)))) / _252_fa_fog_b.w;\n                }\n                float _3171;\n                if (abs(_3062) < 0.001000000047497451305389404296875f)\n                {\n                    _3171 = _3083;\n                }\n                else\n                {\n                    _3171 = (_3144 - _3111) / _3062;\n                }\n                tau += (_3012 * max(_3171, 0.0f));\n            }\n            result = lerp(result, _252_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _3209 = normalize(v_normal);\n    float3 lit = _252_fa_ambient.xyz * _3216_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _3209;\n        float4 param_3 = v_shadow;\n        LightSample _3241 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_3216_base.xyz * _3241.color) * max(dot(_3209, _3241.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _3264 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_3264, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_252",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1226",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3216",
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
            "inst_name": "_252",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1226",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_3216",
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
