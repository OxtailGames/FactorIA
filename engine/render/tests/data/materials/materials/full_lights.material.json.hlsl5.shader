{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "e49441ad4b9af224b28a78c063249304fba3e68381cd3c48a8a691d034ef2201",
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
      "fs": "struct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _659_fa_camera_pos : packoffset(c0);\n    float4 _659_fa_ambient : packoffset(c1);\n    float4 _659_fa_base_color : packoffset(c2);\n    float4 _659_fa_emissive : packoffset(c3);\n    float4 _659_fa_model_emissive : packoffset(c4);\n    float4 _659_fa_pbr : packoffset(c5);\n    float4 _659_fa_maps : packoffset(c6);\n    float4 _659_fa_fog : packoffset(c7);\n    float4 _659_fa_fog_b : packoffset(c8);\n    float4 _659_fa_fog_c : packoffset(c9);\n    float4 _659_fa_counts : packoffset(c10);\n    float4 _659_fa_env_sky : packoffset(c11);\n    float4 _659_fa_env_horizon : packoffset(c12);\n    float4 _659_fa_time : packoffset(c13);\n    float4 _659_fa_cl_vpx : packoffset(c14);\n    float4 _659_fa_cl_vpy : packoffset(c15);\n    float4 _659_fa_cl_vpw : packoffset(c16);\n    float4 _659_fa_cl_fwd : packoffset(c17);\n    float4 _659_fa_cl_grid : packoffset(c18);\n    float4 _659_fa_cl_info : packoffset(c19);\n    float4 _659_fa_layers_a : packoffset(c20);\n    float4 _659_fa_layers_b : packoffset(c21);\n    float4 _659_fa_layers_c : packoffset(c22);\n    float4 _659_fa_layers_d : packoffset(c23);\n    float4 _659_fa_ct_a : packoffset(c24);\n    float4 _659_fa_ct_b : packoffset(c25);\n    float4 _659_fa_ct_vpx : packoffset(c26);\n    float4 _659_fa_ct_vpy : packoffset(c27);\n    float4 _659_fa_ct_vpw : packoffset(c28);\n    float4 _659_fa_ct_fwd : packoffset(c29);\n    float4 _659_fa_tr_a : packoffset(c30);\n    float4 _659_fa_tr_b : packoffset(c31);\n    float4 _659_fa_probe_sh[9] : packoffset(c32);\n    float4 _659_fa_atlas : packoffset(c41);\n    float4 _659_fa_rpa_tile : packoffset(c42);\n    float4 _659_fa_rpa_pos : packoffset(c43);\n    float4 _659_fa_rpa_bx : packoffset(c44);\n    float4 _659_fa_rpa_by : packoffset(c45);\n    float4 _659_fa_rpa_bz : packoffset(c46);\n    float4 _659_fa_rpb_tile : packoffset(c47);\n    float4 _659_fa_rpb_pos : packoffset(c48);\n    float4 _659_fa_rpb_bx : packoffset(c49);\n    float4 _659_fa_rpb_by : packoffset(c50);\n    float4 _659_fa_rpb_bz : packoffset(c51);\n    float4 _659_fa_gi : packoffset(c52);\n    float4 _659_fa_gi_px : packoffset(c53);\n    float4 _659_fa_pv : packoffset(c54);\n    float4 _659_fa_retro : packoffset(c55);\n    float4 _659_fa_retro_b : packoffset(c56);\n    float4 _659_fa_layers_e : packoffset(c57);\n    float4 _659_fa_layers_f : packoffset(c58);\n    float4 _659_fa_leaf_a : packoffset(c59);\n    float4 _659_fa_leaf_b : packoffset(c60);\n    float4 _659_fa_weather : packoffset(c61);\n    float4 _659_fa_weather2 : packoffset(c62);\n    float4 _659_fa_vt[5] : packoffset(c63);\n    float4 _659_fa_weather3 : packoffset(c68);\n    float4 _659_fa_weather4 : packoffset(c69);\n    float4 _659_fa_camera_pos_r : packoffset(c70);\n    float4 _659_fa_stereo_px : packoffset(c71);\n    float4 _659_fa_fg0 : packoffset(c72);\n    float4 _659_fa_fg1 : packoffset(c73);\n    float4 _659_fa_fg_rect : packoffset(c74);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _1771_fa_shadow_mat[4] : packoffset(c0);\n    float4 _1771_fa_shadow_rect[4] : packoffset(c16);\n    float4 _1771_fa_shadow_info[4] : packoffset(c20);\n    float4 _1771_fa_shadow_split : packoffset(c24);\n    float4 _1771_fa_shadow_cfg : packoffset(c25);\n    float4 _1771_fa_shadow_bias : packoffset(c26);\n    float4 _1771_fa_shadow_eye : packoffset(c27);\n    float4 _1771_fa_shadow_fwd : packoffset(c28);\n    float4 _1771_fa_shadow_lcfg : packoffset(c29);\n    float4 _1771_fa_vsm_win[12] : packoffset(c30);\n    float4 _1771_fa_vsm_ax : packoffset(c42);\n    float4 _1771_fa_vsm_ay : packoffset(c43);\n    float4 _1771_fa_vsm_az : packoffset(c44);\n    float4 _1771_fa_vsm_sel : packoffset(c45);\n    float4 _1771_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _4419_base : packoffset(c0);\n};\n\nTexture2D<float4> fa_full_screen_tex : register(t3);\nSamplerState fa_full_shadow_smp : register(s1);\nTexture2D<float4> fa_full_light_tex : register(t1);\nTexture2D<float4> fa_full_light_atlas : register(t2);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_full_shadow_tex : register(t0);\n\nstatic float4 gl_FragCoord;\nstatic float3 v_normal;\nstatic float3 v_pos;\nstatic float4 v_shadow;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 v_pos : TEXCOORD0;\n    float3 v_normal : TEXCOORD1;\n    float4 v_shadow : TEXCOORD2;\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nint fa_light_count()\n{\n    return min(int(_659_fa_counts.x), 32);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_659_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_full_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _718_dummy_parameter;\n    return fa_full_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_full_light_atlas, uint(0), _718_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_cloud_shadow(float4 e, float2 centre, float3 p, float3 l)\n{\n    float2 _769 = ((p.xz - ((l.xz / max(l.y, 0.07999999821186065673828125f).xx) * p.y)) * float2(e.w, -e.w)) + 0.5f.xx;\n    float2 _782 = abs(_769 - ((centre * float2(e.w, -e.w)) + 0.5f.xx));\n    float _788 = floor(e.z * 0.000244140625f);\n    float2 param = float2(e.z - (_788 * 4096.0f), _788);\n    float2 param_1 = frac(_769);\n    return lerp(lerp(fa_cookie_sample(param, param_1), e.x.xxx, clamp((max(_782.x, _782.y) - 0.4199999868869781494140625f) * 12.5f, 0.0f, 1.0f).xxx), 1.0f.xxx, clamp((p.y - e.y) * 0.0024999999441206455230712890625f, 0.0f, 1.0f).xxx);\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _925 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _938 = (c - (ru * hx)) - p;\n        float3 _944 = ru * (2.0f * hx);\n        float _950 = max(dot(_944, _944), 9.9999999392252902907785028219223e-09f);\n        float _954 = dot(_938, _944);\n        float t = clamp((-_954) / _950, 0.0f, 1.0f);\n        if (_925)\n        {\n            float _969 = dot(r, _944);\n            float _975 = _950 - (_969 * _969);\n            if (abs(_975) > (9.9999997473787516355514526367188e-06f * _950))\n            {\n                t = clamp(((dot(r, _938) * _969) - _954) / _975, 0.0f, 1.0f);\n            }\n        }\n        return (p + _938) + (_944 * t);\n    }\n    float3 q = p;\n    float _1007 = dot(r, axis);\n    bool _1014;\n    if (_925)\n    {\n        _1014 = abs(_1007) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1014 = _925;\n    }\n    if (_1014)\n    {\n        float _1024 = dot(c - p, axis) / _1007;\n        if (_1024 > 0.0f)\n        {\n            q = p + (r * _1024);\n        }\n    }\n    float3 _1037 = q - c;\n    float2 xy = float2(dot(_1037, ru), dot(_1037, uu));\n    if (shape > 0.5f)\n    {\n        float _1052 = length(xy);\n        if (_1052 > hx)\n        {\n            xy *= (hx / _1052);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _530 = abs(d);\n    float _532 = _530.x;\n    float _534 = _530.y;\n    bool _535 = _532 >= _534;\n    bool _543;\n    if (_535)\n    {\n        _543 = _532 >= _530.z;\n    }\n    else\n    {\n        _543 = _535;\n    }\n    int _544;\n    if (_543)\n    {\n        _544 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _557;\n        if (_534 >= _530.z)\n        {\n            _557 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _557 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _544 = _557;\n    }\n    return _544;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _844 = dot(d, right);\n    float _848 = dot(d, up);\n    float _859;\n    if (((_844 * _844) + (_848 * _848)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _859 = atan2(_848, _844) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _859 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_859 - floor(_859)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1090 = fa_light_base(param);\n    bool _1094 = _659_fa_ambient.w > 4.5f;\n    int param_1 = _1090;\n    float4 _1098 = fa_light_texel(param_1);\n    int param_2 = _1090 + 1;\n    float4 _1103 = fa_light_texel(param_2);\n    float _1106 = _1103.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1117 = _1094 && (_1106 > 2.5f);\n    fa_light_is_area = _1117;\n    bool _1119 = _1106 < 0.5f;\n    float3 l;\n    if (_1119)\n    {\n        l = normalize(_1098.xyz);\n        if (_1094)\n        {\n            int param_3 = _1090 + 6;\n            float4 _1134 = fa_light_texel(param_3);\n            float _1136 = _1134.z;\n            if (_1136 > 0.5f)\n            {\n                int param_4 = _1090 + 4;\n                float4 _1144 = fa_light_texel(param_4);\n                int param_5 = _1090 + 5;\n                float4 _1149 = fa_light_texel(param_5);\n                bool _1170 = _1136 < 1.5f;\n                bool _1177;\n                if (!_1170)\n                {\n                    _1177 = _1136 > 2.5f;\n                }\n                else\n                {\n                    _1177 = _1170;\n                }\n                if (_1177)\n                {\n                    float2 param_6 = _1134.xy;\n                    float2 param_7 = frac(float2(dot(world_pos, _1144.xyz) * _1144.w, (-dot(world_pos, _1149.xyz)) * _1149.w) + 0.5f.xx);\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1136 > 1.5f)\n                {\n                    int param_8 = _1090 + 7;\n                    int param_9 = _1090 + 2;\n                    float4 param_10 = fa_light_texel(param_8);\n                    float2 param_11 = float2(_1134.w, fa_light_texel(param_9).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1217 = _1098.xyz;\n        float3 _1219 = _1217 - world_pos;\n        float3 to_light = _1219;\n        float _1222 = length(_1219);\n        float reach = _1222;\n        bool front = true;\n        if (_1117)\n        {\n            int param_14 = _1090 + 7;\n            reach = max(_1222 - fa_light_texel(param_14).w, 0.0f);\n            int param_15 = _1090 + 4;\n            float4 _1244 = fa_light_texel(param_15);\n            int param_16 = _1090 + 5;\n            float4 _1249 = fa_light_texel(param_16);\n            int param_17 = _1090 + 6;\n            float4 _1254 = fa_light_texel(param_17);\n            float _1255 = _1254.w;\n            int param_18 = _1090 + 2;\n            float3 _1262 = normalize(fa_light_texel(param_18).xyz);\n            bool _1264 = _1255 > 1.5f;\n            bool _1272;\n            if (!_1264)\n            {\n                _1272 = dot(_1262, to_light) < 0.0f;\n            }\n            else\n            {\n                _1272 = _1264;\n            }\n            front = _1272;\n            float3 r = 0.0f.xxx;\n            float3 _1281 = _659_fa_camera_pos.xyz - world_pos;\n            bool _1285 = dot(n, n) > 0.5f;\n            bool _1293;\n            if (_1285)\n            {\n                _1293 = dot(_1281, _1281) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1293 = _1285;\n            }\n            if (_1293)\n            {\n                r = reflect(-normalize(_1281), normalize(n));\n            }\n            float3 param_19 = _1217;\n            float3 param_20 = _1262;\n            float3 param_21 = _1244.xyz;\n            float3 param_22 = _1249.xyz;\n            float param_23 = _1244.w;\n            float param_24 = _1249.w;\n            float param_25 = _1255;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1329 = length(to_light);\n        dist = _1329;\n        l = to_light / max(_1329, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1343 = reach / max(_1098.w, 0.001000000047497451305389404296875f);\n        float _1349 = clamp(1.0f - (_1343 * _1343), 0.0f, 1.0f);\n        float _1351;\n        if (front)\n        {\n            _1351 = _1349 * _1349;\n        }\n        else\n        {\n            _1351 = 0.0f;\n        }\n        atten = _1351;\n        bool _1362 = _1106 < 2.5f;\n        if ((_1106 > 1.5f) && _1362)\n        {\n            int param_28 = _1090 + 2;\n            float4 _1370 = fa_light_texel(param_28);\n            float _1380 = _1370.w;\n            int param_29 = _1090 + 3;\n            float4 _1385 = fa_light_texel(param_29);\n            float _1386 = _1385.x;\n            float cos_inner = _1386;\n            if (_1386 > 1.5f)\n            {\n                cos_inner = lerp(_1380, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1380, cos_inner, dot(-l, normalize(_1370.xyz)));\n        }\n        if (_1094 && (_1106 < 1.5f))\n        {\n            int param_30 = _1090 + 6;\n            float4 _1410 = fa_light_texel(param_30);\n            if (_1410.z > 0.5f)\n            {\n                float3 _1418 = -to_light;\n                int param_31 = _1090 + 4;\n                int param_32 = _1090 + 5;\n                float3 _1432 = fa_light_texel(param_31).xyz;\n                float3 _1436 = fa_light_texel(param_32).xyz;\n                float3 _1445 = float3(dot(_1418, _1432), dot(_1418, _1436), dot(_1418, cross(_1432, _1436)));\n                float3 param_33 = _1445;\n                int _1449 = fa_cube_face(param_33);\n                int param_34 = _1449;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _1476 = float2(dot(_1445, cross(param_35, param_36)), dot(_1445, param_36)) / max(dot(_1445, param_35), 9.9999997473787516355514526367188e-05f).xx;\n                int _1480 = _1449 / 3;\n                float2 param_37 = _1410.xy + (float2(float(_1449 - (_1480 * 3)), float(_1480)) * 256.0f);\n                float2 param_38 = float2(0.5f + (0.5f * _1476.x), 0.5f - (0.5f * _1476.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1090 + 7;\n            float4 _1510 = fa_light_texel(param_39);\n            if (_1510.z > 0.5f)\n            {\n                int param_40 = _1090 + 2;\n                int param_41 = _1090 + 4;\n                int param_42 = _1090 + 5;\n                float2 param_43 = _1510.xy;\n                float3 param_44 = -l;\n                float3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                float3 param_46 = fa_light_texel(param_41).xyz;\n                float3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1094 && _1362)\n            {\n                int param_48 = _1090 + 6;\n                float4 _1557 = fa_light_texel(param_48);\n                int param_49 = _1090 + 7;\n                float4 _1562 = fa_light_texel(param_49);\n                bool _1565 = _1557.z > 0.5f;\n                bool _1572;\n                if (!_1565)\n                {\n                    _1572 = _1562.z > 0.5f;\n                }\n                else\n                {\n                    _1572 = _1565;\n                }\n                if (_1572)\n                {\n                    int param_50 = _1090 + 2;\n                    float4 _1579 = fa_light_texel(param_50);\n                    float3 _1583 = normalize(_1579.xyz);\n                    int param_51 = _1090 + 4;\n                    float4 _1588 = fa_light_texel(param_51);\n                    int param_52 = _1090 + 5;\n                    float4 _1593 = fa_light_texel(param_52);\n                    if (_1565)\n                    {\n                        float3 _1601 = -to_light;\n                        float _1608 = _1579.w;\n                        float _1624 = 0.5f / max(dot(_1601, _1583) * (sqrt(max(1.0f - (_1608 * _1608), 0.0f)) / max(_1608, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_53 = _1557.xy;\n                        float2 param_54 = float2(0.5f + (dot(_1601, _1588.xyz) * _1624), 0.5f - (dot(_1601, _1593.xyz) * _1624));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1562.z > 0.5f)\n                    {\n                        float2 param_55 = _1562.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _1583;\n                        float3 param_58 = _1588.xyz;\n                        float3 param_59 = _1593.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    float3 _4480 = _1103.xyz * atten;\n    if (_1094)\n    {\n        _4480 *= fa_light_tint;\n    }\n    int _1693;\n    if (_1119)\n    {\n        _1693 = 0;\n    }\n    else\n    {\n        _1693 = ((_1106 > 1.5f) && (_1106 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _4491 = { l, _4480, atten, 1.0f, dist, _1693 };\n    return _4491;\n}\n\nbool fa_light_reaches(int li)\n{\n    if (_659_fa_gi_px.y < 0.5f)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5f) & (int(_659_fa_gi_px.y + 0.5f) - 1)) != 0;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _1759;\n    if (i == 0)\n    {\n        _1759 = _1771_fa_shadow_split.x;\n    }\n    else\n    {\n        float _1777;\n        if (i == 1)\n        {\n            _1777 = _1771_fa_shadow_split.y;\n        }\n        else\n        {\n            float _1785;\n            if (i == 2)\n            {\n                _1785 = _1771_fa_shadow_split.z;\n            }\n            else\n            {\n                _1785 = _1771_fa_shadow_split.w;\n            }\n            _1777 = _1785;\n        }\n        _1759 = _1777;\n    }\n    return _1759;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_1771_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2231 = fa_vsm_texel(param);\n    int _2234 = entry & 3;\n    float _2237;\n    if (_2234 == 0)\n    {\n        _2237 = _2231.x;\n    }\n    else\n    {\n        float _2245;\n        if (_2234 == 1)\n        {\n            _2245 = _2231.y;\n        }\n        else\n        {\n            float _2253;\n            if (_2234 == 2)\n            {\n                _2253 = _2231.z;\n            }\n            else\n            {\n                _2253 = _2231.w;\n            }\n            _2245 = _2253;\n        }\n        _2237 = _2245;\n    }\n    return _2237;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2280 = 0.125f * exp2(float(level));\n    float _2286 = exp2(float(got - level));\n    float _2309 = _2280 * _2286;\n    return float4(_1771_fa_vsm_win[got].xy + (floor((page + floor(((_1771_fa_vsm_win[level].xy - _1771_fa_vsm_win[got].xy) / _2280.xx) + 0.5f.xx)) / _2286.xx) * _2309), _2309, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2328 = 0.125f * exp2(float(level));\n    float2 _2337 = floor((at - _1771_fa_vsm_win[level].xy) / _2328.xx);\n    float _2339 = _2337.x;\n    bool _2340 = _2339 < 0.0f;\n    bool _2347;\n    if (!_2340)\n    {\n        _2347 = _2337.y < 0.0f;\n    }\n    else\n    {\n        _2347 = _2340;\n    }\n    bool _2354;\n    if (!_2347)\n    {\n        _2354 = _2339 >= 64.0f;\n    }\n    else\n    {\n        _2354 = _2347;\n    }\n    bool _2361;\n    if (!_2354)\n    {\n        _2361 = _2337.y >= 64.0f;\n    }\n    else\n    {\n        _2361 = _2354;\n    }\n    if (_2361)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2377 = (int2(_1771_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2337)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2377.y * 64) + _2377.x;\n    float _2389 = fa_vsm_entry(param, param_1);\n    if (_2389 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2403 = (int(_2389 + 0.5f) >> 14) & 15;\n    if (_2403 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2403;\n        float2 param_4 = _2337;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2389);\n    }\n    return float4(_1771_fa_vsm_win[level].xy + (_2337 * _2328), _2328, _2389);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2440 = int(found.w + 0.5f);\n    int _2448 = (_2440 & 16383) - 1;\n    int _2454 = int(_1771_fa_vsm_az.w + 0.5f);\n    float _2458 = found.z * 0.0078125f;\n    float _2463;\n    if (_1771_fa_shadow_bias.y > 0.0f)\n    {\n        _2463 = _1771_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2463 = found.z * 0.01171875f;\n    }\n    float _2476 = _2463 * b.z;\n    int _2502 = _2448 / _2454;\n    float2 _2513 = float2(float(_2448 - (_2502 * _2454)), float(_2502)) * 136.0f;\n    uv = ((_2513 + 4.0f.xx) + clamp((((a.xy + (a.zw * _2476)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1771_fa_vsm_atlas.xy;\n    rect = float4((_2513 + 0.5f.xx) / _1771_fa_vsm_atlas.xy, (_2513 + 135.5f.xx) / _1771_fa_vsm_atlas.xy);\n    float _2547 = max(_1771_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _2552;\n    if (_1771_fa_shadow_bias.x > 0.0f)\n    {\n        _2552 = _1771_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2552 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _2476)) - _1771_fa_vsm_ax.w) * _1771_fa_vsm_ay.w, 0.0f, 1.0f) - ((_2552 * (1.0f + (0.5f * b.w))) / _2547), _2458, _2547, ((_2458 * min(b.w, 3.0f)) * 0.5f) / _2547);\n    fa_vsm_fresh = float(_2440 >> 18);\n    return (_2440 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2078 = max(_1771_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2083 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2089 = sqrt(1.0f - (_2083 * _2083));\n    float _2097 = min(_2089 / max(_2083, 0.20000000298023223876953125f), 4.0f);\n    float _2102;\n    if (_1771_fa_shadow_bias.y > 0.0f)\n    {\n        _2102 = _1771_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2102 = 1.5f * _1771_fa_shadow_info[ci].x;\n    }\n    float4 _2127 = mul(float4(world + (n * (_2102 * _2089)), 1.0f), _1771_fa_shadow_mat[ci]);\n    rect = _1771_fa_shadow_rect[ci];\n    uv = _2127.xy;\n    z = 0.0f.xxxx;\n    float _2135 = _2127.x;\n    bool _2138 = _2135 < rect.x;\n    bool _2147;\n    if (!_2138)\n    {\n        _2147 = _2135 > rect.z;\n    }\n    else\n    {\n        _2147 = _2138;\n    }\n    bool _2156;\n    if (!_2147)\n    {\n        _2156 = _2127.y < rect.y;\n    }\n    else\n    {\n        _2156 = _2147;\n    }\n    bool _2165;\n    if (!_2156)\n    {\n        _2165 = _2127.y > rect.w;\n    }\n    else\n    {\n        _2165 = _2156;\n    }\n    bool _2172;\n    if (!_2165)\n    {\n        _2172 = _2127.z > 1.0f;\n    }\n    else\n    {\n        _2172 = _2165;\n    }\n    if (_2172)\n    {\n        return false;\n    }\n    float _2181;\n    if (_1771_fa_shadow_bias.x > 0.0f)\n    {\n        _2181 = _1771_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2181 = 1.5f * _1771_fa_shadow_info[ci].x;\n    }\n    z = float4(_2127.z - ((_2181 * (1.0f + (0.5f * _2097))) / _2078), _1771_fa_shadow_info[ci].x, _2078, ((_1771_fa_shadow_info[ci].x * min(_2097, 3.0f)) * 0.5f) / _2078);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_full_shadow_tex.SampleLevel(fa_full_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _1818 = fa_shadow_depth(param, param_1);\n    float _1822;\n    if (conv.x < 0.5f)\n    {\n        _1822 = _1818;\n    }\n    else\n    {\n        _1822 = (conv.y * conv.z) / (conv.z - (_1818 * (conv.z - conv.y)));\n    }\n    return _1822;\n}\n\nfloat fa_shadow_noise()\n{\n    float _1720;\n    if (gl_FragCoord.x >= _659_fa_stereo_px.x)\n    {\n        _1720 = _659_fa_stereo_px.x;\n    }\n    else\n    {\n        _1720 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_1720, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _1868 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _1874 = float2(cos(_1868), sin(_1868));\n    float2 dir = _1874;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _1883;\n        if (k < 0.0f)\n        {\n            _1883 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _1883 = k;\n        }\n        float _1907 = clamp((_1883 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _1926 = sqrt((float(i) + 0.5f) * 0.0625f) * _1907;\n            float2 param_3 = uv + (dir * (_1771_fa_shadow_bias.zw * _1926));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _1940 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_1940 < (zr - (_1926 * plane)))\n            {\n                sum += _1940;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _1968 = sum / cnt;\n        float _1978;\n        if (k < 0.0f)\n        {\n            _1978 = (-k) / max(_1968, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _1978 = k;\n        }\n        fa_shadow_want = ((max(zr - _1968, 0.0f) * unit) * _1978) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _1874;\n    }\n    float lit = 0.0f;\n    int _2013 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2013; i_1++)\n    {\n        float _2032 = sqrt((float(i_1) + 0.5f) / float(_2013)) * radius;\n        float2 param_7 = uv + (dir * (_1771_fa_shadow_bias.zw * _2032));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2032 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2013);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_659_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3537 = int(_1771_fa_shadow_cfg.x + 0.5f);\n    if (_3537 < 1)\n    {\n        return 1.0f;\n    }\n    bool _3546 = _1771_fa_shadow_lcfg.y > 0.5f;\n    float _3556 = dot(world - _1771_fa_shadow_eye.xyz, _1771_fa_shadow_fwd.xyz);\n    float _3559;\n    if (_3546)\n    {\n        _3559 = _1771_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3537 - 1;\n        _3559 = fa_shadow_split_at(param);\n    }\n    if (_3556 > _3559)\n    {\n        return 1.0f;\n    }\n    int _3581 = int(_1771_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3546)\n    {\n        int _3598 = int(_1771_fa_vsm_sel.w + 0.5f);\n        float _3613 = log2(max(((_1771_fa_vsm_sel.x * _3556) + _1771_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _1771_fa_vsm_sel.z;\n        int _3618 = clamp(int(floor(_3613)), 0, _3598);\n        own = _3618;\n        if (((_1771_fa_shadow_cfg.y > 0.0f) && (_3613 > 0.0f)) && (_3618 < _3598))\n        {\n            t = clamp((frac(_3613) - (1.0f - _1771_fa_shadow_cfg.y)) / _1771_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _3643 = (_3581 == 2) && (own < _3598);\n        wide = _3643;\n        int _3645;\n        if (_3643)\n        {\n            _3645 = min((own + 2), _3598);\n        }\n        else\n        {\n            _3645 = own;\n        }\n        m = _3645;\n        end = _3598 + 1;\n        tries = _3598 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _3661 = _3537 > 1;\n        bool _3668;\n        if (_3661)\n        {\n            _3668 = _3556 > _1771_fa_shadow_split.x;\n        }\n        else\n        {\n            _3668 = _3661;\n        }\n        if (_3668)\n        {\n            m = 1;\n        }\n        bool _3672 = _3537 > 2;\n        bool _3679;\n        if (_3672)\n        {\n            _3679 = _3556 > _1771_fa_shadow_split.y;\n        }\n        else\n        {\n            _3679 = _3672;\n        }\n        if (_3679)\n        {\n            m = 2;\n        }\n        bool _3683 = _3537 > 3;\n        bool _3690;\n        if (_3683)\n        {\n            _3690 = _3556 > _1771_fa_shadow_split.z;\n        }\n        else\n        {\n            _3690 = _3683;\n        }\n        if (_3690)\n        {\n            m = 3;\n        }\n        int _3694 = min(_3537, 4);\n        end = _3694;\n        tries = _3694;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_3546)\n    {\n        pa = float4(dot(world, _1771_fa_vsm_ax.xyz), dot(world, _1771_fa_vsm_ay.xyz), dot(n, _1771_fa_vsm_ax.xyz), dot(n, _1771_fa_vsm_ay.xyz));\n        float _3730 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _3736 = sqrt(1.0f - (_3730 * _3730));\n        pb = float4(dot(world, _1771_fa_vsm_az.xyz), dot(n, _1771_fa_vsm_az.xyz), _3736, min(_3736 / max(_3730, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _3829;\n    int _3900;\n    float _3928;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_3546)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3783 = fa_vsm_page_at(param_1, param_2);\n            float _3785 = _3783.w;\n            bool _3786 = _3785 >= 0.0f;\n            has = _3786;\n            none = (_3785 > (-1.5f)) && (!_3786);\n            if (_3786)\n            {\n                float4 param_3 = _3783;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3806 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3806;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3822 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3822;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _3829 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _3829 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _3581;\n            float param_25 = _1771_fa_shadow_cfg.w;\n            float param_26 = _3829;\n            float _3871 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _3871;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _3900 = end;\n            }\n            else\n            {\n                _3900 = m + 1;\n            }\n            m = _3900;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3546)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_1771_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _3928 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _3928 = _1771_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _3947 = _1771_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _3928, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_3556 - (fa_shadow_split_at(param_29) - _3947)) / _3947, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_3546)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_3546)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _3996 = max(_1771_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _1771_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_3556 - (_1771_fa_shadow_split.x - _3996)) / _3996, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4017;\n        if ((found + 1) < _3537)\n        {\n            _4017 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4017 = 1.0f;\n        }\n        s = lerp(s, _4017, t);\n    }\n    return s;\n}\n\nfloat fa_shadow(float4 coord, float3 n, float3 l)\n{\n    float3 param = coord.xyz / coord.w.xxx;\n    float3 param_1 = n;\n    float3 param_2 = l;\n    float _4045 = fa_shadow_sun(param, param_1, param_2);\n    return _4045;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _2611 = int(face.y + 0.5f);\n    int _2622 = 32 >> _2611;\n    int _2625 = 32 >> ((want < _2611) ? _2611 : want);\n    int n = _2625;\n    float2 _2637 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _2649 = int2(clamp(floor(_2637 * float(_2625)), 0.0f.xx, float(_2625 - 1).xx));\n    int2 page = _2649;\n    int _2667 = (((((_2622 * _2622) - (_2625 * _2625)) * 4) / 3) + (_2649.y * _2625)) + _2649.x;\n    int param = int(face.x + 0.5f) + (_2667 >> 2);\n    float4 _2677 = fa_light_texel(param);\n    int _2680 = _2667 & 3;\n    float _2684;\n    if (_2680 == 0)\n    {\n        _2684 = _2677.x;\n    }\n    else\n    {\n        float _2692;\n        if (_2680 == 1)\n        {\n            _2692 = _2677.y;\n        }\n        else\n        {\n            float _2700;\n            if (_2680 == 2)\n            {\n                _2700 = _2677.z;\n            }\n            else\n            {\n                _2700 = _2677.w;\n            }\n            _2692 = _2700;\n        }\n        _2684 = _2692;\n    }\n    if (_2684 < 0.5f)\n    {\n        return -1;\n    }\n    int _2719 = int(_2684 + 0.5f);\n    int _2723 = (_2719 >> 14) & 15;\n    int _2725 = 32 >> _2723;\n    n = _2725;\n    float _2728 = float(_2725);\n    page = int2(clamp(floor(_2637 * _2728), 0.0f.xx, float(_2725 - 1).xx));\n    int _2740 = (_2719 & 16383) - 1;\n    int _2745 = int(_1771_fa_vsm_az.w + 0.5f);\n    float _2756 = ((2.0f * face.z) * q.z) / (_2728 * 128.0f);\n    float _2761;\n    if (biases.y > 0.0f)\n    {\n        _2761 = biases.y;\n    }\n    else\n    {\n        _2761 = 1.5f * _2756;\n    }\n    float3 _2775 = q + (dq * _2761);\n    float _2783 = _2775.z;\n    int _2803 = _2740 / _2745;\n    float2 _2813 = float2(float(_2740 - (_2803 * _2745)), float(_2803)) * 136.0f;\n    uv = ((_2813 + 4.0f.xx) + clamp(((((_2775.xy / ((2.0f * face.z) * max(_2783, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _1771_fa_vsm_atlas.xy;\n    rect = float4((_2813 + 0.5f.xx) / _1771_fa_vsm_atlas.xy, (_2813 + 135.5f.xx) / _1771_fa_vsm_atlas.xy);\n    float _2843;\n    if (biases.x > 0.0f)\n    {\n        _2843 = biases.x;\n    }\n    else\n    {\n        _2843 = 1.5f * _2756;\n    }\n    z = float4(_2783 - (_2843 * (1.0f + (0.5f * biases.z))), _2756, (_2756 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_2719 >> 18);\n    return _2723;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2877 = _659_fa_pbr.z < 0.5f;\n    bool _2884;\n    if (!_2877)\n    {\n        _2884 = _1771_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2884 = _2877;\n    }\n    if (_2884)\n    {\n        return 1.0f;\n    }\n    int param = (int(_1771_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2897 = fa_light_texel(param);\n    float _2898 = _2897.x;\n    if (_2898 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2907 = int(_2898 + 0.5f);\n    int param_1 = _2907;\n    float4 _2911 = fa_light_texel(param_1);\n    int param_2 = _2907 + 1;\n    float4 _2916 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2919 = _2911.y;\n    if (_2919 > 0.0f)\n    {\n        float _2936 = 1.0f - smoothstep(0.75f * _2919, _2919, length(world - _1771_fa_shadow_eye.xyz));\n        fade = _2936;\n        if (_2936 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _2944 = _2911.x;\n    bool _2945 = _2944 > 2.5f;\n    int face = 0;\n    bool _2949 = _2944 > 3.5f;\n    bool _2961;\n    if (!_2949)\n    {\n        bool _2954 = !_2945;\n        bool _2960;\n        if (_2954)\n        {\n            _2960 = _2944 > 1.5f;\n        }\n        else\n        {\n            _2960 = _2954;\n        }\n        _2961 = _2960;\n    }\n    else\n    {\n        _2961 = _2949;\n    }\n    if (_2961)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _2975 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2981 = sqrt(1.0f - (_2975 * _2975));\n    int _2986 = int(_2911.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_2945)\n    {\n        int param_4 = _2907 + 2;\n        float4 _3005 = fa_light_texel(param_4);\n        int param_5 = (_2907 + 3) + face;\n        float4 _3012 = fa_light_texel(param_5);\n        if (_3012.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3023 = world - lpos;\n        float3 axis;\n        if (_2949)\n        {\n            int param_6 = face;\n            float3 param_7 = _3023;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _2981;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _2907 + 4;\n            float3 _3053 = fa_light_texel(param_12).xyz;\n            int param_13 = _2907 + 5;\n            float3 _3059 = fa_light_texel(param_13).xyz;\n            int param_14 = _2907 + 6;\n            float3 _3065 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3023, _3053), dot(_3023, _3059), dot(_3023, _3065));\n            float3 _3085 = float3(dot(n, _3053), dot(n, _3059), dot(n, _3065));\n            axis = _3085;\n            dq = _3085 * _2981;\n        }\n        planes = _3005.xy;\n        bool _3095 = q.z < _3005.x;\n        bool _3104;\n        if (!_3095)\n        {\n            _3104 = q.z > planes.y;\n        }\n        else\n        {\n            _3104 = _3095;\n        }\n        bool _3117;\n        if (!_3104)\n        {\n            _3117 = abs(q.x) > (_3005.w * q.z);\n        }\n        else\n        {\n            _3117 = _3104;\n        }\n        bool _3130;\n        if (!_3117)\n        {\n            _3130 = abs(q.y) > (_3005.w * q.z);\n        }\n        else\n        {\n            _3130 = _3117;\n        }\n        if (_3130)\n        {\n            return 1.0f;\n        }\n        float _3137 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_2916.xy, min(sqrt(1.0f - (_3137 * _3137)) / max(abs(dot(n, _3023)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3012.xy, _3005.w, 0.0f);\n        int _3211 = clamp(int(floor(log2(max(max((_1771_fa_vsm_sel.x * dot(world - _1771_fa_shadow_eye.xyz, _1771_fa_shadow_fwd.xyz)) + _1771_fa_vsm_sel.y, 0.0f) / max(_3005.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _2916.z)), int(_3012.z + 0.5f), 5);\n        own = _3211;\n        bool _3216 = (_2986 == 2) && (_3211 < 5);\n        wide = _3216;\n        tries = _3216 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3225 = (_2907 + 2) + (face * 6);\n        int param_15 = _3225;\n        int param_16 = _3225 + 1;\n        int param_17 = _3225 + 3;\n        float4 _3239 = fa_light_texel(param_17);\n        int param_18 = _3225 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3225 + 5;\n        float4 _3248 = fa_light_texel(param_19);\n        float _3260 = _3248.x * max(dot(_3239, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3277 = clamp(dot(n, _3239.xyz), -1.0f, 1.0f);\n        float _3296 = min(sqrt(1.0f - (_3277 * _3277)) / max(abs(dot(n, world - lpos)) / max(dot(_3239, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3299 = _2916.y;\n        float _3301;\n        if (_3299 > 0.0f)\n        {\n            _3301 = _3299;\n        }\n        else\n        {\n            _3301 = 1.5f * _3260;\n        }\n        float4 _3321 = float4(world + (n * (_3301 * _2981)), 1.0f);\n        float _3325 = dot(_3239, _3321);\n        if (_3325 < _3248.y)\n        {\n            return 1.0f;\n        }\n        float2 _3342 = float2(dot(fa_light_texel(param_15), _3321), dot(fa_light_texel(param_16), _3321)) / _3325.xx;\n        uv = _3342;\n        bool _3347 = _3342.x < rect.x;\n        bool _3356;\n        if (!_3347)\n        {\n            _3356 = uv.x > rect.z;\n        }\n        else\n        {\n            _3356 = _3347;\n        }\n        bool _3365;\n        if (!_3356)\n        {\n            _3365 = uv.y < rect.y;\n        }\n        else\n        {\n            _3365 = _3356;\n        }\n        bool _3374;\n        if (!_3365)\n        {\n            _3374 = uv.y > rect.w;\n        }\n        else\n        {\n            _3374 = _3365;\n        }\n        if (_3374)\n        {\n            return 1.0f;\n        }\n        float _3380 = _2916.x;\n        float _3382;\n        if (_3380 > 0.0f)\n        {\n            _3382 = _3380;\n        }\n        else\n        {\n            _3382 = 1.5f * _3260;\n        }\n        z = float4(_3325 - (_3382 * (1.0f + (0.5f * _3296))), _3260, (_3260 * min(_3296, 3.0f)) * 0.5f, 0.0f);\n        planes = _3248.yz;\n    }\n    float s = -1.0f;\n    int _3422;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _3454;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_2945)\n        {\n            if (wide)\n            {\n                _3422 = min((own + 2), 5);\n            }\n            else\n            {\n                _3422 = own;\n            }\n            int param_20 = _3422;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3443 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3443;\n            if (_3443 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3454 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _3454 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _2986;\n        float param_37 = _2911.w;\n        float param_38 = _3454;\n        float _3497 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_3497 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _3497;\n        if (_2945)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _3517;\n    if (s < 0.0f)\n    {\n        _3517 = 1.0f;\n    }\n    else\n    {\n        _3517 = lerp(1.0f, s, fade);\n    }\n    return _3517;\n}\n\nLightSample fa_light(int li, float3 world_pos, float3 gn, float4 coord)\n{\n    int param = li;\n    float3 param_1 = world_pos;\n    float3 param_2 = gn;\n    LightSample _4061 = fa_light_sample_n(param, param_1, param_2);\n    float3 _4493 = _4061.color;\n    float _4494 = _4061.attenuation;\n    float _4495 = _4061.shadow;\n    int param_3 = li;\n    if (!fa_light_reaches(param_3))\n    {\n        _4493 = 0.0f.xxx;\n        _4494 = 0.0f;\n        LightSample _4510 = { _4061.direction, 0.0f.xxx, 0.0f, _4495, _4061._distance, _4061.type };\n        return _4510;\n    }\n    if ((_4061.type == 0) && (li == 0))\n    {\n        float4 param_4 = coord;\n        float3 param_5 = gn;\n        float3 param_6 = _4061.direction;\n        float _4087 = fa_shadow(param_4, param_5, param_6);\n        _4495 = _4087;\n        _4493 *= _4087;\n    }\n    else\n    {\n        bool _4098 = _4061.type != 0;\n        bool _4104;\n        if (_4098)\n        {\n            _4104 = _4494 > 0.0f;\n        }\n        else\n        {\n            _4104 = _4098;\n        }\n        if (_4104)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _4061.direction;\n            float _4123 = fa_shadow_local(param_9, param_10, param_11, param_12, param_13);\n            _4495 = _4123;\n            _4493 *= _4123;\n        }\n    }\n    LightSample _4517 = { _4061.direction, _4493, _4494, _4495, _4061._distance, _4061.type };\n    return _4517;\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _239 = int(g0.w);\n    float2 _254 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _259 = int2(_254);\n    int2 _270 = min((_259 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _275 = _254 - float2(_259);\n    int2 _301 = int2((k - ((k / _239) * _239)) * int(g0.x), ((k / _239) * int(g0.y)) + int(g1.w));\n    float4 _333 = _275.x.xxxx;\n    return lerp(lerp(fa_full_screen_tex.Load(int3(_301 + _259, 0)), fa_full_screen_tex.Load(int3(_301 + int2(_270.x, _259.y), 0)), _333), lerp(fa_full_screen_tex.Load(int3(_301 + int2(_259.x, _270.y), 0)), fa_full_screen_tex.Load(int3(_301 + _270, 0)), _333), _275.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _379 = clamp(r, 0.0f, g1.y);\n    float _384;\n    if (_379 < g1.x)\n    {\n        _384 = _379 / g1.x;\n    }\n    else\n    {\n        _384 = 1.0f + (((g0.z - 1.0f) * log(_379 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _409 = g0.z - 1.0f;\n    int _411 = int(clamp(floor(_384), 0.0f, _409));\n    float _415;\n    if (_411 == 0)\n    {\n        _415 = 0.0f;\n    }\n    else\n    {\n        _415 = g1.x * exp((g1.z * float(_411 - 1)) / _409);\n    }\n    float _453 = clamp((_379 - _415) / max((g1.x * exp((g1.z * float(_411)) / _409)) - _415, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_411 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _411 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _411;\n    float2 param_7 = s;\n    float4 _479 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _482 = _479.w;\n    float _486 = max(_482 - lo.w, 0.0f);\n    float _490;\n    if (_486 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _494 = -_486;\n        _490 = (1.0f - exp(_494 * _453)) / (1.0f - exp(_494));\n    }\n    else\n    {\n        _490 = _453;\n    }\n    return float4(lerp(lo.xyz, _479.xyz, _490.xxx), exp(-lerp(lo.w, _482, _453)));\n}\n\nfloat3 fa_apply_fog(inout float3 result, float3 world_pos)\n{\n    bool _4136 = _659_fa_fog.w > 0.0f;\n    bool _4143;\n    if (!_4136)\n    {\n        _4143 = _659_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _4143 = _4136;\n    }\n    if (_4143)\n    {\n        float3 _4151 = world_pos - _659_fa_camera_pos.xyz;\n        float _4157 = dot(_4151, _659_fa_fog_c.xyz);\n        bool _4161 = _659_fa_fog_c.w > 0.5f;\n        float _4162;\n        if (_4161)\n        {\n            _4162 = _4157;\n        }\n        else\n        {\n            _4162 = length(_4151);\n        }\n        float _4174 = _4162 - _659_fa_fog_b.x;\n        if (_4174 > 0.0f)\n        {\n            float _4183 = _659_fa_fog.w * _4174;\n            float tau = _4183 * _4183;\n            if (_659_fa_fog_b.y > 0.0f)\n            {\n                float _4199;\n                if (_4161)\n                {\n                    _4199 = world_pos.y - (_659_fa_fog_c.y * _4157);\n                }\n                else\n                {\n                    _4199 = _659_fa_camera_pos.y;\n                }\n                float _4220 = lerp(_4199, world_pos.y, clamp(_659_fa_fog_b.x / _4162, 0.0f, 1.0f));\n                float _4224 = world_pos.y - _4220;\n                float _4229 = _4220 - _659_fa_fog_b.z;\n                float _4234 = world_pos.y - _659_fa_fog_b.z;\n                bool _4237 = _4229 <= 0.0f;\n                bool _4238 = !_4237;\n                bool _4244;\n                if (_4238)\n                {\n                    _4244 = _659_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4244 = _4237;\n                }\n                float _4245;\n                if (_4244)\n                {\n                    _4245 = _659_fa_fog_b.y;\n                }\n                else\n                {\n                    _4245 = _659_fa_fog_b.y * exp(-min(_659_fa_fog_b.w * _4229, 80.0f));\n                }\n                bool _4272;\n                if (_4238)\n                {\n                    _4272 = _659_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4272 = _4237;\n                }\n                float _4273;\n                if (_4272)\n                {\n                    _4273 = _659_fa_fog_b.y * _4229;\n                }\n                else\n                {\n                    _4273 = (_659_fa_fog_b.y * (1.0f - exp(-min(_659_fa_fog_b.w * _4229, 80.0f)))) / _659_fa_fog_b.w;\n                }\n                bool _4298 = _4234 <= 0.0f;\n                bool _4305;\n                if (!_4298)\n                {\n                    _4305 = _659_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _4305 = _4298;\n                }\n                float _4306;\n                if (_4305)\n                {\n                    _4306 = _659_fa_fog_b.y * _4234;\n                }\n                else\n                {\n                    _4306 = (_659_fa_fog_b.y * (1.0f - exp(-min(_659_fa_fog_b.w * _4234, 80.0f)))) / _659_fa_fog_b.w;\n                }\n                float _4333;\n                if (abs(_4224) < 0.001000000047497451305389404296875f)\n                {\n                    _4333 = _4245;\n                }\n                else\n                {\n                    _4333 = (_4306 - _4273) / _4224;\n                }\n                tau += (_4174 * max(_4333, 0.0f));\n            }\n            result = lerp(result, _659_fa_fog.xyz, clamp(1.0f - exp(-clamp(tau, 0.0f, 80.0f)), 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_659_fa_fg0.x > 0.0f)\n    {\n        float4 param = _659_fa_fg0;\n        float4 param_1 = _659_fa_fg1;\n        float2 param_2 = (gl_FragCoord.xy - _659_fa_fg_rect.xy) * _659_fa_fg_rect.zw;\n        float param_3 = length(world_pos - _659_fa_camera_pos.xyz);\n        float4 _4397 = fa_fog_read(param, param_1, param_2, param_3);\n        result = (result * _4397.w) + _4397.xyz;\n    }\n    return result;\n}\n\nvoid fa_user_main()\n{\n    float3 _4412 = normalize(v_normal);\n    float3 lit = _659_fa_ambient.xyz * _4419_base.xyz;\n    for (int i = 0; i < fa_light_count(); i++)\n    {\n        int param = i;\n        float3 param_1 = v_pos;\n        float3 param_2 = _4412;\n        float4 param_3 = v_shadow;\n        LightSample _4444 = fa_light(param, param_1, param_2, param_3);\n        lit += ((_4419_base.xyz * _4444.color) * max(dot(_4412, _4444.direction), 0.0f));\n    }\n    float3 param_4 = lit;\n    float3 param_5 = v_pos;\n    float3 _4467 = fa_apply_fog(param_4, param_5);\n    fa_frag_color = float4(_4467, 1.0f);\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_inst_load();\n    fa_user_main();\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    v_normal = stage_input.v_normal;\n    v_pos = stage_input.v_pos;\n    v_shadow = stage_input.v_shadow;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1771",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_4419",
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
              "slot": 28,
              "stage": "fragment",
              "name": "fa_full_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 3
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
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_full_screen_tex_fa_full_shadow_smp",
            "view_name": "fa_full_screen_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 28,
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_1771",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_4419",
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
              "slot": 28,
              "stage": "fragment",
              "name": "fa_full_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 3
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
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_full_screen_tex_fa_full_shadow_smp",
            "view_name": "fa_full_screen_tex",
            "sampler_name": "fa_full_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          }
        ]
      },
      "fsFrom": "mesh"
    }
  }
}
