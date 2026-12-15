{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "1dbad4e820db6524126c578bd9cbe142b867dd5035582af2455d70aa941db19e",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "buffers": [
    {
      "name": "extra",
      "binding": 0,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    },
    {
      "name": "points",
      "binding": 1,
      "stride": 32,
      "access": "read",
      "fields": [
        {
          "name": "pos",
          "type": "vec4",
          "offset": 0
        },
        {
          "name": "tint",
          "type": "vec4",
          "offset": 16
        }
      ]
    }
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57)\n{\n    float3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * _57.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _143 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _157;\n    if (!_143)\n    {\n        _157 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _157 = _143;\n    }\n    if (_157)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _57)\n{\n    bool _66 = _57.fa_retro.x > 0.0;\n    bool _74;\n    if (_66)\n    {\n        _74 = p.w > 0.0;\n    }\n    else\n    {\n        _74 = _66;\n    }\n    if (_74)\n    {\n        float2 _88 = float2(_57.fa_retro.x * _57.fa_retro.y, _57.fa_retro.x) * 0.5;\n        float4 _89 = p;\n        float _92 = p.w;\n        float _103 = p.w;\n        float2 _104 = (floor(((_89.xy / float2(_92)) * _88) + float2(0.5)) / _88) * _103;\n        p.x = _104.x;\n        p.y = _104.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _57)\n{\n    float2 _116;\n    if (_57.fa_retro.z > 0.5)\n    {\n        _116 = uv * p.w;\n    }\n    else\n    {\n        _116 = uv;\n    }\n    return _116;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _289 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57);\n    float2 _385 = _289.uv;\n    VertexData param_6 = _289;\n    vertex0(param_6, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _385 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _57.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _322 = fa_retro_snap(param_7, _57);\n    float2 param_8 = _385;\n    float4 param_9 = _322;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _57);\n    gl_Position = _322;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _57 [[buffer(0)]], constant fa_inst_base& _340 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _340.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57, fa_vs_points, gl_InstanceIndex, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nconstant spvUnsafeArray<float, 63> _4960 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _688, thread float4& gl_FragCoord)\n{\n    float2 _8108;\n    if (_688.fa_retro_b.z > 0.5)\n    {\n        _8108 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8108 = uv;\n    }\n    return _8108;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1626 = _688.fa_cl_info.x < 0.0;\n    bool _1633;\n    if (!_1626)\n    {\n        _1633 = _688.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1633 = _1626;\n    }\n    bool _1641;\n    if (!_1633)\n    {\n        _1641 = _688.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1641 = _1633;\n    }\n    bool _1648;\n    if (!_1641)\n    {\n        _1648 = _688.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1648 = _1641;\n    }\n    bool _1655;\n    if (!_1648)\n    {\n        _1655 = _688.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1655 = _1648;\n    }\n    if (_1655)\n    {\n        return float4(0.0);\n    }\n    float4 _1665 = float4(world_pos, 1.0);\n    float _1671 = dot(_688.fa_cl_vpw, _1665);\n    if (!(_1671 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1693 = float2(dot(_688.fa_cl_vpx, _1665), dot(_688.fa_cl_vpy, _1665)) / float2(_1671);\n    int _1697 = int(_688.fa_cl_grid.x);\n    int _1701 = int(_688.fa_cl_grid.y);\n    int param = (int(_688.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_688.fa_cl_fwd.xyz, world_pos) + _688.fa_cl_fwd.w, _688.fa_cl_grid.w) / _688.fa_cl_grid.w) * _688.fa_cl_grid.z)), 0, int(_688.fa_cl_info.y) - 1) * _1701) + clamp(int(floor(((_1693.y * 0.5) + 0.5) * _688.fa_cl_grid.y)), 0, _1701 - 1)) * _1697)) + clamp(int(floor(((_1693.x * 0.5) + 0.5) * _688.fa_cl_grid.x)), 0, _1697 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1777 = fa_cluster_texel(param, _688, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1777.x), int(_1777.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6889 = dot(_688.fa_ct_fwd.xyz, world_pos) + _688.fa_ct_fwd.w;\n    float _6892 = fwidth(_6889);\n    bool _6895 = _688.fa_ct_b.y > 0.5;\n    bool _6902;\n    if (!_6895)\n    {\n        _6902 = _688.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6902 = _6895;\n    }\n    if (_6902)\n    {\n        fa_rt_slope = fast::min(1.5 * _6892, 0.100000001490116119384765625 * _6889);\n    }\n    fa_cl_ndir = int(_688.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6918 = fa_cluster_lookup(param, _688, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6918.x;\n    fa_cl_local = _6918.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8092 = fa_linear_to_srgb(param);\n        c = _8092;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8100 = fa_srgb_to_linear(param_1);\n            c = _8100;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _571;\n    if (bool(i.front_facing))\n    {\n        _571 = i.world_normal;\n    }\n    else\n    {\n        _571 = -i.world_normal;\n    }\n    float3 _595 = fast::normalize(i.world_tangent.xyz - (_571 * dot(_571, i.world_tangent.xyz)));\n    float3 _622 = fast::normalize(((_595 * m.x) + ((cross(_571, _595) * i.world_tangent.w) * m.y)) + (_571 * m.z));\n    float3 _625;\n    if (bool(i.front_facing))\n    {\n        _625 = _622;\n    }\n    else\n    {\n        _625 = -_622;\n    }\n    return _625;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _688, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_688.fa_env_horizon.w));\n    float param = _688.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8240 = fa_tex_fix(param_2, param_3);\n    float4 _11215 = base_t;\n    _11215.x = _8240.x;\n    _11215.y = _8240.y;\n    _11215.z = _8240.z;\n    base_t = _11215;\n    float4 _8254 = (_11215 * _688.fa_base_color) * i.vertex_color;\n    float3 _10942 = i.world_normal;\n    float2 _10965 = float2(0.0);\n    if (_688.fa_maps.z > 0.5)\n    {\n        float param_4 = _688.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_688.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8289 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8289 * 2.0) - float3(1.0);\n        bool _8296 = _688.fa_layers_f.w > 0.5;\n        bool _8303;\n        if (_8296)\n        {\n            _8303 = _688.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8303 = _8296;\n        }\n        if (_8303)\n        {\n            _10965 = m.xy;\n        }\n        else\n        {\n            float3 _8312 = m;\n            float2 _8314 = _8312.xy * _688.fa_maps.x;\n            float3 _11223 = _8312;\n            _11223.x = _8314.x;\n            _11223.y = _8314.y;\n            m = _11223;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11223;\n            _10942 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_688.fa_env_horizon.w));\n    float param_10 = _688.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8344 = fa_tex_fix(param_12, param_13);\n    float4 _11226 = mrt;\n    _11226.x = _8344.x;\n    _11226.y = _8344.y;\n    _11226.z = _8344.z;\n    mrt = _11226;\n    float4 _8374 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_688.fa_env_horizon.w));\n    float param_14 = _688.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8374.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8385 = fa_tex_fix(param_16, param_17);\n    float param_18 = _688.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_688.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8417 = fa_tex_fix(param_20, param_21);\n    float _10947 = _688.fa_layers_a.x;\n    float _10948 = _688.fa_layers_a.y;\n    float _10951 = _688.fa_layers_a.z;\n    float _10950 = _688.fa_layers_b.w;\n    float _10953 = _688.fa_layers_c.x;\n    if (_688.fa_layers_c.z > 0.5)\n    {\n        if (mod(_688.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _10947 *= _8385.y;\n            _10948 *= _8385.z;\n            _10950 *= _8374.w;\n        }\n        if (_688.fa_layers_c.z > 1.5)\n        {\n            _10951 *= mrt.x;\n            _10953 *= mrt.w;\n        }\n    }\n    return Surface{ _8254.xyz, _8254.w, _10942, fast::clamp(_688.fa_pbr.x * _8344.z, 0.0, 1.0), fast::clamp(_688.fa_pbr.y * _8344.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_688.fa_maps.y * (_8385.x - 1.0)), _688.fa_emissive.xyz + (_688.fa_model_emissive.xyz * _8417), _10947, _10948, _688.fa_layers_b.xyz, _10950, _10951, _688.fa_layers_a.w, _10953, _688.fa_layers_c.y, _688.fa_layers_d.xyz, _688.fa_tr_a.x, _688.fa_tr_a.y, _688.fa_tr_b.xyz, _688.fa_tr_a.z, _688.fa_layers_e.x, _688.fa_layers_e.y, _688.fa_layers_e.z, _688.fa_layers_f.xyz, _688.fa_layers_e.w, _10965 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1857 = rect.zw - rect.xy;\n    float2 _1861 = _1857 * atlas;\n    float2 _1865 = ddx * _1861;\n    float2 _1869 = ddy * _1861;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1857)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1865, _1865), dot(_1869, _1869)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1902 = _688.fa_counts.y < 0.5;\n    bool _1909;\n    if (!_1902)\n    {\n        _1909 = _688.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1909 = _1902;\n    }\n    if (_1909)\n    {\n        return;\n    }\n    float3 _1915 = dfdx(world_pos);\n    float3 _1918 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1922 = fa_cluster_texel(param, _688, fa_light_tex, fa_shadow_smp);\n    int _1926 = int(_1922.w);\n    if (_1926 < 1)\n    {\n        return;\n    }\n    int _1936 = int(_688.fa_counts.y + 0.5);\n    int param_1 = _1936;\n    float4 _1940 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1943 = _1940.yz;\n    int _1947 = int(_1940.w);\n    int param_2 = _1936 + 1;\n    float4 _1952 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1953 = _1952.x;\n    int _1959 = int(_688.fa_counts.w + 0.5) - 1;\n    int _1963 = int(_1922.z);\n    float3 _2228;\n    for (int k = 0; k < _1926; k++)\n    {\n        int _1976 = _1963 + k;\n        int param_3 = _1947 + (_1976 >> 2);\n        int _1993 = (_1936 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1976 & 3]) * 7);\n        int param_4 = _1993 + 6;\n        float4 _1998 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1998.w + 0.5) >> _1959) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1993;\n        float4 _2013 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1993 + 1;\n        float4 _2018 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1993 + 2;\n        float4 _2023 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2026 = _2013.xyz;\n        float _2031 = dot(_2026, world_pos) + _2013.w;\n        float3 _2033 = _2018.xyz;\n        float _2038 = dot(_2033, world_pos) + _2018.w;\n        float3 _2040 = _2023.xyz;\n        float _2045 = dot(_2040, world_pos) + _2023.w;\n        bool _2050 = abs(_2031) > 0.5;\n        bool _2058;\n        if (!_2050)\n        {\n            _2058 = abs(_2038) > 0.5;\n        }\n        else\n        {\n            _2058 = _2050;\n        }\n        bool _2066;\n        if (!_2058)\n        {\n            _2066 = abs(_2045) > 0.5;\n        }\n        else\n        {\n            _2066 = _2058;\n        }\n        if (_2066)\n        {\n            continue;\n        }\n        float _2081 = fast::clamp(dot(geo_normal, fast::normalize(_2040)) * _1998.z, 0.0, 1.0);\n        if (_2081 <= 0.0)\n        {\n            continue;\n        }\n        float _2101 = (fast::clamp((0.5 - abs(_2045)) * 10.0, 0.0, 1.0) * _2081) * _1998.x;\n        float2 _2109 = float2(_2031 + 0.5, 0.5 - _2038);\n        float2 _2119 = float2(dot(_2026, _1915), dot(_2033, _1915));\n        float2 _2129 = float2(dot(_2026, _1918), dot(_2033, _1918));\n        int param_8 = _1993 + 5;\n        float4 _2134 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1993 + 3;\n        float4 _2139 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1993 + 4;\n        float4 _2144 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2134.xyz;\n        bool _2154 = _2139.z > _2139.x;\n        if (_2154)\n        {\n            float4 param_11 = _2139;\n            float2 param_12 = _2109;\n            float2 param_13 = _1943;\n            float2 param_14 = _2119;\n            float2 param_15 = _2129;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1953 > 0.5) && (_1953 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2180 = fa_dc_to_linear(param_16);\n                float4 _11042 = tx;\n                _11042.x = _2180.x;\n                _11042.y = _2180.y;\n                _11042.z = _2180.z;\n                tx = _11042;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2101 * tex_a) * _2134.w, 0.0, 1.0)));\n        if (_2144.z > _2144.x)\n        {\n            float4 param_17 = _2144;\n            float2 param_18 = _2109;\n            float2 param_19 = _1943;\n            float2 param_20 = _2119;\n            float2 param_21 = _2129;\n            float4 _2224 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1953 > 1.5)\n            {\n                float3 param_22 = _2224.xyz;\n                float3 _2234 = fa_dc_to_srgb(param_22);\n                _2228 = _2234;\n            }\n            else\n            {\n                _2228 = _2224.xyz;\n            }\n            float3 _2243 = (_2228 * 2.0) - float3(1.0);\n            float2 _2248 = _2243.xy * _1998.y;\n            float3 _2270 = (fast::normalize(_2026) * _2248.x) + (fast::normalize(_2033) * _2248.y);\n            float3 _2273 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2273, fast::normalize((_2273 * fast::max(_2243.z, 0.0500000007450580596923828125)) + (_2270 - (_2273 * dot(_2273, _2270)))), float3(fast::clamp(_2101 * (_2154 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8533 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8543 = _8533 + float3(dot(_8533, _8533.yzx + float3(33.3300018310546875)));\n    return fract((_8543.x + _8543.y) * _8543.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p)\n{\n    float2 _8557 = floor(p);\n    float2 _8560 = fract(p);\n    float2 _8568 = (_8560 * _8560) * (float2(3.0) - (_8560 * 2.0));\n    float2 param = _8557;\n    float2 param_1 = _8557 + float2(1.0, 0.0);\n    float _8577 = _8568.x;\n    float2 param_2 = _8557 + float2(0.0, 1.0);\n    float2 param_3 = _8557 + float2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8577), mix(fa_hash21(param_2), fa_hash21(param_3), _8577), _8568.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, constant fa_mesh_fs_params& _688)\n{\n    float2 _8597 = xz * 3.0;\n    float2 _8600 = floor(_8597);\n    float2 param = _8600 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8618 = fract(_8597) - float2(0.5);\n    float2 param_1 = _8600 + float2(3.0);\n    float2 param_2 = _8600 + float2(29.0);\n    float2 _8636 = _8618 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8600 + float2(17.0);\n    float _8648 = fract((_688.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8651 = length(_8636);\n    float _8656 = _8651 - (_8648 * 0.3499999940395355224609375);\n    return (_8636 / float2(fast::max(_8651, 9.9999997473787516355514526367188e-05))) * (sin(_8656 * 70.0) * (((1.0 - _8648) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8656)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8618.x), abs(_8618.y)))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, constant fa_mesh_fs_params& _688, thread float3& fa_world_pos)\n{\n    float _8695 = fast::clamp(_688.fa_weather.x, 0.0, 1.0);\n    float _8699 = fast::clamp(_688.fa_weather.y, 0.0, 1.0);\n    float _8703 = fast::clamp(_688.fa_weather.w, 0.0, 1.0);\n    if (((_8695 <= 0.0) && (_8699 <= 0.0)) && (_8703 <= 0.0))\n    {\n        return;\n    }\n    float3 _8718 = s.normal;\n    float _8722 = _8699 * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8718).y);\n    float _8725 = s.metallic;\n    float _8727 = 1.0 - fast::clamp(_8725, 0.0, 1.0);\n    float _8731 = 1.0 - _8722;\n    float _8732 = _8695 * _8731;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8732) * _8727));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8732);\n    float _8755 = (0.300000011920928955078125 * _8732) * _8727;\n    if (_8755 > s.clearcoat)\n    {\n        s.clearcoat = _8755;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8768;\n    if (_8703 > 0.0)\n    {\n        _8768 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8768 = 0.0;\n    }\n    if (_8768 > 0.0)\n    {\n        float2 param = fa_world_pos.xz * 0.4000000059604644775390625;\n        float2 param_1 = (fa_world_pos.xz * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float _8814 = (smoothstep(0.0, 0.07999999821186065673828125, (_8703 * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param) * 0.64999997615814208984375) + (fa_vnoise(param_1) * 0.3499999940395355224609375))) * _8768) * _8731;\n        if (_8814 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_8814));\n            float _8829 = fast::clamp(_688.fa_weather2.x, 0.0, 1.0);\n            if (_8829 > 0.0)\n            {\n                float2 param_2 = fa_world_pos.xz;\n                float param_3 = _8829;\n                float2 _8839 = fa_ripples(param_2, param_3, _688);\n                n += (float3(_8839.x, 0.0, _8839.y) * _8814);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8814));\n            s.metallic *= (1.0 - _8814);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8814);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8814);\n            s.clearcoat = fast::max(s.clearcoat, _8814);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_688.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8722 * 0.949999988079071044921875));\n    s.metallic *= _8731;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8722);\n    s.clearcoat *= _8731;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4885 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4893 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4896 = int(_4885);\n    int _4899 = int(_4893);\n    float _4909 = _4893 - float(_4899);\n    int _4964 = (_4896 * 9) + _4899;\n    int _4984 = ((_4896 + 1) * 9) + _4899;\n    return mix(mix(_4960[_4964], _4960[_4964 + 1], _4909), mix(_4960[_4984], _4960[_4984 + 1], _4909), _4885 - float(_4896));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _10851 = false;\n    float _10852 = 1.0;\n    float _10853 = 1.0;\n    float _10854 = 1.0;\n    float _10855 = 0.0;\n    float _10856 = 0.0;\n    float _10857 = 0.0;\n    float _10858 = 0.0;\n    float _10860 = 1.0;\n    bool _10861 = false;\n    float3 _10862 = float3(0.0);\n    float _10863 = 1.0;\n    float _10864 = 1.0;\n    float _10865 = 1.0;\n    float _10866 = 0.0;\n    float _10867 = 0.0;\n    float3 _10868 = float3(1.0, 0.0, 0.0);\n    float3 _10869 = float3(0.0, 0.0, 1.0);\n    float _10870 = 1.0;\n    float _10871 = 1.0;\n    bool _10872 = false;\n    float _10873 = 0.0;\n    float3 _10874 = float3(1.0, 0.0, 0.0);\n    float _10875 = 0.0;\n    float _10876 = 0.0;\n    float3 _10877 = float3(1.0);\n    float _10878 = 0.0;\n    float _5044 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5048 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5053 = (_5044 != 1.0) || (_5048 != 1.5);\n    bool _5062;\n    if (!_5053)\n    {\n        _5062 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5062 = _5053;\n    }\n    if (_5062)\n    {\n        float _5070 = (_5048 - 1.0) / (_5048 + 1.0);\n        f0 = mix(fast::min(float3(_5070 * _5070) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5044, s.albedo, float3(metallic));\n        _10852 = mix(_5044, 1.0, metallic);\n        _10851 = true;\n    }\n    float _5097 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5097 > 0.0)\n    {\n        float _5105 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10855 = _5097;\n        _10856 = _5105;\n        float _5112 = _5105 * _5105;\n        _10857 = _5112;\n        _10858 = _5112 * _5112;\n        float _5124 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10860 = _5124;\n        _10853 = 1.0 - (_5097 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5124, 0.0, 1.0), 5.0))));\n        _10851 = true;\n    }\n    float3 _5143 = fast::max(s.sheen_color, float3(0.0));\n    float _5152 = fast::max(_5143.x, fast::max(_5143.y, _5143.z));\n    if (_5152 > 0.0)\n    {\n        float _5160 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10861 = true;\n        _10862 = _5143;\n        _10863 = _5160;\n        _10864 = _5160 * _5160;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5160;\n        float _5177 = fa_sheen_albedo(param, param_1);\n        _10866 = _5177;\n        _10865 = 1.0 - fast::min(_5152 * _5177, 1.0);\n        _10851 = true;\n    }\n    _10854 = _10853 * _10865;\n    float _5196 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5196 != 0.0)\n    {\n        float3 _5211 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5211;\n        if (dot(_5211, _5211) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5227 = t;\n        float3 _5228 = fast::normalize(_5227);\n        t = _5228;\n        float3 _5253 = fast::normalize((_5228 * cos(s.anisotropy_rotation)) + ((cross(n, _5228) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10868 = _5253;\n        _10869 = cross(n, _5253);\n        float _5263 = roughness * roughness;\n        float _5269 = mix(_5263, 1.0, _5196 * _5196);\n        bool _5271 = _5196 > 0.0;\n        _10870 = _5271 ? _5269 : _5263;\n        _10871 = _5271 ? _5263 : _5269;\n        _10867 = _5196;\n        _10851 = true;\n    }\n    float _5288 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5288 > 0.0)\n    {\n        float3 _5303 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5303;\n        if (dot(_5303, _5303) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5318 = t_1;\n        float3 _5319 = fast::normalize(_5318);\n        t_1 = _5319;\n        float3 _5328 = cross(n, _5319) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10874 = fast::normalize((t_1 * s.hair_flow.x) + (_5328 * s.hair_flow.y));\n        }\n        else\n        {\n            _10874 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5328 * sin(s.anisotropy_rotation)));\n        }\n        _10872 = true;\n        _10873 = _5288;\n        _10875 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _10876 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10877 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _10878 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5288;\n        _10851 = true;\n    }\n    return FaLayers{ short(_10851), _10852, _10853, _10854, _10855, _10856, _10857, _10858, i.world_normal, _10860, short(_10861), _10862, _10863, _10864, _10865, _10866, _10867, _10868, _10869, _10870, _10871, short(_10872), _10873, _10874, _10875, _10876, _10877, _10878 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _688, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_688.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4040 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4040;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _688)\n{\n    return 1.0 + (3.0 * fast::clamp(_688.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _688, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4696 = (1.0 - _688.fa_rpa_tile.w) - _688.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4701 = _688.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4696 > 0.0005000000237487256526947021484375)\n    {\n        if (_4701)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _688.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _688, fa_env_smp, fa_probe_atlas) * _4696;\n            }\n        }\n        else\n        {\n            amb = _688.fa_ambient.xyz * _4696;\n        }\n    }\n    bool _4752 = _688.fa_rpa_tile.w > 0.0;\n    if (_4752)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _688.fa_rpa_tile.xy;\n            float param_4 = _688.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _688, fa_env_smp, fa_probe_atlas) * _688.fa_rpa_tile.w);\n        }\n    }\n    bool _4783 = _688.fa_rpb_tile.w > 0.0;\n    if (_4783)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _688.fa_rpb_tile.xy;\n            float param_7 = _688.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _688, fa_env_smp, fa_probe_atlas) * _688.fa_rpb_tile.w);\n        }\n    }\n    if ((_4701 || _4752) || _4783)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_688);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4060 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4063 = _4060.x;\n    float _4065 = _4060.z;\n    float2 e = float2(_4063, _4065);\n    if (_4060.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4065)) * ((_4063 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4063)) * ((_4065 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _8928 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _8933 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _8938 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _8943 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _8946 = _8943.z < 0.5;\n    bool _8954;\n    if (!_8946)\n    {\n        _8954 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _8954 = _8946;\n    }\n    if (_8954)\n    {\n        return float3(0.0);\n    }\n    float _8961 = fast::max(_8928.w, 9.9999997473787516355514526367188e-05);\n    float3 _8964 = _8933.xyz;\n    float3 _8968 = _8928.xyz;\n    float3 _8972 = (fa_world_pos - _8968) / float3(_8961);\n    float3 _8981 = fast::min(_8972 + float3(0.5), (_8964 - float3(0.5)) - _8972);\n    float _8990 = fast::min(_8981.x, fast::min(_8981.y, _8981.z));\n    if (!(_8990 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9005 = _8964 - float3(1.0);\n    float3 _9006 = fast::clamp(_8972, float3(0.0), _9005);\n    float3 _9014 = fast::min(floor(_9006), fast::max(_8964 - float3(2.0), float3(0.0)));\n    float3 _9018 = _9006 - _9014;\n    float3 _9029 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8961));\n    int _9034 = int(_8938.y + 0.5);\n    float _9039 = 0.3257350027561187744140625 * n.y;\n    float _9043 = 0.3257350027561187744140625 * n.z;\n    float _9047 = 0.3257350027561187744140625 * n.x;\n    float _9054 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9061 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9070 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9077 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9090 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9097 = 8 + int(_8943.w);\n    float _9124;\n    float _9137;\n    float _9151;\n    for (int k = 0; k < _9097; k++)\n    {\n        float _9110 = float(k & 1);\n        float _9114 = float((k >> 1) & 1);\n        float _9118 = float((k >> 2) & 1);\n        if (_9110 > 0.5)\n        {\n            _9124 = _9018.x;\n        }\n        else\n        {\n            _9124 = 1.0 - _9018.x;\n        }\n        if (_9114 > 0.5)\n        {\n            _9137 = _9018.y;\n        }\n        else\n        {\n            _9137 = 1.0 - _9018.y;\n        }\n        if (_9118 > 0.5)\n        {\n            _9151 = _9018.z;\n        }\n        else\n        {\n            _9151 = 1.0 - _9018.z;\n        }\n        float _9161 = (_9124 * _9137) * _9151;\n        if (!(_9161 > 0.0))\n        {\n            continue;\n        }\n        float3 _9174 = fast::min(_9014 + float3(_9110, _9114, _9118), _9005);\n        int _9194 = int(((_8938.x + _9174.x) + (_8933.x * (_9174.y + (_8933.y * _9174.z)))) + 0.5);\n        float2 _9209 = float2(float(_9194 % _9034) * 10.0, 1024.0 + (float(_9194 / _9034) * 11.0));\n        float2 param_4 = _9209 + float2(9.5, 10.5);\n        float4 _9217 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9220 = _9217.y < 0.5;\n        bool _9229;\n        if (!_9220)\n        {\n            _9229 = _9217.x > _8943.y;\n        }\n        else\n        {\n            _9229 = _9220;\n        }\n        if (_9229)\n        {\n            continue;\n        }\n        float3 _9241 = _9029 - (_8968 + (_9174 * _8961));\n        float _9244 = length(_9241);\n        float3 _9250 = _9241 / float3(fast::max(_9244, 9.9999997473787516355514526367188e-05));\n        float _9260 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9250, n) + 1.0) * 0.5);\n        float w = _9161 * (_9260 * _9260);\n        float3 param_5 = _9250;\n        float2 param_6 = (_9209 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9279 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9286 = _9244 / fast::max(_8938.z, 9.9999997473787516355514526367188e-05);\n        float _9289 = _9279.x;\n        if (_9286 > _9289)\n        {\n            float _9302 = fast::max(_9279.y - (_9289 * _9289), 0.0);\n            float _9307 = _9286 - _9289;\n            float _9316 = _9302 / fast::max(_9302 + (_9307 * _9307), 9.9999999600419720025001879548654e-13);\n            w *= ((_9316 * _9316) * _9316);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9209 + float2(0.5, 10.5);\n        float2 param_8 = _9209 + float2(1.5, 10.5);\n        float2 param_9 = _9209 + float2(2.5, 10.5);\n        float2 param_10 = _9209 + float2(3.5, 10.5);\n        float2 param_11 = _9209 + float2(4.5, 10.5);\n        float2 param_12 = _9209 + float2(5.5, 10.5);\n        float2 param_13 = _9209 + float2(6.5, 10.5);\n        float2 param_14 = _9209 + float2(7.5, 10.5);\n        float2 param_15 = _9209 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9039)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9043)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9047)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9054)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9061)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9070)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9077)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9090)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_8990 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9440;\n    if (_688.fa_gi.z > 0.5)\n    {\n        _9440 = _8943.x;\n    }\n    else\n    {\n        _9440 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_8938.w * _9440);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9464 = fast::normalize(_688.fa_camera_pos.xyz - fa_world_pos);\n    int _9469 = int(_688.fa_gi.x + 0.5);\n    int _9474 = int(_688.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9474) && (k < 8); k++)\n    {\n        int param = _9469 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9464;\n        float3 _9499 = fa_gi_grid(param, param_1, param_2, param_3, _688, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9504 = param_3 * left;\n        acc += (_9499 * _9504);\n        left -= _9504;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_688.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9533 = fa_gi_light(param, param_1, _688, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9533;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _688, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_688.fa_gi_px.x > 0.5)\n    {\n        float4 _9575 = float4(fa_world_pos, 1.0);\n        float2 _9594 = float2(dot(_688.fa_ct_vpx, _9575), dot(_688.fa_ct_vpy, _9575)) / float2(fast::max(dot(_688.fa_ct_vpw, _9575), 9.9999997473787516355514526367188e-05));\n        float _9603;\n        if (_688.fa_ct_a.y > 0.5)\n        {\n            _9603 = (_9594.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9603 = 0.5 - (_9594.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9594.x * 0.5) + 0.5, _9603) * _688.fa_ct_a.zw), int2(0), int2(_688.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_688.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _688.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _688, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_688.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _688, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_688.fa_cl_info.x) + int(_688.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _688, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _688)\n{\n    return li * ((_688.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _688) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6859;\n    if (fa_lm.z > 0.5)\n    {\n        _6859 = 0.0;\n    }\n    else\n    {\n        _6859 = 1.0 - fast::clamp(_688.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6870 = _6859 < 1.0;\n    bool _6876;\n    if (_6870)\n    {\n        int param = li;\n        _6876 = fa_light_baked(param, _688, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6876 = _6870;\n    }\n    return _6876 ? _6859 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _688) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _875 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _888 = (c - (ru * hx)) - p;\n        float3 _894 = ru * (2.0 * hx);\n        float _900 = fast::max(dot(_894, _894), 9.9999999392252902907785028219223e-09);\n        float _904 = dot(_888, _894);\n        float t = fast::clamp((-_904) / _900, 0.0, 1.0);\n        if (_875)\n        {\n            float _919 = dot(r, _894);\n            float _925 = _900 - (_919 * _919);\n            if (abs(_925) > (9.9999997473787516355514526367188e-06 * _900))\n            {\n                t = fast::clamp(((dot(r, _888) * _919) - _904) / _925, 0.0, 1.0);\n            }\n        }\n        return (p + _888) + (_894 * t);\n    }\n    float3 q = p;\n    float _957 = dot(r, axis);\n    bool _965;\n    if (_875)\n    {\n        _965 = abs(_957) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _965 = _875;\n    }\n    if (_965)\n    {\n        float _975 = dot(c - p, axis) / _957;\n        if (_975 > 0.0)\n        {\n            q = p + (r * _975);\n        }\n    }\n    float3 _988 = q - c;\n    float2 xy = float2(dot(_988, ru), dot(_988, uu));\n    if (shape > 0.5)\n    {\n        float _1003 = length(xy);\n        if (_1003 > hx)\n        {\n            xy *= (hx / _1003);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _637 = abs(d);\n    float _639 = _637.x;\n    float _641 = _637.y;\n    bool _642 = _639 >= _641;\n    bool _650;\n    if (_642)\n    {\n        _650 = _639 >= _637.z;\n    }\n    else\n    {\n        _650 = _642;\n    }\n    int _651;\n    if (_650)\n    {\n        _651 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _665;\n        if (_641 >= _637.z)\n        {\n            _665 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _665 = (d.z > 0.0) ? 4 : 5;\n        }\n        _651 = _665;\n    }\n    return _651;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _795 = dot(d, right);\n    float _799 = dot(d, up);\n    float _810;\n    if (((_795 * _795) + (_799 * _799)) > 1.0000000133514319600180897396058e-10)\n    {\n        _810 = precise::atan2(_799, _795) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _810 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_810 - floor(_810)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1041 = fa_light_base(param, _688);\n    bool _1045 = _688.fa_ambient.w > 4.5;\n    int param_1 = _1041;\n    float4 _1049 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1041 + 1;\n    float4 _1054 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1057 = _1054.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1069 = _1045 && (_1057 > 2.5);\n    fa_light_is_area = _1069;\n    bool _1071 = _1057 < 0.5;\n    float3 l;\n    if (_1071)\n    {\n        l = fast::normalize(_1049.xyz);\n        if (_1045)\n        {\n            int param_3 = _1041 + 6;\n            float4 _1085 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1085.z > 0.5)\n            {\n                int param_4 = _1041 + 4;\n                float4 _1095 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1041 + 5;\n                float4 _1100 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1085.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1095.xyz) * _1095.w, (-dot(world_pos, _1100.xyz)) * _1100.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1130 = _1049.xyz;\n        float3 _1132 = _1130 - world_pos;\n        float3 to_light = _1132;\n        float _1135 = length(_1132);\n        float reach = _1135;\n        bool front = true;\n        if (_1069)\n        {\n            int param_8 = _1041 + 7;\n            reach = fast::max(_1135 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1041 + 4;\n            float4 _1159 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1041 + 5;\n            float4 _1164 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1041 + 6;\n            float4 _1169 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1170 = _1169.w;\n            int param_12 = _1041 + 2;\n            float3 _1177 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1179 = _1170 > 1.5;\n            bool _1187;\n            if (!_1179)\n            {\n                _1187 = dot(_1177, to_light) < 0.0;\n            }\n            else\n            {\n                _1187 = _1179;\n            }\n            front = _1187;\n            float3 r = float3(0.0);\n            float3 _1196 = _688.fa_camera_pos.xyz - world_pos;\n            bool _1200 = dot(n, n) > 0.5;\n            bool _1208;\n            if (_1200)\n            {\n                _1208 = dot(_1196, _1196) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1208 = _1200;\n            }\n            if (_1208)\n            {\n                r = reflect(-fast::normalize(_1196), fast::normalize(n));\n            }\n            float3 param_13 = _1130;\n            float3 param_14 = _1177;\n            float3 param_15 = _1159.xyz;\n            float3 param_16 = _1164.xyz;\n            float param_17 = _1159.w;\n            float param_18 = _1164.w;\n            float param_19 = _1170;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1244 = length(to_light);\n        dist = _1244;\n        l = to_light / float3(fast::max(_1244, 9.9999997473787516355514526367188e-05));\n        float _1258 = reach / fast::max(_1049.w, 0.001000000047497451305389404296875);\n        float _1264 = fast::clamp(1.0 - (_1258 * _1258), 0.0, 1.0);\n        float _1266;\n        if (front)\n        {\n            _1266 = _1264 * _1264;\n        }\n        else\n        {\n            _1266 = 0.0;\n        }\n        atten = _1266;\n        bool _1277 = _1057 < 2.5;\n        if ((_1057 > 1.5) && _1277)\n        {\n            int param_22 = _1041 + 2;\n            float4 _1285 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1295 = _1285.w;\n            int param_23 = _1041 + 3;\n            float4 _1300 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1301 = _1300.x;\n            float cos_inner = _1301;\n            if (_1301 > 1.5)\n            {\n                cos_inner = mix(_1295, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1295, cos_inner, dot(-l, fast::normalize(_1285.xyz)));\n        }\n        if (_1045 && (_1057 < 1.5))\n        {\n            int param_24 = _1041 + 6;\n            float4 _1325 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1325.z > 0.5)\n            {\n                float3 _1333 = -to_light;\n                int param_25 = _1041 + 4;\n                int param_26 = _1041 + 5;\n                float3 _1347 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1351 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1360 = float3(dot(_1333, _1347), dot(_1333, _1351), dot(_1333, cross(_1347, _1351)));\n                float3 param_27 = _1360;\n                int _1364 = fa_cube_face(param_27);\n                int param_28 = _1364;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1391 = float2(dot(_1360, cross(param_29, param_30)), dot(_1360, param_30)) / float2(fast::max(dot(_1360, param_29), 9.9999997473787516355514526367188e-05));\n                int _1395 = _1364 / 3;\n                float2 param_31 = _1325.xy + (float2(float(_1364 - (_1395 * 3)), float(_1395)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1391.x), 0.5 - (0.5 * _1391.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1041 + 7;\n            float4 _1425 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1425.z > 0.5)\n            {\n                int param_34 = _1041 + 2;\n                int param_35 = _1041 + 4;\n                int param_36 = _1041 + 5;\n                float2 param_37 = _1425.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1045 && _1277)\n            {\n                int param_42 = _1041 + 6;\n                float4 _1472 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1041 + 7;\n                float4 _1477 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1480 = _1472.z > 0.5;\n                bool _1487;\n                if (!_1480)\n                {\n                    _1487 = _1477.z > 0.5;\n                }\n                else\n                {\n                    _1487 = _1480;\n                }\n                if (_1487)\n                {\n                    int param_44 = _1041 + 2;\n                    float4 _1494 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1498 = fast::normalize(_1494.xyz);\n                    int param_45 = _1041 + 4;\n                    float4 _1503 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1041 + 5;\n                    float4 _1508 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1480)\n                    {\n                        float3 _1516 = -to_light;\n                        float _1523 = _1494.w;\n                        float _1539 = 0.5 / fast::max(dot(_1516, _1498) * (sqrt(fast::max(1.0 - (_1523 * _1523), 0.0)) / fast::max(_1523, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1472.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1516, _1503.xyz) * _1539), 0.5 - (dot(_1516, _1508.xyz) * _1539));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1477.z > 0.5)\n                    {\n                        float2 param_49 = _1477.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1498;\n                        float3 param_52 = _1503.xyz;\n                        float3 param_53 = _1508.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10839 = _1054.xyz * atten;\n    if (_1045)\n    {\n        _10839 *= fa_light_tint;\n    }\n    int _1608;\n    if (_1071)\n    {\n        _1608 = 0;\n    }\n    else\n    {\n        _1608 = ((_1057 > 1.5) && (_1057 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _10839, atten, 1.0, dist, _1608 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2350)\n{\n    float _2340;\n    if (i == 0)\n    {\n        _2340 = _2350.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2356;\n        if (i == 1)\n        {\n            _2356 = _2350.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2364;\n            if (i == 2)\n            {\n                _2364 = _2350.fa_shadow_split.z;\n            }\n            else\n            {\n                _2364 = _2350.fa_shadow_split.w;\n            }\n            _2356 = _2364;\n        }\n        _2340 = _2356;\n    }\n    return _2340;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2397 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2401;\n    if (conv.x < 0.5)\n    {\n        _2401 = _2397;\n    }\n    else\n    {\n        _2401 = (conv.y * conv.z) / (conv.z - (_2397 * (conv.z - conv.y)));\n    }\n    return _2401;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2350, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2447 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2453 = float2(cos(_2447), sin(_2447));\n    float2 dir = _2453;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2462;\n        if (k < 0.0)\n        {\n            _2462 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2462 = k;\n        }\n        float _2481 = fast::clamp((_2462 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2500 = sqrt((float(i) + 0.5) * 0.0625) * _2481;\n            float2 param_3 = uv + (dir * (_2350.fa_shadow_bias.zw * _2500));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2514 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2514 < (zr - (_2500 * plane)))\n            {\n                sum += _2514;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2542 = sum / cnt;\n        float _2552;\n        if (k < 0.0)\n        {\n            _2552 = (-k) / fast::max(_2542, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2552 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2542, 0.0) * unit) * _2552) / texel_m, 1.5, 16.0);\n        dir = _2453;\n    }\n    float lit = 0.0;\n    int _2578 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2578; i_1++)\n    {\n        float _2597 = sqrt((float(i_1) + 0.5) / float(_2578)) * radius;\n        float2 param_7 = uv + (dir * (_2350.fa_shadow_bias.zw * _2597));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2597 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2578);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2350, texture2d<float> fa_shadow_tex)\n{\n    float _2643 = fast::max(_2350.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2648 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2654 = sqrt(1.0 - (_2648 * _2648));\n    float _2662 = fast::min(_2654 / fast::max(_2648, 0.20000000298023223876953125), 4.0);\n    float _2667;\n    if (_2350.fa_shadow_bias.y > 0.0)\n    {\n        _2667 = _2350.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2667 = 1.5 * _2350.fa_shadow_info[ci].x;\n    }\n    float4 _2692 = _2350.fa_shadow_mat[ci] * float4(world + (n * (_2667 * _2654)), 1.0);\n    float _2699 = _2692.x;\n    bool _2702 = _2699 < _2350.fa_shadow_rect[ci].x;\n    bool _2711;\n    if (!_2702)\n    {\n        _2711 = _2699 > _2350.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2711 = _2702;\n    }\n    bool _2720;\n    if (!_2711)\n    {\n        _2720 = _2692.y < _2350.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2720 = _2711;\n    }\n    bool _2729;\n    if (!_2720)\n    {\n        _2729 = _2692.y > _2350.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2729 = _2720;\n    }\n    bool _2736;\n    if (!_2729)\n    {\n        _2736 = _2692.z > 1.0;\n    }\n    else\n    {\n        _2736 = _2729;\n    }\n    if (_2736)\n    {\n        return -1.0;\n    }\n    float _2744;\n    if (_2350.fa_shadow_bias.x > 0.0)\n    {\n        _2744 = _2350.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2744 = 1.5 * _2350.fa_shadow_info[ci].x;\n    }\n    float2 param = _2692.xy;\n    float4 param_1 = _2350.fa_shadow_rect[ci];\n    float param_2 = _2692.z - ((_2744 * (1.0 + (0.5 * _2662))) / _2643);\n    float param_3 = _2350.fa_shadow_info[ci].x;\n    float param_4 = _2643;\n    float param_5 = _2643 * 0.25;\n    float param_6 = ((_2350.fa_shadow_info[ci].x * fast::min(_2662, 3.0)) * 0.5) / _2643;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2350.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2350.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2350, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _688, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2350, texture2d<float> fa_shadow_tex)\n{\n    if (_688.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3122 = int(_2350.fa_shadow_cfg.x + 0.5);\n    if (_3122 < 1)\n    {\n        return 1.0;\n    }\n    float _3137 = dot(world - _2350.fa_shadow_eye.xyz, _2350.fa_shadow_fwd.xyz);\n    int param = _3122 - 1;\n    if (_3137 > fa_shadow_split_at(param, _2350))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3149 = _3122 > 1;\n    bool _3156;\n    if (_3149)\n    {\n        _3156 = _3137 > _2350.fa_shadow_split.x;\n    }\n    else\n    {\n        _3156 = _3149;\n    }\n    if (_3156)\n    {\n        ci = 1;\n    }\n    bool _3160 = _3122 > 2;\n    bool _3167;\n    if (_3160)\n    {\n        _3167 = _3137 > _2350.fa_shadow_split.y;\n    }\n    else\n    {\n        _3167 = _3160;\n    }\n    if (_3167)\n    {\n        ci = 2;\n    }\n    bool _3171 = _3122 > 3;\n    bool _3178;\n    if (_3171)\n    {\n        _3178 = _3137 > _2350.fa_shadow_split.z;\n    }\n    else\n    {\n        _3178 = _3171;\n    }\n    if (_3178)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3189 = min(_3122, 4);\n    float _3230;\n    for (int c = ci; c < _3189; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3209 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2350, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3209;\n            break;\n        }\n        if (_3209 < 0.0)\n        {\n            continue;\n        }\n        s = _3209;\n        ci = c;\n        if (_2350.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3230 = fa_shadow_split_at(param_5, _2350);\n            }\n            else\n            {\n                _3230 = _2350.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3249 = _2350.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2350) - _3230, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3137 - (fa_shadow_split_at(param_7, _2350) - _3249)) / _3249, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3281;\n        if ((ci + 1) < _3122)\n        {\n            _3281 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3281 = 1.0;\n        }\n        s = mix(s, _3281, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _688, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2350, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3389 = _688.fa_ct_b.y > 0.5;\n    bool _3395;\n    if (_3389)\n    {\n        _3395 = _688.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3395 = _3389;\n    }\n    if (_3395)\n    {\n        float _3409 = dot(_688.fa_ct_fwd.xyz, fa_world_pos) + _688.fa_ct_fwd.w;\n        float4 _3417 = float4(fa_world_pos, 1.0);\n        float _3423 = dot(_688.fa_ct_vpw, _3417);\n        if (_3423 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3442 = float2(dot(_688.fa_ct_vpx, _3417), dot(_688.fa_ct_vpy, _3417)) / float2(_3423);\n            float _3447 = (_3442.x * 0.5) + 0.5;\n            float _3451;\n            if (_688.fa_ct_a.y > 0.5)\n            {\n                _3451 = (_3442.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3451 = 0.5 - (_3442.y * 0.5);\n            }\n            bool _3467 = _3447 >= 0.0;\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3447 < 1.0;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            bool _3479;\n            if (_3473)\n            {\n                _3479 = _3451 >= 0.0;\n            }\n            else\n            {\n                _3479 = _3473;\n            }\n            bool _3485;\n            if (_3479)\n            {\n                _3485 = _3451 < 1.0;\n            }\n            else\n            {\n                _3485 = _3479;\n            }\n            if (_3485)\n            {\n                float4 _3510 = fa_screen_tex.read(uint2(clamp(int2(float2(_3447, _3451) * _688.fa_ct_a.zw), int2(0), int2(_688.fa_ct_a.zw) - int2(1))), 0);\n                bool _3513 = _3510.w > 0.5;\n                bool _3529;\n                if (_3513)\n                {\n                    _3529 = abs(_3409 - _3510.x) <= (((0.00200000009499490261077880859375 * _3409) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3529 = _3513;\n                }\n                if (_3529)\n                {\n                    rt_hit = true;\n                    rt_vis = _3510.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3536 = !rt_hit;\n    bool _3543;\n    if (!_3536)\n    {\n        _3543 = _688.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3543 = _3536;\n    }\n    if (_3543)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _688, fa_shadow_smp, gl_FragCoord, _2350, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3559;\n        if (_688.fa_ct_b.z > 0.5)\n        {\n            _3559 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3559 = rt_vis;\n        }\n        return _3559;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3582 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3585 = _3582.w > 0.5;\n    bool _3595;\n    if (_3585)\n    {\n        _3595 = abs(d - _3582.x) <= tol;\n    }\n    else\n    {\n        _3595 = _3585;\n    }\n    if (_3595)\n    {\n        best = fast::min(best, mod(floor(_3582.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2350, texture2d<float> fa_shadow_tex)\n{\n    bool _2802 = _688.fa_pbr.z < 0.5;\n    bool _2809;\n    if (!_2802)\n    {\n        _2809 = _2350.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2809 = _2802;\n    }\n    if (_2809)\n    {\n        return 1.0;\n    }\n    int param = (int(_2350.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2822 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2823 = _2822.x;\n    if (_2823 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2832 = int(_2823 + 0.5);\n    int param_1 = _2832;\n    float4 _2836 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2832 + 1;\n    float4 _2841 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2844 = _2836.y;\n    if (_2844 > 0.0)\n    {\n        float _2861 = 1.0 - smoothstep(0.75 * _2844, _2844, length(world - _2350.fa_shadow_eye.xyz));\n        fade = _2861;\n        if (_2861 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2836.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2885 = (_2832 + 2) + (face * 6);\n    int param_4 = _2885;\n    int param_5 = _2885 + 1;\n    int param_6 = _2885 + 3;\n    float4 _2899 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2885 + 4;\n    float4 _2904 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2885 + 5;\n    float4 _2909 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2921 = _2909.x * fast::max(dot(_2899, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2926 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2949 = fast::clamp(dot(n, _2899.xyz), -1.0, 1.0);\n    float _2968 = fast::min(sqrt(1.0 - (_2949 * _2949)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2899, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2971 = _2841.y;\n    float _2973;\n    if (_2971 > 0.0)\n    {\n        _2973 = _2971;\n    }\n    else\n    {\n        _2973 = 1.5 * _2921;\n    }\n    float4 _2993 = float4(world + (n * (_2973 * sqrt(1.0 - (_2926 * _2926)))), 1.0);\n    float _2997 = dot(_2899, _2993);\n    float _3000 = _2909.y;\n    if (_2997 < _3000)\n    {\n        return 1.0;\n    }\n    float2 _3015 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2993), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2993)) / float2(_2997);\n    float _3017 = _3015.x;\n    bool _3020 = _3017 < _2904.x;\n    bool _3029;\n    if (!_3020)\n    {\n        _3029 = _3017 > _2904.z;\n    }\n    else\n    {\n        _3029 = _3020;\n    }\n    bool _3038;\n    if (!_3029)\n    {\n        _3038 = _3015.y < _2904.y;\n    }\n    else\n    {\n        _3038 = _3029;\n    }\n    bool _3047;\n    if (!_3038)\n    {\n        _3047 = _3015.y > _2904.w;\n    }\n    else\n    {\n        _3047 = _3038;\n    }\n    if (_3047)\n    {\n        return 1.0;\n    }\n    float _3053 = _2841.x;\n    float _3055;\n    if (_3053 > 0.0)\n    {\n        _3055 = _3053;\n    }\n    else\n    {\n        _3055 = 1.5 * _2921;\n    }\n    float2 param_9 = _3015;\n    float4 param_10 = _2904;\n    float param_11 = _2997 - (_3055 * (1.0 + (0.5 * _2968)));\n    float param_12 = _2921;\n    float param_13 = 1.0;\n    float param_14 = _2909.z * 0.25;\n    float param_15 = (_2921 * fast::min(_2968, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3000, _2909.z);\n    int param_17 = int(_2836.z + 0.5);\n    float param_18 = _2836.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2350, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2350, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3615 = _688.fa_ct_b.w > 0.5;\n    bool _3621;\n    if (_3615)\n    {\n        _3621 = _688.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3621 = _3615;\n    }\n    bool _3627;\n    if (_3621)\n    {\n        _3627 = _2350.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3627 = _3621;\n    }\n    if (_3627)\n    {\n        int param = (int(_2350.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3639 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3640 = _3639.z;\n        if (_3640 > 0.5)\n        {\n            traced = true;\n            float _3653 = dot(_688.fa_ct_fwd.xyz, world) + _688.fa_ct_fwd.w;\n            float _3659 = ((0.00200000009499490261077880859375 * _3653) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3665 = float4(world, 1.0);\n            float _3670 = dot(_688.fa_ct_vpw, _3665);\n            if (_3670 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3687 = float2(dot(_688.fa_ct_vpx, _3665), dot(_688.fa_ct_vpy, _3665)) / float2(_3670);\n                float _3692 = (_3687.x * 0.5) + 0.5;\n                float _3696;\n                if (_688.fa_ct_a.y > 0.5)\n                {\n                    _3696 = (_3687.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3696 = 0.5 - (_3687.y * 0.5);\n                }\n                bool _3712 = _3692 >= 0.0;\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3692 < 1.0;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                bool _3724;\n                if (_3718)\n                {\n                    _3724 = _3696 >= 0.0;\n                }\n                else\n                {\n                    _3724 = _3718;\n                }\n                bool _3730;\n                if (_3724)\n                {\n                    _3730 = _3696 < 1.0;\n                }\n                else\n                {\n                    _3730 = _3724;\n                }\n                if (_3730)\n                {\n                    int2 _3737 = int2(_688.fa_ct_a.zw);\n                    int2 _3748 = clamp(int2(float2(_3692, _3696) * _688.fa_ct_a.zw), int2(0), _3737 - int2(1));\n                    float _3752;\n                    if (_3640 < 1.5)\n                    {\n                        _3752 = 1.0;\n                    }\n                    else\n                    {\n                        _3752 = (_3640 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3767 = fa_screen_tex.read(uint2(_3748), 0);\n                    bool _3770 = _3767.w > 0.5;\n                    bool _3780;\n                    if (_3770)\n                    {\n                        _3780 = abs(_3653 - _3767.x) <= _3659;\n                    }\n                    else\n                    {\n                        _3780 = _3770;\n                    }\n                    if (_3780)\n                    {\n                        best = mod(floor(_3767.z / _3752), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3748 + int2(-1);\n                        int2 param_2 = _3737;\n                        float param_3 = _3653;\n                        float param_4 = _3659;\n                        float param_5 = _3752;\n                        float param_6 = best;\n                        float _3806 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3806;\n                        int2 param_7 = _3748 + int2(0, -1);\n                        int2 param_8 = _3737;\n                        float param_9 = _3653;\n                        float param_10 = _3659;\n                        float param_11 = _3752;\n                        float param_12 = _3806;\n                        float _3821 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3821;\n                        int2 param_13 = _3748 + int2(1, -1);\n                        int2 param_14 = _3737;\n                        float param_15 = _3653;\n                        float param_16 = _3659;\n                        float param_17 = _3752;\n                        float param_18 = _3821;\n                        float _3836 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3836;\n                        int2 param_19 = _3748 + int2(-1, 0);\n                        int2 param_20 = _3737;\n                        float param_21 = _3653;\n                        float param_22 = _3659;\n                        float param_23 = _3752;\n                        float param_24 = _3836;\n                        float _3851 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3851;\n                        int2 param_25 = _3748 + int2(1, 0);\n                        int2 param_26 = _3737;\n                        float param_27 = _3653;\n                        float param_28 = _3659;\n                        float param_29 = _3752;\n                        float param_30 = _3851;\n                        float _3866 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3866;\n                        int2 param_31 = _3748 + int2(-1, 1);\n                        int2 param_32 = _3737;\n                        float param_33 = _3653;\n                        float param_34 = _3659;\n                        float param_35 = _3752;\n                        float param_36 = _3866;\n                        float _3881 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3881;\n                        int2 param_37 = _3748 + int2(0, 1);\n                        int2 param_38 = _3737;\n                        float param_39 = _3653;\n                        float param_40 = _3659;\n                        float param_41 = _3752;\n                        float param_42 = _3881;\n                        float _3896 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3896;\n                        int2 param_43 = _3748 + int2(1);\n                        int2 param_44 = _3737;\n                        float param_45 = _3653;\n                        float param_46 = _3659;\n                        float param_47 = _3752;\n                        float param_48 = _3896;\n                        float _3911 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3911;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3914 = !traced;\n    bool _3921;\n    if (!_3914)\n    {\n        _3921 = _688.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3921 = _3914;\n    }\n    if (_3921)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _688, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2350, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2350, texture2d<float> fa_screen_tex)\n{\n    bool _6073 = _688.fa_ct_a.x < 0.5;\n    bool _6080;\n    if (!_6073)\n    {\n        _6080 = _2350.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6080 = _6073;\n    }\n    if (_6080)\n    {\n        return 1.0;\n    }\n    int param = (int(_2350.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6093 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6094 = _6093.y;\n    float len = _6094;\n    if (_6094 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6106 = length(world - _688.fa_camera_pos.xyz);\n    float _6115 = 1.0 - smoothstep(0.5 * _688.fa_ct_b.x, _688.fa_ct_b.x, _6106);\n    if (_6115 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6121 = len;\n    float _6124 = fast::min(_6121, 0.89999997615814208984375 * dist);\n    len = _6124;\n    float _6129 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6106);\n    float _6134 = _6129 + (0.5 * _6124);\n    float3 _6140 = world + (gn * _6129);\n    float _6142 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6203;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6157 = (float(k) + _6142) * 0.083333335816860198974609375;\n        float3 _6165 = _6140 + (l * (_6157 * len));\n        float4 _6171 = float4(_6165, 1.0);\n        float _6176 = dot(_688.fa_ct_vpw, _6171);\n        if (_6176 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6194 = float2(dot(_688.fa_ct_vpx, _6171), dot(_688.fa_ct_vpy, _6171)) / float2(_6176);\n        float _6198 = _6194.x * 0.5;\n        float _6199 = _6198 + 0.5;\n        if (_688.fa_ct_a.y > 0.5)\n        {\n            _6203 = (_6194.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6203 = 0.5 - (_6194.y * 0.5);\n        }\n        bool _6219 = _6199 < 0.0;\n        bool _6226;\n        if (!_6219)\n        {\n            _6226 = _6199 >= 1.0;\n        }\n        else\n        {\n            _6226 = _6219;\n        }\n        bool _6233;\n        if (!_6226)\n        {\n            _6233 = _6203 < 0.0;\n        }\n        else\n        {\n            _6233 = _6226;\n        }\n        bool _6240;\n        if (!_6233)\n        {\n            _6240 = _6203 >= 1.0;\n        }\n        else\n        {\n            _6240 = _6233;\n        }\n        if (_6240)\n        {\n            break;\n        }\n        float4 _6264 = fa_screen_tex.read(uint2(clamp(int2(float2(_6199, _6203) * _688.fa_ct_a.zw), int2(0), int2(_688.fa_ct_a.zw) - int2(1))), 0);\n        if (_6264.w < 0.5)\n        {\n            continue;\n        }\n        float _6282 = (dot(_688.fa_ct_fwd.xyz, _6165) + _688.fa_ct_fwd.w) - _6264.x;\n        if ((_6282 > _6129) && (_6282 < _6134))\n        {\n            occ = fast::max(occ, (1.0 - (_6157 * _6157)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6199, 0.5 - _6198), fast::min(_6203, 1.0 - _6203))));\n        }\n    }\n    return 1.0 - (occ * _6115);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2350, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6944 = fa_baked_keep(param, _688, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6944 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _688, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6970 = fa_light_sample_n(param_2, param_3, param_4, _688, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _10922 = _6970.color;\n    float _10923 = _6970.attenuation;\n    float _10924 = _6970.shadow;\n    bool _6973 = _6970.type == 0;\n    if (_6973 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6970.direction;\n        float _6984 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _688, fa_shadow_smp, gl_FragCoord, _2350, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _10924 = _6984;\n        _10922 *= _6984;\n    }\n    else\n    {\n        bool _6995 = _6970.type != 0;\n        bool _7001;\n        if (_6995)\n        {\n            _7001 = _10923 > 0.0;\n        }\n        else\n        {\n            _7001 = _6995;\n        }\n        if (_7001)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _688);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6970.direction;\n            float _7020 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _688, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2350, fa_shadow_tex, fa_screen_tex);\n            _10924 = _7020;\n            _10922 *= _7020;\n        }\n    }\n    bool _7030 = _688.fa_ct_a.x > 0.5;\n    bool _7036;\n    if (_7030)\n    {\n        _7036 = _10923 > 0.0;\n    }\n    else\n    {\n        _7036 = _7030;\n    }\n    if (_7036)\n    {\n        float _7043;\n        if (_6973)\n        {\n            _7043 = 1000000000.0;\n        }\n        else\n        {\n            _7043 = _6970._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6970.direction;\n        float param_18 = _7043;\n        float _7061 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _688, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2350, fa_screen_tex);\n        _10924 *= _7061;\n        _10922 *= _7061;\n    }\n    float _7074 = _10923;\n    float _7075 = _7074 * _6944;\n    _10923 = _7075;\n    float3 _7079 = _10922;\n    float3 _7080 = _7079 * _6944;\n    _10922 = _7080;\n    return LightSample{ _6970.direction, _7080, _7075, _10924, _6970._distance, _6970.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7114 = v - (n * dot(v, n));\n    float3 t = _7114;\n    float _7118 = dot(_7114, _7114);\n    float l2 = _7118;\n    if (_7118 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7128;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7128 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7128 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7128;\n        l2 = dot(_7128, _7128);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7515;\n    if ((j == 0) || (j == 7))\n    {\n        _7515 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7525;\n        if ((j == 3) || (j == 4))\n        {\n            _7525 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7525 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7515 = _7525;\n    }\n    float _7546;\n    if ((j == 1) || (j == 2))\n    {\n        _7546 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7555;\n        if ((j == 5) || (j == 6))\n        {\n            _7555 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7555 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7546 = _7555;\n    }\n    return (pc + (ex * _7515)) + (ey * _7546);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7163 = dot(a, a);\n    float _7167 = dot(b, b);\n    if ((_7163 < 1.0000000195414813782625560981111e-24) || (_7167 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7181 = a * rsqrt(_7163);\n    float3 _7186 = b * rsqrt(_7167);\n    float _7190 = dot(_7181, _7186);\n    float _7193 = abs(_7190);\n    float g = (((((((((((0.0416471660137176513671875 * _7193) - 0.1924748718738555908203125) * _7193) + 0.4179156124591827392578125) * _7193) - 0.616057217121124267578125) * _7193) + 0.777722418308258056640625) * _7193) - 0.999542415142059326171875) * _7193) + 1.570791721343994140625;\n    if (_7190 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7190 * _7190), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7181, _7186) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7250 = a.z > 0.0;\n    bool _7254 = b.z > 0.0;\n    if (_7250 && _7254)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7250 != _7254)\n        {\n            float3 _7289 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7289.z = 0.0;\n            if (_7250)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7289;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7289;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7289;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7289;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7338 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7364 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7390 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7416 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7338;\n    float3 param_1 = _7364;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7364;\n    float3 param_7 = _7390;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7390;\n    float3 param_13 = _7416;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7416;\n    float3 param_19 = _7338;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7584 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7602;\n    for (int k = 0; k < (2 * _7584); k++)\n    {\n        bool _7599 = k >= _7584;\n        if (_7599)\n        {\n            _7602 = k - _7584;\n        }\n        else\n        {\n            _7602 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7584 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7648 = 2 * _7602;\n            int param_4 = _7648 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7648 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7648 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7599));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7696 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7599)\n        {\n            float2 _11192 = sum;\n            _11192.y = _11192.y + _7696;\n            sum = _11192;\n        }\n        else\n        {\n            float2 _11195 = sum;\n            _11195.x = _11195.x + _7696;\n            sum = _11195;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7720 = fa_light_base(param, _688);\n    int param_1 = _7720;\n    int param_2 = _7720 + 1;\n    int param_3 = _7720 + 2;\n    int param_4 = _7720 + 4;\n    float4 _7742 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7720 + 5;\n    float4 _7747 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7720 + 6;\n    float4 _7752 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7753 = _7752.w;\n    float3 _7758 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7760 = _7753 < 1.5;\n    bool _7767;\n    if (_7760)\n    {\n        _7767 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7758) >= 0.0;\n    }\n    else\n    {\n        _7767 = _7760;\n    }\n    if (_7767)\n    {\n        return float3(0.0);\n    }\n    bool _7776 = (_7753 > 0.5) && _7760;\n    float _7780 = _7776 ? 1.0539000034332275390625 : 1.0;\n    float3 _7783 = _7742.xyz;\n    float _7785 = _7742.w;\n    float3 _7791 = _7747.xyz;\n    float _7793 = _7747.w;\n    float3 up = _7791 * (_7793 * _7780);\n    float _7799;\n    if (_7776)\n    {\n        _7799 = (3.1415927410125732421875 * _7785) * _7785;\n    }\n    else\n    {\n        _7799 = (4.0 * _7785) * _7793;\n    }\n    if (_7753 > 1.5)\n    {\n        float3 _7825 = cross(_7783, -_7758);\n        float3 perp = _7825;\n        float _7829 = dot(_7825, _7825);\n        float3 _7832;\n        if (_7829 > 1.0000000133514319600180897396058e-10)\n        {\n            _7832 = perp * rsqrt(_7829);\n        }\n        else\n        {\n            _7832 = _7791;\n        }\n        perp = _7832;\n        up = _7832 * _7793;\n    }\n    float _7853 = fast::max(_7799, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7863 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7863;\n    float3 param_10 = n;\n    float3 param_11 = _7758;\n    float3 param_12 = _7863;\n    float3 param_13 = n;\n    float3 param_14 = _7783 * (_7785 * _7780);\n    float3 param_15 = _7863;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7894 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7894;\n    float2 param_21 = _7894 + float2(64.0, 0.0);\n    float4 _7904 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7753;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7916 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7916.x) + (((f0 * _7904.x) + ((float3(f90) - f0) * _7904.y)) * _7916.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7758, _7758)) + _7853) / _7853) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _688) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5684 = 1.0 / alpha;\n    return ((2.0 + _5684) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5684)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5719 = fast::max(dot(L.nc, l), 0.0);\n    float _5725 = fast::max(dot(L.nc, h), 0.0);\n    float _5734 = ((_5725 * _5725) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5734) * _5734)) * (0.5 / fast::max(mix((2.0 * _5719) * L.coat_ndv, _5719 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5719)) * _5719;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _688, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7953;\n    if (bool(L.sheen_on))\n    {\n        _7953 = L.sheen_scale;\n    }\n    else\n    {\n        _7953 = 1.0;\n    }\n    float3 result = base * (L.keep * _7953);\n    float3 _7966 = fast::normalize(l + v);\n    int param = li;\n    float3 _7977 = fa_light_rgb(param, _688, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _7986 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _7966), 0.0);\n        float param_3 = _7986;\n        float param_4 = ndv;\n        result += ((L.sheen * _7977) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7986)) * _7986) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7966;\n        float param_8 = fast::max(dot(v, _7966), 0.0);\n        result += (_7977 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5587 = tdh / at;\n    float _5591 = bdh / ab;\n    float _5603 = ((_5587 * _5587) + (_5591 * _5591)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5603) * _5603);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5787 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5791 = fast::max(_5787 * 0.25, 1.0);\n    float _5813 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5817 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5813) * powr(sqrt(fast::max(1.0 - (_5813 * _5813), 0.0)), _5787)) * (_5787 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5817) * powr(sqrt(fast::max(1.0 - (_5817 * _5817), 0.0)), _5791)) * (_5791 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5864 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5877 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5943 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5943) * _5943);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5877 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5864);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5877;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5877 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5864, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5864));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4849 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4852 = _4849.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4852 * _4852, exp2((-9.27999973297119140625) * ndv)) * _4852) + _4849.y)) + _4849.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4280 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4287 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4294 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4300 = dot(bx.xyz, d);\n    float _4304 = dot(by.xyz, d);\n    float _4308 = dot(bz.xyz, d);\n    float _4314;\n    if (_4300 > 9.9999999747524270787835121154785e-07)\n    {\n        _4314 = (1.0 - _4280) / _4300;\n    }\n    else\n    {\n        float _4328;\n        if (_4300 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4328 = ((-1.0) - _4280) / _4300;\n        }\n        else\n        {\n            _4328 = 1000000015047466219876688855040.0;\n        }\n        _4314 = _4328;\n    }\n    float tx = _4314;\n    float _4345;\n    if (_4304 > 9.9999999747524270787835121154785e-07)\n    {\n        _4345 = (1.0 - _4287) / _4304;\n    }\n    else\n    {\n        float _4358;\n        if (_4304 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4358 = ((-1.0) - _4287) / _4304;\n        }\n        else\n        {\n            _4358 = 1000000015047466219876688855040.0;\n        }\n        _4345 = _4358;\n    }\n    float ty = _4345;\n    float _4374;\n    if (_4308 > 9.9999999747524270787835121154785e-07)\n    {\n        _4374 = (1.0 - _4294) / _4308;\n    }\n    else\n    {\n        float _4387;\n        if (_4308 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4387 = ((-1.0) - _4294) / _4308;\n        }\n        else\n        {\n            _4387 = 1000000015047466219876688855040.0;\n        }\n        _4374 = _4387;\n    }\n    float _4399 = tx;\n    float _4402 = (_4399 > 0.0) ? _4399 : 1000000015047466219876688855040.0;\n    tx = _4402;\n    float _4403 = ty;\n    float _4406 = (_4403 > 0.0) ? _4403 : 1000000015047466219876688855040.0;\n    ty = _4406;\n    float _4416 = fast::min(_4402, fast::min(_4406, (_4374 > 0.0) ? _4374 : 1000000015047466219876688855040.0));\n    if (_4416 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4432 = (fa_world_pos + (d * _4416)) - posw.xyz;\n    float3 _4437;\n    if (dot(_4432, _4432) > 1.0000000133514319600180897396058e-10)\n    {\n        _4437 = fast::normalize(_4432);\n    }\n    else\n    {\n        _4437 = d;\n    }\n    return _4437;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4112;\n    if (lv == 0)\n    {\n        _4112 = 0.0;\n    }\n    else\n    {\n        _4112 = res + 2.0;\n    }\n    float _4122;\n    if (lv == 0)\n    {\n        _4122 = 0.0;\n    }\n    else\n    {\n        _4122 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4112, _4122)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4168;\n    if (res > 64.5)\n    {\n        _4168 = 5.0;\n    }\n    else\n    {\n        _4168 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4183 = fast::clamp(rough, 0.0, 1.0) * (_4168 - 1.0);\n    int _4190 = int(fast::min(floor(_4183), _4168 - 2.0));\n    float _4195 = _4183 - float(_4190);\n    float3 param = d;\n    float2 _4199 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4190;\n    float2 param_4 = _4199;\n    float3 _4209 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4195 < 0.00200000009499490261077880859375)\n    {\n        return _4209;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4190 + 1;\n    float2 param_8 = _4199;\n    return mix(_4209, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4195));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _688, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4463 = (1.0 - _688.fa_rpa_tile.w) - _688.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4467 = _4463 > 0.0005000000237487256526947021484375;\n    bool _4474;\n    if (_4467)\n    {\n        _4474 = _688.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4474 = _4467;\n    }\n    if (_4474)\n    {\n        float _4480 = rough * rough;\n        float _4511 = 0.60000002384185791015625 * _4480;\n        outc = mix(mix(_688.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_688.fa_env_horizon.xyz, _688.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4480)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4511, 0.0500000007450580596923828125 + _4511, d.y))), ((_688.fa_env_sky.xyz + _688.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4480 * 0.60000002384185791015625)) * _4463;\n    }\n    float4 _4575;\n    float4 _4596;\n    float4 _4610;\n    float4 _4624;\n    float4 _4638;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _688.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4463;\n        bool _4565;\n        if (_4467)\n        {\n            _4565 = _688.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4565 = _4467;\n        }\n        bool run = _4565;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4575 = _688.fa_rpa_tile;\n            }\n            else\n            {\n                _4575 = _688.fa_rpb_tile;\n            }\n            origin = _4575.xy;\n            res = _4575.z;\n            wgt = _4575.w;\n            run = _4575.w > 0.0;\n            if (t == 1)\n            {\n                _4596 = _688.fa_rpa_pos;\n            }\n            else\n            {\n                _4596 = _688.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4610 = _688.fa_rpa_bx;\n            }\n            else\n            {\n                _4610 = _688.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4624 = _688.fa_rpa_by;\n            }\n            else\n            {\n                _4624 = _688.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4638 = _688.fa_rpa_bz;\n            }\n            else\n            {\n                _4638 = _688.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4596;\n                float4 param_2 = _4610;\n                float4 param_3 = _4624;\n                float4 param_4 = _4638;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_688);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _688, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5407 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5407, _5407) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5407), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5435;\n            if (L.aniso >= 0.0)\n            {\n                _5435 = L.b;\n            }\n            else\n            {\n                _5435 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5435, v), _5435), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5466 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5466.x) + (float3(L.f90) * _5466.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5536 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5536.x) + _5536.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _688, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _688)\n{\n    return fast::max(floor(_688.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _688)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _688).y;\n    }\n    return float2(_688.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _688, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6386 = fa_xm_size(param, _688);\n    int param_1 = k;\n    float2 _6390 = fa_xm_origin(param_1, _688);\n    float2 _6396 = (uv * _6386) - float2(0.5);\n    float2 _6399 = fract(_6396);\n    float2 _6402 = floor(_6396);\n    float2 param_2 = _6386;\n    float2 param_3 = _6390;\n    float2 param_4 = _6402;\n    float2 param_5 = _6386;\n    float2 param_6 = _6390;\n    float2 param_7 = _6402 + float2(1.0, 0.0);\n    float2 param_8 = _6386;\n    float2 param_9 = _6390;\n    float2 param_10 = _6402 + float2(0.0, 1.0);\n    float2 param_11 = _6386;\n    float2 param_12 = _6390;\n    float2 param_13 = _6402 + float2(1.0);\n    float3 _6444 = float3(_6399.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6444), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6444), float3(_6399.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _688, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6463 = fast::max(_688.fa_tr_b.w - 1.0, 0.0);\n    float _6467 = fast::clamp(lod, 0.0, _6463);\n    int _6471 = int(floor(_6467));\n    int param = _6471;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _688, fa_shadow_smp, fa_screen_tex);\n    float _6481 = float(_6471);\n    float _6482 = _6467 - _6481;\n    bool _6484 = _6482 > 0.001000000047497451305389404296875;\n    bool _6491;\n    if (_6484)\n    {\n        _6491 = _6481 < _6463;\n    }\n    else\n    {\n        _6491 = _6484;\n    }\n    if (_6491)\n    {\n        int param_2 = _6471 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _688, fa_shadow_smp, fa_screen_tex), float3(_6482));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _688, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6517 = fa_env_brdf(param, param_1);\n    float3 _6541 = ((float3(1.0) - fast::clamp((f0 * _6517.x) + (float3(f90) * _6517.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6541;\n    float _6547 = fast::max(s.thickness, 0.0);\n    bool _6552 = _6547 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6552)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6547);\n    }\n    bool _6577 = _688.fa_tr_a.w > 1.5;\n    bool _6583;\n    if (_6577)\n    {\n        _6583 = _688.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6583 = _6577;\n    }\n    bool _6590;\n    if (!_6583)\n    {\n        _6590 = _688.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6590 = _6583;\n    }\n    if (_6590)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6605 = float4(fa_world_pos, 1.0);\n    float _6610 = dot(_688.fa_ct_vpw, _6605);\n    float2 uv0 = float2(0.5);\n    if (_6610 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6628 = float2(dot(_688.fa_ct_vpx, _6605), dot(_688.fa_ct_vpy, _6605)) / float2(_6610);\n        float _6636;\n        if (_688.fa_ct_a.y > 0.5)\n        {\n            _6636 = (_6628.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6636 = 0.5 - (_6628.y * 0.5);\n        }\n        uv0 = float2((_6628.x * 0.5) + 0.5, _6636);\n    }\n    if (_688.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6657 = fa_xm_size(param_2, _688);\n        float2 _6665 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6657);\n        if (fa_screen_tex.read(uint2(int2(_6665)), 0).w > 0.5)\n        {\n            int _6685 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6708 = abs(dx) > _6685;\n                    bool _6716;\n                    if (!_6708)\n                    {\n                        _6716 = abs(dy) > _6685;\n                    }\n                    else\n                    {\n                        _6716 = _6708;\n                    }\n                    if (_6716)\n                    {\n                        continue;\n                    }\n                    float4 _6737 = fa_screen_tex.read(uint2(int2(fast::clamp(_6665 + float2(float(dx), float(dy)), float2(0.0), _6657 - float2(1.0)))), 0);\n                    if (_6737.w > 0.5)\n                    {\n                        acc += _6737.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6541 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6552)\n    {\n        float4 _6785 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6547), 1.0);\n        float _6790 = dot(_688.fa_ct_vpw, _6785);\n        uv = float2(0.5);\n        if (_6790 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6807 = float2(dot(_688.fa_ct_vpx, _6785), dot(_688.fa_ct_vpy, _6785)) / float2(_6790);\n            float _6815;\n            if (_688.fa_ct_a.y > 0.5)\n            {\n                _6815 = (_6807.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6815 = 0.5 - (_6807.y * 0.5);\n            }\n            uv = float2((_6807.x * 0.5) + 0.5, _6815);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_688.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _688, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2350)\n{\n    if (_2350.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3309 = int(_2350.fa_shadow_cfg.x + 0.5);\n    float _3319 = dot(world - _2350.fa_shadow_eye.xyz, _2350.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3324 = _3309 > 0;\n    bool _3333;\n    if (_3324)\n    {\n        int param = _3309 - 1;\n        _3333 = _3319 <= fa_shadow_split_at(param, _2350);\n    }\n    else\n    {\n        _3333 = _3324;\n    }\n    if (_3333)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3339 = _3309 > 1;\n        bool _3346;\n        if (_3339)\n        {\n            _3346 = _3319 > _2350.fa_shadow_split.x;\n        }\n        else\n        {\n            _3346 = _3339;\n        }\n        if (_3346)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3352 = _3309 > 2;\n        bool _3359;\n        if (_3352)\n        {\n            _3359 = _3319 > _2350.fa_shadow_split.y;\n        }\n        else\n        {\n            _3359 = _3352;\n        }\n        if (_3359)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3365 = _3309 > 3;\n        bool _3372;\n        if (_3365)\n        {\n            _3372 = _3319 > _2350.fa_shadow_split.z;\n        }\n        else\n        {\n            _3372 = _3365;\n        }\n        if (_3372)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8124 = int2(frag) & int2(3);\n    int _8127 = _8124.x;\n    int _8130 = _8124.y;\n    int _8131 = _8130 & 1;\n    int _8144 = _8130 >> 1;\n    return (float((4 * ((2 * ((_8127 & 1) ^ _8131)) + _8131)) + ((2 * ((_8127 >> 1) ^ _8144)) + _8144)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _688, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8167 = _688.fa_retro.z > 0.5;\n    if (_8167)\n    {\n        float3 param = c;\n        float3 _8172 = fa_linear_to_srgb(param);\n        c = _8172;\n    }\n    float _8177 = exp2(_688.fa_retro.x) - 1.0;\n    float _8182;\n    if (_688.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8182 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8182 = 0.5;\n    }\n    c = floor((c * _8177) + float3(_8182)) / float3(_8177);\n    if (_8167)\n    {\n        float3 param_2 = c;\n        float3 _8208 = fa_srgb_to_linear(param_2);\n        c = _8208;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _688 [[buffer(1)]], constant fa_shadows& _2350 [[buffer(7)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    fa_inst_load();\n    float3 _10443 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10443 = -_10443;\n    }\n    float2 param = in.fa_uv;\n    float2 _9708 = fa_retro_uv(param, _688, gl_FragCoord);\n    float3 _9718 = fast::normalize(_688.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _688, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10443, in.fa_world_tangent, _9708, in.fa_vertex_color, _9718, short(gl_FrontFacing) };\n    Surface _9726 = fa_standard_surface(param_2, _688, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10474 = _9726.albedo;\n    float _10475 = _9726.alpha;\n    float3 _10476 = _9726.normal;\n    float _10477 = _9726.metallic;\n    float _10478 = _9726.roughness;\n    float _10479 = _9726.occlusion;\n    float3 _10480 = _9726.emission;\n    float _10481 = _9726.clearcoat;\n    float _10482 = _9726.clearcoat_roughness;\n    float3 _10483 = _9726.sheen_color;\n    float _10484 = _9726.sheen_roughness;\n    float _10485 = _9726.anisotropy;\n    float _10486 = _9726.anisotropy_rotation;\n    float _10487 = _9726.specular;\n    float _10488 = _9726.ior;\n    float3 _10489 = _9726.specular_color;\n    float _10490 = _9726.transmission;\n    float _10491 = _9726.thickness;\n    float3 _10492 = _9726.attenuation_color;\n    float _10493 = _9726.attenuation_distance;\n    float _10494 = _9726.hair;\n    float _10495 = _9726.hair_shift;\n    float _10496 = _9726.hair_secondary_shift;\n    float3 _10497 = _9726.hair_secondary_color;\n    float _10498 = _9726.hair_wrap;\n    float2 _10499 = _9726.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10443, in.fa_world_tangent, _9708, in.fa_vertex_color, _9718, short(gl_FrontFacing) };\n    Surface param_4 = _9726;\n    surface(param_3, param_4, points);\n    _10474 = param_4.albedo;\n    _10475 = param_4.alpha;\n    _10476 = param_4.normal;\n    _10477 = param_4.metallic;\n    _10478 = param_4.roughness;\n    _10479 = param_4.occlusion;\n    _10480 = param_4.emission;\n    _10481 = param_4.clearcoat;\n    _10482 = param_4.clearcoat_roughness;\n    _10483 = param_4.sheen_color;\n    _10484 = param_4.sheen_roughness;\n    _10485 = param_4.anisotropy;\n    _10486 = param_4.anisotropy_rotation;\n    _10487 = param_4.specular;\n    _10488 = param_4.ior;\n    _10489 = param_4.specular_color;\n    _10490 = param_4.transmission;\n    _10491 = param_4.thickness;\n    _10492 = param_4.attenuation_color;\n    _10493 = param_4.attenuation_distance;\n    _10494 = param_4.hair;\n    _10495 = param_4.hair_shift;\n    _10496 = param_4.hair_secondary_shift;\n    _10497 = param_4.hair_secondary_color;\n    _10498 = param_4.hair_wrap;\n    _10499 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10443;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _688, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10474 = param_7;\n    _10476 = param_8;\n    if (_688.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488, _10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499 };\n        float3 param_10 = _10443;\n        fa_apply_weather(param_9, param_10, _688, in.fa_world_pos);\n        _10474 = param_9.albedo;\n        _10475 = param_9.alpha;\n        _10476 = param_9.normal;\n        _10477 = param_9.metallic;\n        _10478 = param_9.roughness;\n        _10479 = param_9.occlusion;\n        _10480 = param_9.emission;\n        _10481 = param_9.clearcoat;\n        _10482 = param_9.clearcoat_roughness;\n        _10483 = param_9.sheen_color;\n        _10484 = param_9.sheen_roughness;\n        _10485 = param_9.anisotropy;\n        _10486 = param_9.anisotropy_rotation;\n        _10487 = param_9.specular;\n        _10488 = param_9.ior;\n        _10489 = param_9.specular_color;\n        _10490 = param_9.transmission;\n        _10491 = param_9.thickness;\n        _10492 = param_9.attenuation_color;\n        _10493 = param_9.attenuation_distance;\n        _10494 = param_9.hair;\n        _10495 = param_9.hair_shift;\n        _10496 = param_9.hair_secondary_shift;\n        _10497 = param_9.hair_secondary_color;\n        _10498 = param_9.hair_wrap;\n        _10499 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_688.fa_emissive.w > 0.5)\n    {\n        result = _10474;\n    }\n    else\n    {\n        float3 _9778 = fast::normalize(_10476);\n        float _9785 = fast::clamp(_10477, 0.0, 1.0);\n        float _9789 = fast::clamp(_10478, 0.0500000007450580596923828125, 1.0);\n        float _9793 = _9789 * _9789;\n        float _9797 = _9793 * _9793;\n        float _9802 = fast::max(dot(_9778, _9718), 9.9999997473787516355514526367188e-05);\n        float _9808 = 1.0 - _9785;\n        float _9809 = fast::clamp(_10490, 0.0, 1.0) * _9808;\n        float3 _9818 = (_10474 * _9808) * (1.0 - _9809);\n        float3 _9825 = mix(float3(0.039999999105930328369140625), _10474, float3(_9785));\n        float3 f0 = _9825;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _10443, in.fa_world_tangent, _9708, in.fa_vertex_color, _9718, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488, _10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499 };\n        float3 param_13 = _9778;\n        float3 param_14 = _9718;\n        float param_15 = _9785;\n        float param_16 = _9789;\n        float3 param_17 = _9825;\n        FaLayers _9841 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _9778;\n        float3 lit = (fa_indirect_diffuse(param_18, _688, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _9818) * _10479;\n        if (_9841.on)\n        {\n            lit *= _9841.base_scale;\n        }\n        int _9863 = fa_cl_ndir + fa_cl_local;\n        float _9928;\n        for (int ln = 0; ln < _9863; ln++)\n        {\n            int param_19 = ln;\n            int _9876 = fa_cl_light(param_19, _688, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _9876;\n            if (fa_baked_keep(param_20, _688, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _9876;\n            float3 param_22 = in.fa_world_pos;\n            float3 param_23 = _10443;\n            LightSample _9892 = fa_light_shadowed(param_21, param_22, param_23, fa_rt_slope, _688, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2350, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _9900 = fast::max(dot(_9778, _9892.direction), 0.0);\n            float _9906 = _9892.attenuation * _9892.shadow;\n            float3 _9911 = fast::normalize(_9892.direction + _9718);\n            float _9916 = fast::max(dot(_9778, _9911), 0.0);\n            float _9921 = fast::max(dot(_9718, _9911), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9841.on)\n                {\n                    _9928 = _9841.f90;\n                }\n                else\n                {\n                    _9928 = 1.0;\n                }\n                int param_24 = _9876;\n                float3 param_25 = in.fa_world_pos;\n                float3 param_26 = _9778;\n                float3 param_27 = _9718;\n                float3 param_28 = _9818;\n                float3 param_29 = f0;\n                float param_30 = _9928;\n                float param_31 = _9789;\n                float param_32 = _9802;\n                float param_33 = _9906;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33, _688, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_9841.on)\n                {\n                    FaLayers param_34 = _9841;\n                    float3 param_35 = area;\n                    int param_36 = _9876;\n                    float3 param_37 = _9778;\n                    float3 param_38 = _9718;\n                    float3 param_39 = _9892.direction;\n                    float param_40 = _9802;\n                    float param_41 = _9906;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, _688, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9841.on)\n                {\n                    FaLayers param_42 = _9841;\n                    float3 param_43 = _9818;\n                    float3 param_44 = f0;\n                    float3 param_45 = _9778;\n                    float3 param_46 = _9718;\n                    float3 param_47 = _9892.direction;\n                    float3 param_48 = _9911;\n                    float param_49 = _9900;\n                    float param_50 = _9802;\n                    float param_51 = _9916;\n                    float param_52 = _9921;\n                    float param_53 = _9793;\n                    float param_54 = _9797;\n                    int param_55 = _9876;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55, _688, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _9906));\n                }\n                else\n                {\n                    float _10030 = ((_9916 * _9916) * (_9797 - 1.0)) + 1.0;\n                    int param_56 = _9876;\n                    lit += (((_9818 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _9921, 5.0))) * (((_9797 / ((3.1415927410125732421875 * _10030) * _10030)) * (0.5 / fast::max(mix((2.0 * _9900) * _9802, _9900 + _9802, _9793), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9900))) * (fa_light_rgb(param_56, _688, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_9900 * _9906));\n                }\n            }\n        }\n        FaLayers param_57 = _9841;\n        float3 param_58 = _9778;\n        float3 param_59 = _9718;\n        float3 param_60 = f0;\n        float param_61 = _9789;\n        float param_62 = _10479;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62, _688, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_9809 > 0.0)\n        {\n            float _10109;\n            if (_9841.on)\n            {\n                _10109 = _9841.f90;\n            }\n            else\n            {\n                _10109 = 1.0;\n            }\n            float _10117;\n            if (_9841.on)\n            {\n                _10117 = _9841.base_scale;\n            }\n            else\n            {\n                _10117 = 1.0;\n            }\n            Surface param_63 = Surface{ _10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488, _10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499 };\n            float3 param_64 = _9778;\n            float3 param_65 = _9718;\n            float param_66 = _9789;\n            float3 param_67 = f0;\n            float param_68 = _10109;\n            float param_69 = _10117;\n            float param_70 = _9809;\n            float param_71 = fa_tr_blend;\n            float3 _10141 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71, _688, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_71;\n            lit += _10141;\n        }\n        result = lit;\n    }\n    float3 _10148 = result;\n    float3 _10149 = _10148 + _10480;\n    result = _10149;\n    float3 param_72 = _10149;\n    float3 param_73 = in.fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73, _2350);\n    bool _10158 = _688.fa_fog.w > 0.0;\n    bool _10165;\n    if (!_10158)\n    {\n        _10165 = _688.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10165 = _10158;\n    }\n    if (_10165)\n    {\n        float3 _10174 = in.fa_world_pos - _688.fa_camera_pos.xyz;\n        float _10180 = dot(_10174, _688.fa_fog_c.xyz);\n        bool _10184 = _688.fa_fog_c.w > 0.5;\n        float _10185;\n        if (_10184)\n        {\n            _10185 = _10180;\n        }\n        else\n        {\n            _10185 = length(_10174);\n        }\n        float _10197 = _10185 - _688.fa_fog_b.x;\n        if (_10197 > 0.0)\n        {\n            float _10206 = _688.fa_fog.w * _10197;\n            float tau = _10206 * _10206;\n            if (_688.fa_fog_b.y > 0.0)\n            {\n                float _10222;\n                if (_10184)\n                {\n                    _10222 = in.fa_world_pos.y - (_688.fa_fog_c.y * _10180);\n                }\n                else\n                {\n                    _10222 = _688.fa_camera_pos.y;\n                }\n                float _10243 = mix(_10222, in.fa_world_pos.y, fast::clamp(_688.fa_fog_b.x / _10185, 0.0, 1.0));\n                float _10247 = in.fa_world_pos.y - _10243;\n                float _10252 = _10243 - _688.fa_fog_b.z;\n                float _10257 = in.fa_world_pos.y - _688.fa_fog_b.z;\n                bool _10260 = _10252 <= 0.0;\n                bool _10261 = !_10260;\n                bool _10267;\n                if (_10261)\n                {\n                    _10267 = _688.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10267 = _10260;\n                }\n                float _10268;\n                if (_10267)\n                {\n                    _10268 = _688.fa_fog_b.y;\n                }\n                else\n                {\n                    _10268 = _688.fa_fog_b.y * exp(-fast::min(_688.fa_fog_b.w * _10252, 80.0));\n                }\n                bool _10295;\n                if (_10261)\n                {\n                    _10295 = _688.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10295 = _10260;\n                }\n                float _10296;\n                if (_10295)\n                {\n                    _10296 = _688.fa_fog_b.y * _10252;\n                }\n                else\n                {\n                    _10296 = (_688.fa_fog_b.y * (1.0 - exp(-fast::min(_688.fa_fog_b.w * _10252, 80.0)))) / _688.fa_fog_b.w;\n                }\n                bool _10321 = _10257 <= 0.0;\n                bool _10328;\n                if (!_10321)\n                {\n                    _10328 = _688.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10328 = _10321;\n                }\n                float _10329;\n                if (_10328)\n                {\n                    _10329 = _688.fa_fog_b.y * _10257;\n                }\n                else\n                {\n                    _10329 = (_688.fa_fog_b.y * (1.0 - exp(-fast::min(_688.fa_fog_b.w * _10257, 80.0)))) / _688.fa_fog_b.w;\n                }\n                float _10356;\n                if (abs(_10247) < 0.001000000047497451305389404296875)\n                {\n                    _10356 = _10268;\n                }\n                else\n                {\n                    _10356 = (_10329 - _10296) / _10247;\n                }\n                tau += (_10197 * fast::max(_10356, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_688.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10185 - _688.fa_retro_b.x) / fast::max(_688.fa_retro_b.y - _688.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _688.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10409 = 1.0 - fa_tr_blend;\n        result /= float3(_10409);\n        _10475 *= _10409;\n    }\n    if (_688.fa_retro.x > 0.0)\n    {\n        float3 param_74 = result;\n        float3 _10426 = fa_retro_depth(param_74, _688, gl_FragCoord);\n        result = _10426;\n    }\n    out.fa_frag_color = float4(result, _10475);\n    return out;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "msl_buffer_n": 0
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_340",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_688",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2350",
            "msl_buffer_n": 7
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 10
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 11
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _340, thread uint& gl_VertexIndex)\n{\n    int _343 = int(_340.fa_skin_info.y);\n    if (_343 < 0)\n    {\n        return;\n    }\n    int param = _343;\n    float4 _352 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _358 = min(int(_352.x), 64);\n    int _362 = int(_352.y);\n    int _367 = max(int(_352.z), 1);\n    int _371 = int(_352.w);\n    int _374 = _371 & 1;\n    int _375 = 1 + _374;\n    int _379 = _375 + ((_371 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _362)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _418;\n    for (int i = 0; i < _358; i++)\n    {\n        int param_1 = (_343 + 1) + (i >> 1);\n        float4 _413 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _418 = _413.xy;\n        }\n        else\n        {\n            _418 = _413.zw;\n        }\n        int _436 = ((int(_418.x) * _362) + int(gl_VertexIndex)) * _379;\n        int param_2 = _436;\n        int param_3 = _367;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _418.y);\n        if (shading)\n        {\n            if (_374 != 0)\n            {\n                int param_4 = _436 + 1;\n                int param_5 = _367;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _418.y);\n            }\n            if ((_371 & 2) != 0)\n            {\n                int param_6 = _436 + _375;\n                int param_7 = _367;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _418.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _495 = tangent;\n    float3 _497 = _495.xyz + dt;\n    tangent.x = _497.x;\n    tangent.y = _497.y;\n    tangent.z = _497.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _340, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _340, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _82)\n{\n    float3 _227 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _227) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_227 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * _82.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _167 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _181;\n    if (!_167)\n    {\n        _181 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _181 = _167;\n    }\n    if (_181)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _82)\n{\n    bool _90 = _82.fa_retro.x > 0.0;\n    bool _98;\n    if (_90)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _90;\n    }\n    if (_98)\n    {\n        float2 _112 = float2(_82.fa_retro.x * _82.fa_retro.y, _82.fa_retro.x) * 0.5;\n        float4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        float2 _128 = (floor(((_113.xy / float2(_116)) * _112) + float2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _82)\n{\n    float2 _140;\n    if (_82.fa_retro.z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _82, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _529 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _82);\n    float2 _640 = _529.uv;\n    VertexData param_6 = _529;\n    vertex0(param_6, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _640 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _82.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _562 = fa_retro_snap(param_7, _82);\n    float2 param_8 = _640;\n    float4 param_9 = _562;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _82);\n    gl_Position = _562;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _82 [[buffer(0)]], constant fa_skin& _340 [[buffer(3)]], constant fa_inst_base& _601 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _340, gl_VertexIndex);\n    float4x4 param_3 = _601.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _82, fa_vs_points, gl_InstanceIndex, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_82",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_340",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_601",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_688",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2350",
            "msl_buffer_n": 7
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 10
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 11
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
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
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
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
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
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _321)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_321.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _351 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _351;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _351 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _351 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69)\n{\n    float3 _214 = cross(model[1].xyz, model[2].xyz);\n    float _217 = (dot(model[0].xyz, _214) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_214 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _217, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _217), texcoord0 * _69.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _154 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _168;\n    if (!_154)\n    {\n        _168 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _168 = _154;\n    }\n    if (_168)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _69)\n{\n    bool _77 = _69.fa_retro.x > 0.0;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        float2 _99 = float2(_69.fa_retro.x * _69.fa_retro.y, _69.fa_retro.x) * 0.5;\n        float4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        float2 _115 = (floor(((_100.xy / float2(_103)) * _99) + float2(0.5)) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _69)\n{\n    float2 _127;\n    if (_69.fa_retro.z > 0.5)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _445 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _69);\n    float2 _553 = _445.uv;\n    VertexData param_6 = _445;\n    vertex0(param_6, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _553 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _69.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _478 = fa_retro_snap(param_7, _69);\n    float2 param_8 = _553;\n    float4 param_9 = _478;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _69);\n    gl_Position = _478;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _69 [[buffer(0)]], constant fa_skin& _321 [[buffer(3)]], constant fa_inst_base& _496 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(_321.fa_skin_info.w);\n    float4x4 _510 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _321);\n    float4x4 param_3 = _496.fa_base_model * _510;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _69, fa_vs_points, gl_InstanceIndex, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_321",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_496",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_688",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2350",
            "msl_buffer_n": 7
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 10
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 11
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
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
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
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _340, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _469 = int(_340.fa_skin_info.y);\n    if (_469 < 0)\n    {\n        return;\n    }\n    int param = _469;\n    float4 _478 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _484 = min(int(_478.x), 64);\n    int _488 = int(_478.y);\n    int _493 = max(int(_478.z), 1);\n    int _497 = int(_478.w);\n    int _500 = _497 & 1;\n    int _501 = 1 + _500;\n    int _505 = _501 + ((_497 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _488)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _544;\n    for (int i = 0; i < _484; i++)\n    {\n        int param_1 = (_469 + 1) + (i >> 1);\n        float4 _539 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _544 = _539.xy;\n        }\n        else\n        {\n            _544 = _539.zw;\n        }\n        int _562 = ((int(_544.x) * _488) + int(gl_VertexIndex)) * _505;\n        int param_2 = _562;\n        int param_3 = _493;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _544.y);\n        if (shading)\n        {\n            if (_500 != 0)\n            {\n                int param_4 = _562 + 1;\n                int param_5 = _493;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _544.y);\n            }\n            if ((_497 & 2) != 0)\n            {\n                int param_6 = _562 + _501;\n                int param_7 = _493;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _544.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _621 = tangent;\n    float3 _623 = _621.xyz + dt;\n    tangent.x = _623.x;\n    tangent.y = _623.y;\n    tangent.z = _623.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _340, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _340, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _340)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_340.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _370 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _370;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _370 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _370 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _88)\n{\n    float3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * _88.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _173 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _187;\n    if (!_173)\n    {\n        _187 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _187 = _173;\n    }\n    if (_187)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _88)\n{\n    bool _96 = _88.fa_retro.x > 0.0;\n    bool _104;\n    if (_96)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _96;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_88.fa_retro.x * _88.fa_retro.y, _88.fa_retro.x) * 0.5;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / float2(_122)) * _118) + float2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _88)\n{\n    float2 _146;\n    if (_88.fa_retro.z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _88, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _88);\n    float2 _778 = _655.uv;\n    VertexData param_6 = _655;\n    vertex0(param_6, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _778 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _88.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _688 = fa_retro_snap(param_7, _88);\n    float2 param_8 = _778;\n    float4 param_9 = _688;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _88);\n    gl_Position = _688;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _88 [[buffer(0)]], constant fa_skin& _340 [[buffer(3)]], constant fa_inst_base& _727 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _340, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(_340.fa_skin_info.w);\n    float4x4 _740 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _340);\n    float4x4 param_6 = _727.fa_base_model * _740;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _88, fa_vs_points, gl_InstanceIndex, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_88",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_340",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_727",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_688",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2350",
            "msl_buffer_n": 7
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "fa_shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fa_probe_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "texture": {
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 25,
              "stage": "fragment",
              "name": "fa_light_atlas",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
            }
          },
          {
            "texture": {
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 10
            }
          },
          {
            "texture": {
              "slot": 28,
              "stage": "fragment",
              "name": "fa_screen_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 11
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
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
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
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 10
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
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
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _69)\n{\n    return _69.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _69.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _159 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _173;\n    if (!_159)\n    {\n        _173 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _173 = _159;\n    }\n    if (_173)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _69)\n{\n    bool _77 = _69.fa_retro.x > 0.0;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        float2 _99 = float2(_69.fa_retro.x * _69.fa_retro.y, _69.fa_retro.x) * 0.5;\n        float4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        float2 _115 = (floor(((_100.xy / float2(_103)) * _99) + float2(0.5)) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _69)\n{\n    float2 _127;\n    if (_69.fa_retro.z > 0.5)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _69, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _297, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _301;\n    if (has_prev)\n    {\n        _301 = _297.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _301 = has_prev;\n    }\n    fa_vtime = fa_time_now(_69);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _316 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _69);\n    float2 _515 = _316.uv;\n    VertexData param_6 = _316;\n    vertex0(param_6, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _515 = param_6.uv;\n    float4 _331 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _69.fa_view_proj * _331;\n    float4 _352 = fa_retro_snap(param_7, _69);\n    float2 param_8 = _515;\n    float4 param_9 = _352;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _69);\n    fa_pre_depth = -(_69.fa_light_vp * _331).z;\n    fa_pre_r0 = float3(_69.fa_light_vp[0].x, _69.fa_light_vp[1].x, _69.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_69.fa_light_vp[0].y, _69.fa_light_vp[1].y, _69.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_69.fa_light_vp[0].z, _69.fa_light_vp[1].z, _69.fa_light_vp[2].z);\n    gl_Position = _352;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_301)\n    {\n        fa_vtime.x = _297.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _69);\n        vertex0(param_16, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n        fa_vel_cur = float3((_297.fa_vel_vp * _331).xyw);\n        fa_vel_prev = float3((_297.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _69 [[buffer(0)]], constant fa_vel_params& _297 [[buffer(2)]], constant fa_inst_base& _470 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _470.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _69, fa_vs_points, gl_InstanceIndex, fa_vs_extra, _297, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _212, thread float4& gl_FragCoord)\n{\n    float2 _217;\n    if (_212.fa_retro_b.z > 0.5)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _61;\n    if (bool(i.front_facing))\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = fast::normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = fast::normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (bool(i.front_facing))\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _212, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_212.fa_env_horizon.w));\n    float param = _212.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _270 = fa_tex_fix(param_2, param_3);\n    float4 _955 = base_t;\n    _955.x = _270.x;\n    _955.y = _270.y;\n    _955.z = _270.z;\n    base_t = _955;\n    float4 _285 = (_955 * _212.fa_base_color) * i.vertex_color;\n    float3 _898 = i.world_normal;\n    float2 _921 = float2(0.0);\n    if (_212.fa_maps.z > 0.5)\n    {\n        float param_4 = _212.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_212.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _323 = fa_tex_fix(param_6, param_7);\n        float3 m = (_323 * 2.0) - float3(1.0);\n        bool _331 = _212.fa_layers_f.w > 0.5;\n        bool _338;\n        if (_331)\n        {\n            _338 = _212.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _338 = _331;\n        }\n        if (_338)\n        {\n            _921 = m.xy;\n        }\n        else\n        {\n            float3 _347 = m;\n            float2 _349 = _347.xy * _212.fa_maps.x;\n            float3 _963 = _347;\n            _963.x = _349.x;\n            _963.y = _349.y;\n            m = _963;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _963;\n            _898 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_212.fa_env_horizon.w));\n    float param_10 = _212.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _380 = fa_tex_fix(param_12, param_13);\n    float4 _966 = mrt;\n    _966.x = _380.x;\n    _966.y = _380.y;\n    _966.z = _380.z;\n    mrt = _966;\n    float4 _412 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_212.fa_env_horizon.w));\n    float param_14 = _212.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _412.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _424 = fa_tex_fix(param_16, param_17);\n    float param_18 = _212.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_212.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _456 = fa_tex_fix(param_20, param_21);\n    float _903 = _212.fa_layers_a.x;\n    float _904 = _212.fa_layers_a.y;\n    float _907 = _212.fa_layers_a.z;\n    float _906 = _212.fa_layers_b.w;\n    float _909 = _212.fa_layers_c.x;\n    if (_212.fa_layers_c.z > 0.5)\n    {\n        if (mod(_212.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _903 *= _424.y;\n            _904 *= _424.z;\n            _906 *= _412.w;\n        }\n        if (_212.fa_layers_c.z > 1.5)\n        {\n            _907 *= mrt.x;\n            _909 *= mrt.w;\n        }\n    }\n    return Surface{ _285.xyz, _285.w, _898, fast::clamp(_212.fa_pbr.x * _380.z, 0.0, 1.0), fast::clamp(_212.fa_pbr.y * _380.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_212.fa_maps.y * (_424.x - 1.0)), _212.fa_emissive.xyz + (_212.fa_model_emissive.xyz * _456), _903, _904, _212.fa_layers_b.xyz, _906, _907, _212.fa_layers_a.w, _909, _212.fa_layers_c.y, _212.fa_layers_d.xyz, _212.fa_tr_a.x, _212.fa_tr_a.y, _212.fa_tr_b.xyz, _212.fa_tr_a.z, _212.fa_layers_e.x, _212.fa_layers_e.y, _212.fa_layers_e.z, _212.fa_layers_f.xyz, _212.fa_layers_e.w, _921 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _212 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    fa_inst_load();\n    float3 _769 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _769 = -_769;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _212, gl_FragCoord);\n    float3 _626 = fast::normalize(_212.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _769, in.fa_world_tangent, _616, in.fa_vertex_color, _626, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _769, in.fa_world_tangent, _616, in.fa_vertex_color, _626, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _212, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, points);\n    float3 _641 = fast::normalize(param_3.normal);\n    float3 _656 = fast::normalize(float3(dot(in.fa_pre_r0, _641), dot(in.fa_pre_r1, _641), dot(in.fa_pre_r2, _641)));\n    float _668 = _656.z;\n    float2 e = _656.xy / float2((abs(_656.x) + abs(_656.y)) + abs(_668));\n    if (_668 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _711 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _718;\n    if (_711)\n    {\n        _718 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
            "msl_buffer_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_297",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_470",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "msl_buffer_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          }
        ],
        "samplers": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex)\n{\n    int _357 = int(_354.fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _376)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _432;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _427 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _432 = _427.xy;\n        }\n        else\n        {\n            _432 = _427.zw;\n        }\n        int _450 = ((int(_432.x) * _376) + int(gl_VertexIndex)) * _393;\n        int param_2 = _450;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _432.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _450 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _432.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _450 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _432.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _509 = tangent;\n    float3 _511 = _509.xyz + dt;\n    tangent.x = _511.x;\n    tangent.y = _511.y;\n    tangent.z = _511.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _93)\n{\n    return _93.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _242) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _182 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _196;\n    if (!_182)\n    {\n        _196 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _196 = _182;\n    }\n    if (_196)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _100 = _93.fa_retro.x > 0.0;\n    bool _108;\n    if (_100)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _100;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / float2(_126)) * _122) + float2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _150;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _93, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _536, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _540;\n    if (has_prev)\n    {\n        _540 = _536.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _540 = has_prev;\n    }\n    fa_vtime = fa_time_now(_93);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _555 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float2 _769 = _555.uv;\n    VertexData param_6 = _555;\n    vertex0(param_6, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _769 = param_6.uv;\n    float4 _570 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _93.fa_view_proj * _570;\n    float4 _591 = fa_retro_snap(param_7, _93);\n    float2 param_8 = _769;\n    float4 param_9 = _591;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _93);\n    fa_pre_depth = -(_93.fa_light_vp * _570).z;\n    fa_pre_r0 = float3(_93.fa_light_vp[0].x, _93.fa_light_vp[1].x, _93.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_93.fa_light_vp[0].y, _93.fa_light_vp[1].y, _93.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_93.fa_light_vp[0].z, _93.fa_light_vp[1].z, _93.fa_light_vp[2].z);\n    gl_Position = _591;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_540)\n    {\n        fa_vtime.x = _536.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _93);\n        vertex0(param_16, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n        fa_vel_cur = float3((_536.fa_vel_vp * _570).xyw);\n        fa_vel_prev = float3((_536.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_vel_params& _536 [[buffer(2)]], constant fa_skin& _354 [[buffer(3)]], constant fa_inst_base& _729 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex);\n    float4x4 param_3 = _729.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _93, fa_vs_points, gl_InstanceIndex, fa_vs_extra, _536, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_354",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_536",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_729",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "msl_buffer_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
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
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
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
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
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
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _336)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_336.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _365 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _365;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _365 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _365 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _81)\n{\n    return _81.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _81)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _230) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _81.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _170 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _184;\n    if (!_170)\n    {\n        _184 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _184 = _170;\n    }\n    if (_184)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _81)\n{\n    bool _88 = _81.fa_retro.x > 0.0;\n    bool _96;\n    if (_88)\n    {\n        _96 = p.w > 0.0;\n    }\n    else\n    {\n        _96 = _88;\n    }\n    if (_96)\n    {\n        float2 _110 = float2(_81.fa_retro.x * _81.fa_retro.y, _81.fa_retro.x) * 0.5;\n        float4 _111 = p;\n        float _114 = p.w;\n        float _125 = p.w;\n        float2 _126 = (floor(((_111.xy / float2(_114)) * _110) + float2(0.5)) / _110) * _125;\n        p.x = _126.x;\n        p.y = _126.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _81)\n{\n    float2 _138;\n    if (_81.fa_retro.z > 0.5)\n    {\n        _138 = uv * p.w;\n    }\n    else\n    {\n        _138 = uv;\n    }\n    return _138;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _81, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _452, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _456;\n    if (has_prev)\n    {\n        _456 = _452.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _456 = has_prev;\n    }\n    fa_vtime = fa_time_now(_81);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _81);\n    float2 _678 = _471.uv;\n    VertexData param_6 = _471;\n    vertex0(param_6, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _678 = param_6.uv;\n    float4 _486 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _81.fa_view_proj * _486;\n    float4 _507 = fa_retro_snap(param_7, _81);\n    float2 param_8 = _678;\n    float4 param_9 = _507;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _81);\n    fa_pre_depth = -(_81.fa_light_vp * _486).z;\n    fa_pre_r0 = float3(_81.fa_light_vp[0].x, _81.fa_light_vp[1].x, _81.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_81.fa_light_vp[0].y, _81.fa_light_vp[1].y, _81.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_81.fa_light_vp[0].z, _81.fa_light_vp[1].z, _81.fa_light_vp[2].z);\n    gl_Position = _507;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_456)\n    {\n        fa_vtime.x = _452.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _81);\n        vertex0(param_16, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n        fa_vel_cur = float3((_452.fa_vel_vp * _486).xyw);\n        fa_vel_prev = float3((_452.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _81 [[buffer(0)]], constant fa_vel_params& _452 [[buffer(2)]], constant fa_skin& _336 [[buffer(3)]], constant fa_inst_base& _620 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(_336.fa_skin_info.w);\n    float4x4 _634 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _336);\n    float4x4 param_3 = _620.fa_base_model * _634;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _81, fa_vs_points, gl_InstanceIndex, fa_vs_extra, _452, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_81",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_336",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_452",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_620",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "msl_buffer_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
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
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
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
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _354, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _482 = int(_354.fa_skin_info.y);\n    if (_482 < 0)\n    {\n        return;\n    }\n    int param = _482;\n    float4 _491 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _497 = min(int(_491.x), 64);\n    int _501 = int(_491.y);\n    int _506 = max(int(_491.z), 1);\n    int _510 = int(_491.w);\n    int _513 = _510 & 1;\n    int _514 = 1 + _513;\n    int _518 = _514 + ((_510 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _501)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _557;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (_482 + 1) + (i >> 1);\n        float4 _552 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _557 = _552.xy;\n        }\n        else\n        {\n            _557 = _552.zw;\n        }\n        int _575 = ((int(_557.x) * _501) + int(gl_VertexIndex)) * _518;\n        int param_2 = _575;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _557.y);\n        if (shading)\n        {\n            if (_513 != 0)\n            {\n                int param_4 = _575 + 1;\n                int param_5 = _506;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _557.y);\n            }\n            if ((_510 & 2) != 0)\n            {\n                int param_6 = _575 + _514;\n                int param_7 = _506;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _557.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _634 = tangent;\n    float3 _636 = _634.xyz + dt;\n    tangent.x = _636.x;\n    tangent.y = _636.y;\n    tangent.z = _636.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _354, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _354, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _354)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_354.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _383 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _383;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _383 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _383 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _99)\n{\n    return _99.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _99)\n{\n    float3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _99.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _188 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _202;\n    if (!_188)\n    {\n        _202 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _202 = _188;\n    }\n    if (_202)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _99)\n{\n    bool _106 = _99.fa_retro.x > 0.0;\n    bool _114;\n    if (_106)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _106;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_99.fa_retro.x * _99.fa_retro.y, _99.fa_retro.x) * 0.5;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / float2(_132)) * _128) + float2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _99)\n{\n    float2 _156;\n    if (_99.fa_retro.z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _99, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _661, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _665;\n    if (has_prev)\n    {\n        _665 = _661.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _665 = has_prev;\n    }\n    fa_vtime = fa_time_now(_99);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _680 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _99);\n    float2 _902 = _680.uv;\n    VertexData param_6 = _680;\n    vertex0(param_6, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    _902 = param_6.uv;\n    float4 _695 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _99.fa_view_proj * _695;\n    float4 _716 = fa_retro_snap(param_7, _99);\n    float2 param_8 = _902;\n    float4 param_9 = _716;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _99);\n    fa_pre_depth = -(_99.fa_light_vp * _695).z;\n    fa_pre_r0 = float3(_99.fa_light_vp[0].x, _99.fa_light_vp[1].x, _99.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_99.fa_light_vp[0].y, _99.fa_light_vp[1].y, _99.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_99.fa_light_vp[0].z, _99.fa_light_vp[1].z, _99.fa_light_vp[2].z);\n    gl_Position = _716;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_665)\n    {\n        fa_vtime.x = _661.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _99);\n        vertex0(param_16, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n        fa_vel_cur = float3((_661.fa_vel_vp * _695).xyw);\n        fa_vel_prev = float3((_661.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _99 [[buffer(0)]], constant fa_vel_params& _661 [[buffer(2)]], constant fa_skin& _354 [[buffer(3)]], constant fa_inst_base& _849 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _354, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(_354.fa_skin_info.w);\n    float4x4 _862 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _354);\n    float4x4 param_6 = _849.fa_base_model * _862;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _99, fa_vs_points, gl_InstanceIndex, fa_vs_extra, _661, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_99",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_354",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_661",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_849",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
            "msl_buffer_n": 1
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 0,
              "stage": "fragment",
              "name": "fa_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "fa_normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 1
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "fa_mr_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 2
            }
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "fa_occlusion_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 3
            }
          },
          {
            "texture": {
              "slot": 5,
              "stage": "fragment",
              "name": "fa_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 4
            }
          },
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          },
          {
            "storage_buffer": {
              "slot": 19,
              "stage": "fragment",
              "size": 32,
              "align": 16,
              "struct_name": "fa_points_buf",
              "inst_name": "points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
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
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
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
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 0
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
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _176)\n{\n    float3 _118 = cross(model[1].xyz, model[2].xyz);\n    float _122 = (dot(model[0].xyz, _118) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_118 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _122, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _122), texcoord0 * _176.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _57 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _72;\n    if (!_57)\n    {\n        _72 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _72 = _57;\n    }\n    if (_72)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _176 [[buffer(0)]], constant fa_inst_base& _202 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _202.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _176);\n    vertex0(param_6, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _176.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
      "fs": "#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nfragment main0_out main0(float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    out.fa_frag_color = float4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_176",
            "msl_buffer_n": 0
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_202",
            "msl_buffer_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
            }
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _263, thread uint& gl_VertexIndex)\n{\n    int _266 = int(_263.fa_skin_info.y);\n    if (_266 < 0)\n    {\n        return;\n    }\n    int param = _266;\n    float4 _275 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _281 = min(int(_275.x), 64);\n    int _285 = int(_275.y);\n    int _290 = max(int(_275.z), 1);\n    int _294 = int(_275.w);\n    int _297 = _294 & 1;\n    int _298 = 1 + _297;\n    int _302 = _298 + ((_294 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _285)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _341;\n    for (int i = 0; i < _281; i++)\n    {\n        int param_1 = (_266 + 1) + (i >> 1);\n        float4 _336 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _341 = _336.xy;\n        }\n        else\n        {\n            _341 = _336.zw;\n        }\n        int _359 = ((int(_341.x) * _285) + int(gl_VertexIndex)) * _302;\n        int param_2 = _359;\n        int param_3 = _290;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _341.y);\n        if (shading)\n        {\n            if (_297 != 0)\n            {\n                int param_4 = _359 + 1;\n                int param_5 = _290;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _341.y);\n            }\n            if ((_294 & 2) != 0)\n            {\n                int param_6 = _359 + _298;\n                int param_7 = _290;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _341.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _418 = tangent;\n    float3 _420 = _418.xyz + dt;\n    tangent.x = _420.x;\n    tangent.y = _420.y;\n    tangent.z = _420.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _263, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _263, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _200)\n{\n    float3 _142 = cross(model[1].xyz, model[2].xyz);\n    float _146 = (dot(model[0].xyz, _142) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_142 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _146, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _146), texcoord0 * _200.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _81 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _96;\n    if (!_81)\n    {\n        _96 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _96 = _81;\n    }\n    if (_96)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _200 [[buffer(0)]], constant fa_skin& _263 [[buffer(3)]], constant fa_inst_base& _442 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _263, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = _442.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _200);\n    vertex0(param_9, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _200.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_200",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_263",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_442",
            "msl_buffer_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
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
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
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
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _244)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_244.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _274 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _274;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _274 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _274 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _187)\n{\n    float3 _129 = cross(model[1].xyz, model[2].xyz);\n    float _133 = (dot(model[0].xyz, _129) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_129 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _133, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _133), texcoord0 * _187.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _68 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _83;\n    if (!_68)\n    {\n        _83 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _83 = _68;\n    }\n    if (_83)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _187 [[buffer(0)]], constant fa_skin& _244 [[buffer(3)]], constant fa_inst_base& _358 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(_244.fa_skin_info.w);\n    float4x4 _373 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _244);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param_3 = _358.fa_base_model * _373;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _187);\n    vertex0(param_9, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _187.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_187",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_244",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_358",
            "msl_buffer_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _263)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_263.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _293 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _293;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _293 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _293 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _263, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _392 = int(_263.fa_skin_info.y);\n    if (_392 < 0)\n    {\n        return;\n    }\n    int param = _392;\n    float4 _401 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _407 = min(int(_401.x), 64);\n    int _411 = int(_401.y);\n    int _416 = max(int(_401.z), 1);\n    int _420 = int(_401.w);\n    int _423 = _420 & 1;\n    int _424 = 1 + _423;\n    int _428 = _424 + ((_420 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _411)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _467;\n    for (int i = 0; i < _407; i++)\n    {\n        int param_1 = (_392 + 1) + (i >> 1);\n        float4 _462 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _411) + int(gl_VertexIndex)) * _428;\n        int param_2 = _485;\n        int param_3 = _416;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _467.y);\n        if (shading)\n        {\n            if (_423 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _416;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _467.y);\n            }\n            if ((_420 & 2) != 0)\n            {\n                int param_6 = _485 + _424;\n                int param_7 = _416;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _544 = tangent;\n    float3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _263, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _263, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _206)\n{\n    float3 _148 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _148) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_148 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _206.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _87 = fa_vs_points.data[int(gl_InstanceIndex)].pos.w < 0.5;\n    bool _102;\n    if (!_87)\n    {\n        _102 = ((device float*)&fa_vs_extra.data[int(gl_InstanceIndex)].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _102 = _87;\n    }\n    if (_102)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[int(gl_InstanceIndex)].pos.xyz;\n    v.color = fa_vs_points.data[int(gl_InstanceIndex)].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _206 [[buffer(0)]], constant fa_skin& _263 [[buffer(3)]], constant fa_inst_base& _568 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(_263.fa_skin_info.w);\n    float4x4 _583 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _263);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _263, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = _568.fa_base_model * _583;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _206);\n    vertex0(param_12, fa_vs_points, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _206.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_206",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_263",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_568",
            "msl_buffer_n": 6
          }
        ],
        "views": [
          {
            "storage_buffer": {
              "slot": 16,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_extra_buf",
              "inst_name": "fa_vs_extra",
              "inner_struct_name": "extra_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
              "stage": "vertex",
              "size": 32,
              "align": 16,
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 9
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
          },
          {
            "texture": {
              "slot": 31,
              "stage": "vertex",
              "name": "fa_morph_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 1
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
            "stage": "vertex",
            "name": "fa_morph_tex_fa_pal_smp",
            "view_name": "fa_morph_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 31,
            "sampler_slot": 11
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
