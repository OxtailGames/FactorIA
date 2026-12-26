{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "b08eda4ce4e93a2ecd4b2179d3374bcce0a0ff7afcab0ef3c778db4304328105",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "buffers": [
    {
      "name": "points",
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
    }
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points)\n{\n    bool _169 = _62.fa_stereo.x > 0.5;\n    int _171;\n    if (_169)\n    {\n        _171 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _171 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_171].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_171].pos.xyz;\n    int _201;\n    if (_169)\n    {\n        _201 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _201 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_201].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _108;\n    if (_100)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _100;\n    }\n    if (_108)\n    {\n        float2 _121 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _122 = p;\n        float _125 = p.w;\n        float _136 = p.w;\n        float2 _137 = (floor(((_122.xy / float2(_125)) * _121) + float2(0.5)) / _121) * _136;\n        p.x = _137.x;\n        p.y = _137.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _149;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _149 = uv * p.w;\n    }\n    else\n    {\n        _149 = uv;\n    }\n    return _149;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _326 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float2 _452 = _326.uv;\n    VertexData param_6 = _326;\n    vertex0(param_6, _62, gl_InstanceIndex, fa_vs_points);\n    _452 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _355 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _355;\n    float4 param_7 = _355;\n    float4 _358 = fa_retro_snap(param_7, _62);\n    clip = _358;\n    float2 param_8 = _452;\n    float4 param_9 = _358;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _377 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _475 = clip;\n        inside = _475.w + (_377 * _475.x);\n        _475.x = (0.5 * _475.x) + ((0.5 * _377) * _475.w);\n        clip = _475;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], constant fa_inst_base& _407 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _407.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, fa_vs_points, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nconstant spvUnsafeArray<float, 63> _5022 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _715, thread float4& gl_FragCoord)\n{\n    float2 _8246;\n    if (_715.fa_retro_b.z > 0.5)\n    {\n        _8246 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8246 = uv;\n    }\n    return _8246;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1676 = _715.fa_cl_info.x < 0.0;\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = _715.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    bool _1691;\n    if (!_1683)\n    {\n        _1691 = _715.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1691 = _1683;\n    }\n    bool _1698;\n    if (!_1691)\n    {\n        _1698 = _715.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1698 = _1691;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = _715.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    if (_1705)\n    {\n        return float4(0.0);\n    }\n    float4 _1715 = float4(world_pos, 1.0);\n    float _1721 = dot(_715.fa_cl_vpw, _1715);\n    if (!(_1721 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1743 = float2(dot(_715.fa_cl_vpx, _1715), dot(_715.fa_cl_vpy, _1715)) / float2(_1721);\n    int _1747 = int(_715.fa_cl_grid.x);\n    int _1751 = int(_715.fa_cl_grid.y);\n    int param = (int(_715.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_715.fa_cl_fwd.xyz, world_pos) + _715.fa_cl_fwd.w, _715.fa_cl_grid.w) / _715.fa_cl_grid.w) * _715.fa_cl_grid.z)), 0, int(_715.fa_cl_info.y) - 1) * _1751) + clamp(int(floor(((_1743.y * 0.5) + 0.5) * _715.fa_cl_grid.y)), 0, _1751 - 1)) * _1747)) + clamp(int(floor(((_1743.x * 0.5) + 0.5) * _715.fa_cl_grid.x)), 0, _1747 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1827 = fa_cluster_texel(param, _715, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1827.x), int(_1827.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6990 = dot(_715.fa_ct_fwd.xyz, world_pos) + _715.fa_ct_fwd.w;\n    float _6993 = fwidth(_6990);\n    bool _6996 = _715.fa_ct_b.y > 0.5;\n    bool _7003;\n    if (!_6996)\n    {\n        _7003 = _715.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7003 = _6996;\n    }\n    if (_7003)\n    {\n        fa_rt_slope = fast::min(1.5 * _6993, 0.100000001490116119384765625 * _6990);\n    }\n    fa_cl_ndir = int(_715.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7019 = fa_cluster_lookup(param, _715, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7019.x;\n    fa_cl_local = _7019.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8230 = fa_linear_to_srgb(param);\n        c = _8230;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8238 = fa_srgb_to_linear(param_1);\n            c = _8238;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _598;\n    if (bool(i.front_facing))\n    {\n        _598 = i.world_normal;\n    }\n    else\n    {\n        _598 = -i.world_normal;\n    }\n    float3 _622 = fast::normalize(i.world_tangent.xyz - (_598 * dot(_598, i.world_tangent.xyz)));\n    float3 _649 = fast::normalize(((_622 * m.x) + ((cross(_598, _622) * i.world_tangent.w) * m.y)) + (_598 * m.z));\n    float3 _652;\n    if (bool(i.front_facing))\n    {\n        _652 = _649;\n    }\n    else\n    {\n        _652 = -_649;\n    }\n    return _652;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _715, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w));\n    float param = _715.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8392 = fa_tex_fix(param_2, param_3);\n    float4 _11813 = base_t;\n    _11813.x = _8392.x;\n    _11813.y = _8392.y;\n    _11813.z = _8392.z;\n    base_t = _11813;\n    float4 _8406 = (_11813 * _715.fa_base_color) * i.vertex_color;\n    float3 _11538 = i.world_normal;\n    float2 _11561 = float2(0.0);\n    if (_715.fa_maps.z > 0.5)\n    {\n        float param_4 = _715.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8441 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8441 * 2.0) - float3(1.0);\n        bool _8448 = _715.fa_layers_f.w > 0.5;\n        bool _8455;\n        if (_8448)\n        {\n            _8455 = _715.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8455 = _8448;\n        }\n        if (_8455)\n        {\n            _11561 = m.xy;\n        }\n        else\n        {\n            float3 _8464 = m;\n            float2 _8466 = _8464.xy * _715.fa_maps.x;\n            float3 _11821 = _8464;\n            _11821.x = _8466.x;\n            _11821.y = _8466.y;\n            m = _11821;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11821;\n            _11538 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w));\n    float param_10 = _715.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8496 = fa_tex_fix(param_12, param_13);\n    float4 _11824 = mrt;\n    _11824.x = _8496.x;\n    _11824.y = _8496.y;\n    _11824.z = _8496.z;\n    mrt = _11824;\n    float4 _8526 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w));\n    float param_14 = _715.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8526.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8537 = fa_tex_fix(param_16, param_17);\n    float param_18 = _715.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8569 = fa_tex_fix(param_20, param_21);\n    float _11543 = _715.fa_layers_a.x;\n    float _11544 = _715.fa_layers_a.y;\n    float _11547 = _715.fa_layers_a.z;\n    float _11546 = _715.fa_layers_b.w;\n    float _11549 = _715.fa_layers_c.x;\n    if (_715.fa_layers_c.z > 0.5)\n    {\n        if (mod(_715.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11543 *= _8537.y;\n            _11544 *= _8537.z;\n            _11546 *= _8526.w;\n        }\n        if (_715.fa_layers_c.z > 1.5)\n        {\n            _11547 *= mrt.x;\n            _11549 *= mrt.w;\n        }\n    }\n    return Surface{ _8406.xyz, _8406.w, _11538, fast::clamp(_715.fa_pbr.x * _8496.z, 0.0, 1.0), fast::clamp(_715.fa_pbr.y * _8496.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_715.fa_maps.y * (_8537.x - 1.0)), _715.fa_emissive.xyz + (_715.fa_model_emissive.xyz * _8569), _11543, _11544, _715.fa_layers_b.xyz, _11546, _11547, _715.fa_layers_a.w, _11549, _715.fa_layers_c.y, _715.fa_layers_d.xyz, _715.fa_tr_a.x, _715.fa_tr_a.y, _715.fa_tr_b.xyz, _715.fa_tr_a.z, _715.fa_layers_e.x, _715.fa_layers_e.y, _715.fa_layers_e.z, _715.fa_layers_f.xyz, _715.fa_layers_e.w, _11561 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1907 = rect.zw - rect.xy;\n    float2 _1911 = _1907 * atlas;\n    float2 _1915 = ddx * _1911;\n    float2 _1919 = ddy * _1911;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1907)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1915, _1915), dot(_1919, _1919)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1952 = _715.fa_counts.y < 0.5;\n    bool _1959;\n    if (!_1952)\n    {\n        _1959 = _715.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1959 = _1952;\n    }\n    if (_1959)\n    {\n        return;\n    }\n    float3 _1965 = dfdx(world_pos);\n    float3 _1968 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1972 = fa_cluster_texel(param, _715, fa_light_tex, fa_shadow_smp);\n    int _1976 = int(_1972.w);\n    if (_1976 < 1)\n    {\n        return;\n    }\n    int _1986 = int(_715.fa_counts.y + 0.5);\n    int param_1 = _1986;\n    float4 _1990 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1993 = _1990.yz;\n    int _1997 = int(_1990.w);\n    int param_2 = _1986 + 1;\n    float4 _2002 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2003 = _2002.x;\n    int _2009 = int(_715.fa_counts.w + 0.5) - 1;\n    int _2013 = int(_1972.z);\n    float3 _2278;\n    for (int k = 0; k < _1976; k++)\n    {\n        int _2026 = _2013 + k;\n        int param_3 = _1997 + (_2026 >> 2);\n        int _2043 = (_1986 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2026 & 3]) * 7);\n        int param_4 = _2043 + 6;\n        float4 _2048 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2048.w + 0.5) >> _2009) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2043;\n        float4 _2063 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2043 + 1;\n        float4 _2068 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2043 + 2;\n        float4 _2073 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2076 = _2063.xyz;\n        float _2081 = dot(_2076, world_pos) + _2063.w;\n        float3 _2083 = _2068.xyz;\n        float _2088 = dot(_2083, world_pos) + _2068.w;\n        float3 _2090 = _2073.xyz;\n        float _2095 = dot(_2090, world_pos) + _2073.w;\n        bool _2100 = abs(_2081) > 0.5;\n        bool _2108;\n        if (!_2100)\n        {\n            _2108 = abs(_2088) > 0.5;\n        }\n        else\n        {\n            _2108 = _2100;\n        }\n        bool _2116;\n        if (!_2108)\n        {\n            _2116 = abs(_2095) > 0.5;\n        }\n        else\n        {\n            _2116 = _2108;\n        }\n        if (_2116)\n        {\n            continue;\n        }\n        float _2131 = fast::clamp(dot(geo_normal, fast::normalize(_2090)) * _2048.z, 0.0, 1.0);\n        if (_2131 <= 0.0)\n        {\n            continue;\n        }\n        float _2151 = (fast::clamp((0.5 - abs(_2095)) * 10.0, 0.0, 1.0) * _2131) * _2048.x;\n        float2 _2159 = float2(_2081 + 0.5, 0.5 - _2088);\n        float2 _2169 = float2(dot(_2076, _1965), dot(_2083, _1965));\n        float2 _2179 = float2(dot(_2076, _1968), dot(_2083, _1968));\n        int param_8 = _2043 + 5;\n        float4 _2184 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2043 + 3;\n        float4 _2189 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2043 + 4;\n        float4 _2194 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2184.xyz;\n        bool _2204 = _2189.z > _2189.x;\n        if (_2204)\n        {\n            float4 param_11 = _2189;\n            float2 param_12 = _2159;\n            float2 param_13 = _1993;\n            float2 param_14 = _2169;\n            float2 param_15 = _2179;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2003 > 0.5) && (_2003 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2230 = fa_dc_to_linear(param_16);\n                float4 _11639 = tx;\n                _11639.x = _2230.x;\n                _11639.y = _2230.y;\n                _11639.z = _2230.z;\n                tx = _11639;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2151 * tex_a) * _2184.w, 0.0, 1.0)));\n        if (_2194.z > _2194.x)\n        {\n            float4 param_17 = _2194;\n            float2 param_18 = _2159;\n            float2 param_19 = _1993;\n            float2 param_20 = _2169;\n            float2 param_21 = _2179;\n            float4 _2274 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2003 > 1.5)\n            {\n                float3 param_22 = _2274.xyz;\n                float3 _2284 = fa_dc_to_srgb(param_22);\n                _2278 = _2284;\n            }\n            else\n            {\n                _2278 = _2274.xyz;\n            }\n            float3 _2293 = (_2278 * 2.0) - float3(1.0);\n            float2 _2298 = _2293.xy * _2048.y;\n            float3 _2320 = (fast::normalize(_2076) * _2298.x) + (fast::normalize(_2083) * _2298.y);\n            float3 _2323 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2323, fast::normalize((_2323 * fast::max(_2293.z, 0.0500000007450580596923828125)) + (_2320 - (_2323 * dot(_2323, _2320)))), float3(fast::clamp(_2151 * (_2204 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8898 = ix < org.x;\n    bool _8907;\n    if (!_8898)\n    {\n        _8907 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8907 = _8898;\n    }\n    bool _8915;\n    if (!_8907)\n    {\n        _8915 = iz < org.y;\n    }\n    else\n    {\n        _8915 = _8907;\n    }\n    bool _8924;\n    if (!_8915)\n    {\n        _8924 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8924 = _8915;\n    }\n    if (_8924)\n    {\n        return 0.0;\n    }\n    int _8934 = ((ix & 31) * 32) + (iz & 31);\n    int _8939 = base + (_8934 >> 2);\n    float4 _8950 = fa_light_tex.read(uint2(int2(_8939 & 1023, _8939 >> 10)), 0);\n    int _8953 = _8934 & 3;\n    float _8957;\n    if (_8953 == 0)\n    {\n        _8957 = _8950.x;\n    }\n    else\n    {\n        float _8965;\n        if (_8953 == 1)\n        {\n            _8965 = _8950.y;\n        }\n        else\n        {\n            float _8973;\n            if (_8953 == 2)\n            {\n                _8973 = _8950.z;\n            }\n            else\n            {\n                _8973 = _8950.w;\n            }\n            _8965 = _8973;\n        }\n        _8957 = _8965;\n    }\n    return float(y < (_8957 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_715.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9003 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9008 = _9003.xz - float2(0.5);\n    float2 _9011 = floor(_9008);\n    float2 _9015 = _9008 - _9011;\n    int _9019 = int(_9011.x);\n    int _9023 = int(_9011.y);\n    int _9027 = int(_715.fa_weather3.x);\n    int2 _9035 = int2(int(_715.fa_weather3.y), int(_715.fa_weather3.z));\n    int param = _9019;\n    int param_1 = _9023;\n    float _9043 = _9003.y;\n    float param_2 = _9043;\n    int param_3 = _9027;\n    int2 param_4 = _9035;\n    int _9051 = _9019 + 1;\n    int param_5 = _9051;\n    int param_6 = _9023;\n    float param_7 = _9043;\n    int param_8 = _9027;\n    int2 param_9 = _9035;\n    int _9065 = _9023 + 1;\n    int param_10 = _9019;\n    int param_11 = _9065;\n    float param_12 = _9043;\n    int param_13 = _9027;\n    int2 param_14 = _9035;\n    int param_15 = _9051;\n    int param_16 = _9065;\n    float param_17 = _9043;\n    int param_18 = _9027;\n    int2 param_19 = _9035;\n    float _9095 = _9015.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9095), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9095), _9015.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _715)\n{\n    return _715.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8685 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8695 = _8685 + float3(dot(_8685, _8685.yzx + float3(33.3300018310546875)));\n    return fract((_8695.x + _8695.y) * _8695.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8709 = floor(p);\n    float2 _8712 = fract(p);\n    float2 _8720 = (_8712 * _8712) * (float2(3.0) - (_8712 * 2.0));\n    float2 _8725 = mod(_8709, float2(period));\n    float2 _8732 = mod(_8709 + float2(1.0), float2(period));\n    float2 param = _8725;\n    float2 param_1 = float2(_8732.x, _8725.y);\n    float _8744 = _8720.x;\n    float2 param_2 = float2(_8725.x, _8732.y);\n    float2 param_3 = _8732;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8744), mix(fa_hash21(param_2), fa_hash21(param_3), _8744), _8720.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _715)\n{\n    float _8787 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8787 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8795 = xz * 3.0;\n    float2 _8801 = mod(floor(_8795), float2(3840.0));\n    float2 param = _8801 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8819 = fract(_8795) - float2(0.5);\n    float2 param_1 = _8801 + float2(3.0);\n    float2 param_2 = _8801 + float2(29.0);\n    float2 _8837 = _8819 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8801 + float2(17.0);\n    float _8849 = fract((_715.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8852 = length(_8837);\n    float _8857 = _8852 - (_8849 * 0.3499999940395355224609375);\n    return (_8837 / float2(fast::max(_8852, 9.9999997473787516355514526367188e-05))) * ((sin(_8857 * 70.0) * (((1.0 - _8849) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8857)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8819.x), abs(_8819.y))))) * _8787);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9111 = fast::clamp(_715.fa_weather.x, 0.0, 1.0);\n    float wet = _9111;\n    float _9115 = fast::clamp(_715.fa_weather.y, 0.0, 1.0);\n    float snow = _9115;\n    float _9119 = fast::clamp(_715.fa_weather.w, 0.0, 1.0);\n    float pud = _9119;\n    if (((_9111 <= 0.0) && (_9115 <= 0.0)) && (_9119 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9137 = 1.0 - fa_shelter(param, _715, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9139 = wet;\n    float _9140 = _9139 * _9137;\n    wet = _9140;\n    float _9142 = snow;\n    float _9143 = _9142 * _9137;\n    snow = _9143;\n    float _9145 = pud;\n    float _9146 = _9145 * _9137;\n    pud = _9146;\n    if (((_9140 <= 0.0) && (_9143 <= 0.0)) && (_9146 <= 0.0))\n    {\n        return;\n    }\n    float3 _9161 = s.normal;\n    float _9165 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9161).y);\n    float _9168 = s.metallic;\n    float _9170 = 1.0 - fast::clamp(_9168, 0.0, 1.0);\n    float _9174 = 1.0 - _9165;\n    float _9175 = wet * _9174;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9175) * _9170));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9175);\n    float _9198 = (0.300000011920928955078125 * _9175) * _9170;\n    if (_9198 > s.clearcoat)\n    {\n        s.clearcoat = _9198;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9211;\n    if (pud > 0.0)\n    {\n        _9211 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9211 = 0.0;\n    }\n    if (_9211 > 0.0)\n    {\n        float2 _9229 = fa_world_pos.xz + fa_weather_origin(_715);\n        float2 param_1 = _9229 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9229 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9262 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9211) * _9174;\n        if (_9262 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9262));\n            float _9277 = fast::clamp(_715.fa_weather2.x, 0.0, 1.0);\n            if (_9277 > 0.0)\n            {\n                float2 param_5 = _9229;\n                float param_6 = _9277;\n                float param_7 = fa_footprint;\n                float2 _9289 = fa_ripples(param_5, param_6, param_7, _715);\n                n += (float3(_9289.x, 0.0, _9289.y) * _9262);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9262));\n            s.metallic *= (1.0 - _9262);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9262);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9262);\n            s.clearcoat = fast::max(s.clearcoat, _9262);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_715.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9165 * 0.949999988079071044921875));\n    s.metallic *= _9174;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9165);\n    s.clearcoat *= _9174;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4947 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4955 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4958 = int(_4947);\n    int _4961 = int(_4955);\n    float _4971 = _4955 - float(_4961);\n    int _5026 = (_4958 * 9) + _4961;\n    int _5046 = ((_4958 + 1) * 9) + _4961;\n    return mix(mix(_5022[_5026], _5022[_5026 + 1], _4971), mix(_5022[_5046], _5022[_5046 + 1], _4971), _4947 - float(_4958));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11447 = false;\n    float _11448 = 1.0;\n    float _11449 = 1.0;\n    float _11450 = 1.0;\n    float _11451 = 0.0;\n    float _11452 = 0.0;\n    float _11453 = 0.0;\n    float _11454 = 0.0;\n    float _11456 = 1.0;\n    bool _11457 = false;\n    float3 _11458 = float3(0.0);\n    float _11459 = 1.0;\n    float _11460 = 1.0;\n    float _11461 = 1.0;\n    float _11462 = 0.0;\n    float _11463 = 0.0;\n    float3 _11464 = float3(1.0, 0.0, 0.0);\n    float3 _11465 = float3(0.0, 0.0, 1.0);\n    float _11466 = 1.0;\n    float _11467 = 1.0;\n    bool _11468 = false;\n    float _11469 = 0.0;\n    float3 _11470 = float3(1.0, 0.0, 0.0);\n    float _11471 = 0.0;\n    float _11472 = 0.0;\n    float3 _11473 = float3(1.0);\n    float _11474 = 0.0;\n    float _5106 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5110 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5115 = (_5106 != 1.0) || (_5110 != 1.5);\n    bool _5124;\n    if (!_5115)\n    {\n        _5124 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5124 = _5115;\n    }\n    if (_5124)\n    {\n        float _5132 = (_5110 - 1.0) / (_5110 + 1.0);\n        f0 = mix(fast::min(float3(_5132 * _5132) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5106, s.albedo, float3(metallic));\n        _11448 = mix(_5106, 1.0, metallic);\n        _11447 = true;\n    }\n    float _5159 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5159 > 0.0)\n    {\n        float _5167 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11451 = _5159;\n        _11452 = _5167;\n        float _5174 = _5167 * _5167;\n        _11453 = _5174;\n        _11454 = _5174 * _5174;\n        float _5186 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11456 = _5186;\n        _11449 = 1.0 - (_5159 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5186, 0.0, 1.0), 5.0))));\n        _11447 = true;\n    }\n    float3 _5205 = fast::max(s.sheen_color, float3(0.0));\n    float _5214 = fast::max(_5205.x, fast::max(_5205.y, _5205.z));\n    if (_5214 > 0.0)\n    {\n        float _5222 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11457 = true;\n        _11458 = _5205;\n        _11459 = _5222;\n        _11460 = _5222 * _5222;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5222;\n        float _5239 = fa_sheen_albedo(param, param_1);\n        _11462 = _5239;\n        _11461 = 1.0 - fast::min(_5214 * _5239, 1.0);\n        _11447 = true;\n    }\n    _11450 = _11449 * _11461;\n    float _5258 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5258 != 0.0)\n    {\n        float3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5289 = t;\n        float3 _5290 = fast::normalize(_5289);\n        t = _5290;\n        float3 _5315 = fast::normalize((_5290 * cos(s.anisotropy_rotation)) + ((cross(n, _5290) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11464 = _5315;\n        _11465 = cross(n, _5315);\n        float _5325 = roughness * roughness;\n        float _5331 = mix(_5325, 1.0, _5258 * _5258);\n        bool _5333 = _5258 > 0.0;\n        _11466 = _5333 ? _5331 : _5325;\n        _11467 = _5333 ? _5325 : _5331;\n        _11463 = _5258;\n        _11447 = true;\n    }\n    float _5350 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5350 > 0.0)\n    {\n        float3 _5365 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5365;\n        if (dot(_5365, _5365) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5380 = t_1;\n        float3 _5381 = fast::normalize(_5380);\n        t_1 = _5381;\n        float3 _5390 = cross(n, _5381) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11470 = fast::normalize((t_1 * s.hair_flow.x) + (_5390 * s.hair_flow.y));\n        }\n        else\n        {\n            _11470 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5390 * sin(s.anisotropy_rotation)));\n        }\n        _11468 = true;\n        _11469 = _5350;\n        _11471 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11472 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11473 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11474 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5350;\n        _11447 = true;\n    }\n    return FaLayers{ short(_11447), _11448, _11449, _11450, _11451, _11452, _11453, _11454, i.world_normal, _11456, short(_11457), _11458, _11459, _11460, _11461, _11462, _11463, _11464, _11465, _11466, _11467, short(_11468), _11469, _11470, _11471, _11472, _11473, _11474 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _715, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_715.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4102 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4102;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _715)\n{\n    return 1.0 + (3.0 * fast::clamp(_715.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _715, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4758 = (1.0 - _715.fa_rpa_tile.w) - _715.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4763 = _715.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4758 > 0.0005000000237487256526947021484375)\n    {\n        if (_4763)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _715.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _715, fa_env_smp, fa_probe_atlas) * _4758;\n            }\n        }\n        else\n        {\n            amb = _715.fa_ambient.xyz * _4758;\n        }\n    }\n    bool _4814 = _715.fa_rpa_tile.w > 0.0;\n    if (_4814)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _715.fa_rpa_tile.xy;\n            float param_4 = _715.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _715, fa_env_smp, fa_probe_atlas) * _715.fa_rpa_tile.w);\n        }\n    }\n    bool _4845 = _715.fa_rpb_tile.w > 0.0;\n    if (_4845)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _715.fa_rpb_tile.xy;\n            float param_7 = _715.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _715, fa_env_smp, fa_probe_atlas) * _715.fa_rpb_tile.w);\n        }\n    }\n    if ((_4763 || _4814) || _4845)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_715);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4122 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4125 = _4122.x;\n    float _4127 = _4122.z;\n    float2 e = float2(_4125, _4127);\n    if (_4122.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4127)) * ((_4125 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4125)) * ((_4127 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9378 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9383 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9388 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9393 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9396 = _9393.z < 0.5;\n    bool _9404;\n    if (!_9396)\n    {\n        _9404 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9404 = _9396;\n    }\n    if (_9404)\n    {\n        return float3(0.0);\n    }\n    float _9411 = fast::max(_9378.w, 9.9999997473787516355514526367188e-05);\n    float3 _9414 = _9383.xyz;\n    float3 _9418 = _9378.xyz;\n    float3 _9422 = (fa_world_pos - _9418) / float3(_9411);\n    float3 _9431 = fast::min(_9422 + float3(0.5), (_9414 - float3(0.5)) - _9422);\n    float _9440 = fast::min(_9431.x, fast::min(_9431.y, _9431.z));\n    if (!(_9440 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9455 = _9414 - float3(1.0);\n    float3 _9456 = fast::clamp(_9422, float3(0.0), _9455);\n    float3 _9464 = fast::min(floor(_9456), fast::max(_9414 - float3(2.0), float3(0.0)));\n    float3 _9468 = _9456 - _9464;\n    float3 _9479 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9411));\n    int _9484 = int(_9388.y + 0.5);\n    float _9489 = 0.3257350027561187744140625 * n.y;\n    float _9493 = 0.3257350027561187744140625 * n.z;\n    float _9497 = 0.3257350027561187744140625 * n.x;\n    float _9504 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9511 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9520 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9527 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9540 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9547 = 8 + int(_9393.w);\n    float _9574;\n    float _9587;\n    float _9601;\n    for (int k = 0; k < _9547; k++)\n    {\n        float _9560 = float(k & 1);\n        float _9564 = float((k >> 1) & 1);\n        float _9568 = float((k >> 2) & 1);\n        if (_9560 > 0.5)\n        {\n            _9574 = _9468.x;\n        }\n        else\n        {\n            _9574 = 1.0 - _9468.x;\n        }\n        if (_9564 > 0.5)\n        {\n            _9587 = _9468.y;\n        }\n        else\n        {\n            _9587 = 1.0 - _9468.y;\n        }\n        if (_9568 > 0.5)\n        {\n            _9601 = _9468.z;\n        }\n        else\n        {\n            _9601 = 1.0 - _9468.z;\n        }\n        float _9611 = (_9574 * _9587) * _9601;\n        if (!(_9611 > 0.0))\n        {\n            continue;\n        }\n        float3 _9624 = fast::min(_9464 + float3(_9560, _9564, _9568), _9455);\n        int _9644 = int(((_9388.x + _9624.x) + (_9383.x * (_9624.y + (_9383.y * _9624.z)))) + 0.5);\n        float2 _9659 = float2(float(_9644 % _9484) * 10.0, 1024.0 + (float(_9644 / _9484) * 11.0));\n        float2 param_4 = _9659 + float2(9.5, 10.5);\n        float4 _9667 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9670 = _9667.y < 0.5;\n        bool _9679;\n        if (!_9670)\n        {\n            _9679 = _9667.x > _9393.y;\n        }\n        else\n        {\n            _9679 = _9670;\n        }\n        if (_9679)\n        {\n            continue;\n        }\n        float3 _9691 = _9479 - (_9418 + (_9624 * _9411));\n        float _9694 = length(_9691);\n        float3 _9700 = _9691 / float3(fast::max(_9694, 9.9999997473787516355514526367188e-05));\n        float _9710 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9700, n) + 1.0) * 0.5);\n        float w = _9611 * (_9710 * _9710);\n        float3 param_5 = _9700;\n        float2 param_6 = (_9659 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9729 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9736 = _9694 / fast::max(_9388.z, 9.9999997473787516355514526367188e-05);\n        float _9739 = _9729.x;\n        if (_9736 > _9739)\n        {\n            float _9752 = fast::max(_9729.y - (_9739 * _9739), 0.0);\n            float _9757 = _9736 - _9739;\n            float _9766 = _9752 / fast::max(_9752 + (_9757 * _9757), 9.9999999600419720025001879548654e-13);\n            w *= ((_9766 * _9766) * _9766);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9659 + float2(0.5, 10.5);\n        float2 param_8 = _9659 + float2(1.5, 10.5);\n        float2 param_9 = _9659 + float2(2.5, 10.5);\n        float2 param_10 = _9659 + float2(3.5, 10.5);\n        float2 param_11 = _9659 + float2(4.5, 10.5);\n        float2 param_12 = _9659 + float2(5.5, 10.5);\n        float2 param_13 = _9659 + float2(6.5, 10.5);\n        float2 param_14 = _9659 + float2(7.5, 10.5);\n        float2 param_15 = _9659 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9489)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9493)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9497)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9504)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9511)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9520)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9527)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9540)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9440 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9890;\n    if (_715.fa_gi.z > 0.5)\n    {\n        _9890 = _9393.x;\n    }\n    else\n    {\n        _9890 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9388.w * _9890);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _9911 = _715.fa_stereo_px.x > 0.0;\n    bool _9919;\n    if (_9911)\n    {\n        _9919 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n    }\n    else\n    {\n        _9919 = _9911;\n    }\n    float4 _9920;\n    if (_9919)\n    {\n        _9920 = _715.fa_camera_pos_r;\n    }\n    else\n    {\n        _9920 = _715.fa_camera_pos;\n    }\n    float3 _9932 = fast::normalize(_9920.xyz - fa_world_pos);\n    int _9937 = int(_715.fa_gi.x + 0.5);\n    int _9942 = int(_715.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9942) && (k < 8); k++)\n    {\n        int param = _9937 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9932;\n        float3 _9967 = fa_gi_grid(param, param_1, param_2, param_3, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9972 = param_3 * left;\n        acc += (_9967 * _9972);\n        left -= _9972;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_715.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10001 = fa_gi_light(param, param_1, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _10001;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _715, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_715.fa_gi_px.x > 0.5)\n    {\n        float4 _10043 = float4(fa_world_pos, 1.0);\n        float2 _10062 = float2(dot(_715.fa_ct_vpx, _10043), dot(_715.fa_ct_vpy, _10043)) / float2(fast::max(dot(_715.fa_ct_vpw, _10043), 9.9999997473787516355514526367188e-05));\n        float _10071;\n        if (_715.fa_ct_a.y > 0.5)\n        {\n            _10071 = (_10062.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10071 = 0.5 - (_10062.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_10062.x * 0.5) + 0.5, _10071) * _715.fa_ct_a.zw), int2(0), int2(_715.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_715.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _715.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _715, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_715.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_715.fa_cl_info.x) + int(_715.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _715, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _715)\n{\n    return li * ((_715.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _715) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6960;\n    if (fa_lm.z > 0.5)\n    {\n        _6960 = 0.0;\n    }\n    else\n    {\n        _6960 = 1.0 - fast::clamp(_715.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6971 = _6960 < 1.0;\n    bool _6977;\n    if (_6971)\n    {\n        int param = li;\n        _6977 = fa_light_baked(param, _715, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6977 = _6971;\n    }\n    return _6977 ? _6960 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _715) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _715);\n    float3 _7192 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _7198;\n    if (fa_light_type(param_2, _715, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _7198 = fast::normalize(_7192);\n    }\n    else\n    {\n        _7198 = fast::normalize(_7192 - world_pos);\n    }\n    float3 _7213;\n    if (dot(gn, _7198) < 0.0)\n    {\n        _7213 = -gn;\n    }\n    else\n    {\n        _7213 = gn;\n    }\n    return _7213;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _902 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _915 = (c - (ru * hx)) - p;\n        float3 _921 = ru * (2.0 * hx);\n        float _927 = fast::max(dot(_921, _921), 9.9999999392252902907785028219223e-09);\n        float _931 = dot(_915, _921);\n        float t = fast::clamp((-_931) / _927, 0.0, 1.0);\n        if (_902)\n        {\n            float _946 = dot(r, _921);\n            float _952 = _927 - (_946 * _946);\n            if (abs(_952) > (9.9999997473787516355514526367188e-06 * _927))\n            {\n                t = fast::clamp(((dot(r, _915) * _946) - _931) / _952, 0.0, 1.0);\n            }\n        }\n        return (p + _915) + (_921 * t);\n    }\n    float3 q = p;\n    float _984 = dot(r, axis);\n    bool _992;\n    if (_902)\n    {\n        _992 = abs(_984) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _992 = _902;\n    }\n    if (_992)\n    {\n        float _1002 = dot(c - p, axis) / _984;\n        if (_1002 > 0.0)\n        {\n            q = p + (r * _1002);\n        }\n    }\n    float3 _1015 = q - c;\n    float2 xy = float2(dot(_1015, ru), dot(_1015, uu));\n    if (shape > 0.5)\n    {\n        float _1030 = length(xy);\n        if (_1030 > hx)\n        {\n            xy *= (hx / _1030);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _664 = abs(d);\n    float _666 = _664.x;\n    float _668 = _664.y;\n    bool _669 = _666 >= _668;\n    bool _677;\n    if (_669)\n    {\n        _677 = _666 >= _664.z;\n    }\n    else\n    {\n        _677 = _669;\n    }\n    int _678;\n    if (_677)\n    {\n        _678 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _692;\n        if (_668 >= _664.z)\n        {\n            _692 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _692 = (d.z > 0.0) ? 4 : 5;\n        }\n        _678 = _692;\n    }\n    return _678;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _822 = dot(d, right);\n    float _826 = dot(d, up);\n    float _837;\n    if (((_822 * _822) + (_826 * _826)) > 1.0000000133514319600180897396058e-10)\n    {\n        _837 = precise::atan2(_826, _822) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _837 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_837 - floor(_837)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1068 = fa_light_base(param, _715);\n    bool _1072 = _715.fa_ambient.w > 4.5;\n    int param_1 = _1068;\n    float4 _1076 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1068 + 1;\n    float4 _1081 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1084 = _1081.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1096 = _1072 && (_1084 > 2.5);\n    fa_light_is_area = _1096;\n    bool _1098 = _1084 < 0.5;\n    float3 l;\n    if (_1098)\n    {\n        l = fast::normalize(_1076.xyz);\n        if (_1072)\n        {\n            int param_3 = _1068 + 6;\n            float4 _1112 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1112.z > 0.5)\n            {\n                int param_4 = _1068 + 4;\n                float4 _1122 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1068 + 5;\n                float4 _1127 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1112.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1122.xyz) * _1122.w, (-dot(world_pos, _1127.xyz)) * _1127.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1157 = _1076.xyz;\n        float3 _1159 = _1157 - world_pos;\n        float3 to_light = _1159;\n        float _1162 = length(_1159);\n        float reach = _1162;\n        bool front = true;\n        if (_1096)\n        {\n            int param_8 = _1068 + 7;\n            reach = fast::max(_1162 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1068 + 4;\n            float4 _1186 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1068 + 5;\n            float4 _1191 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1068 + 6;\n            float4 _1196 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1197 = _1196.w;\n            int param_12 = _1068 + 2;\n            float3 _1204 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1206 = _1197 > 1.5;\n            bool _1214;\n            if (!_1206)\n            {\n                _1214 = dot(_1204, to_light) < 0.0;\n            }\n            else\n            {\n                _1214 = _1206;\n            }\n            front = _1214;\n            float3 r = float3(0.0);\n            bool _1221 = _715.fa_stereo_px.x > 0.0;\n            bool _1232;\n            if (_1221)\n            {\n                _1232 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n            }\n            else\n            {\n                _1232 = _1221;\n            }\n            float4 _1233;\n            if (_1232)\n            {\n                _1233 = _715.fa_camera_pos_r;\n            }\n            else\n            {\n                _1233 = _715.fa_camera_pos;\n            }\n            float3 _1246 = _1233.xyz - world_pos;\n            bool _1250 = dot(n, n) > 0.5;\n            bool _1258;\n            if (_1250)\n            {\n                _1258 = dot(_1246, _1246) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1258 = _1250;\n            }\n            if (_1258)\n            {\n                r = reflect(-fast::normalize(_1246), fast::normalize(n));\n            }\n            float3 param_13 = _1157;\n            float3 param_14 = _1204;\n            float3 param_15 = _1186.xyz;\n            float3 param_16 = _1191.xyz;\n            float param_17 = _1186.w;\n            float param_18 = _1191.w;\n            float param_19 = _1197;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1294 = length(to_light);\n        dist = _1294;\n        l = to_light / float3(fast::max(_1294, 9.9999997473787516355514526367188e-05));\n        float _1308 = reach / fast::max(_1076.w, 0.001000000047497451305389404296875);\n        float _1314 = fast::clamp(1.0 - (_1308 * _1308), 0.0, 1.0);\n        float _1316;\n        if (front)\n        {\n            _1316 = _1314 * _1314;\n        }\n        else\n        {\n            _1316 = 0.0;\n        }\n        atten = _1316;\n        bool _1327 = _1084 < 2.5;\n        if ((_1084 > 1.5) && _1327)\n        {\n            int param_22 = _1068 + 2;\n            float4 _1335 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1345 = _1335.w;\n            int param_23 = _1068 + 3;\n            float4 _1350 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1351 = _1350.x;\n            float cos_inner = _1351;\n            if (_1351 > 1.5)\n            {\n                cos_inner = mix(_1345, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1345, cos_inner, dot(-l, fast::normalize(_1335.xyz)));\n        }\n        if (_1072 && (_1084 < 1.5))\n        {\n            int param_24 = _1068 + 6;\n            float4 _1375 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1375.z > 0.5)\n            {\n                float3 _1383 = -to_light;\n                int param_25 = _1068 + 4;\n                int param_26 = _1068 + 5;\n                float3 _1397 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1401 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1410 = float3(dot(_1383, _1397), dot(_1383, _1401), dot(_1383, cross(_1397, _1401)));\n                float3 param_27 = _1410;\n                int _1414 = fa_cube_face(param_27);\n                int param_28 = _1414;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1441 = float2(dot(_1410, cross(param_29, param_30)), dot(_1410, param_30)) / float2(fast::max(dot(_1410, param_29), 9.9999997473787516355514526367188e-05));\n                int _1445 = _1414 / 3;\n                float2 param_31 = _1375.xy + (float2(float(_1414 - (_1445 * 3)), float(_1445)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1441.x), 0.5 - (0.5 * _1441.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1068 + 7;\n            float4 _1475 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1475.z > 0.5)\n            {\n                int param_34 = _1068 + 2;\n                int param_35 = _1068 + 4;\n                int param_36 = _1068 + 5;\n                float2 param_37 = _1475.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1072 && _1327)\n            {\n                int param_42 = _1068 + 6;\n                float4 _1522 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1068 + 7;\n                float4 _1527 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1530 = _1522.z > 0.5;\n                bool _1537;\n                if (!_1530)\n                {\n                    _1537 = _1527.z > 0.5;\n                }\n                else\n                {\n                    _1537 = _1530;\n                }\n                if (_1537)\n                {\n                    int param_44 = _1068 + 2;\n                    float4 _1544 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1548 = fast::normalize(_1544.xyz);\n                    int param_45 = _1068 + 4;\n                    float4 _1553 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1068 + 5;\n                    float4 _1558 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1530)\n                    {\n                        float3 _1566 = -to_light;\n                        float _1573 = _1544.w;\n                        float _1589 = 0.5 / fast::max(dot(_1566, _1548) * (sqrt(fast::max(1.0 - (_1573 * _1573), 0.0)) / fast::max(_1573, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1522.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1566, _1553.xyz) * _1589), 0.5 - (dot(_1566, _1558.xyz) * _1589));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1527.z > 0.5)\n                    {\n                        float2 param_49 = _1527.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1548;\n                        float3 param_52 = _1553.xyz;\n                        float3 param_53 = _1558.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11435 = _1081.xyz * atten;\n    if (_1072)\n    {\n        _11435 *= fa_light_tint;\n    }\n    int _1658;\n    if (_1098)\n    {\n        _1658 = 0;\n    }\n    else\n    {\n        _1658 = ((_1084 > 1.5) && (_1084 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11435, atten, 1.0, dist, _1658 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2412)\n{\n    float _2402;\n    if (i == 0)\n    {\n        _2402 = _2412.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2418;\n        if (i == 1)\n        {\n            _2418 = _2412.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2426;\n            if (i == 2)\n            {\n                _2426 = _2412.fa_shadow_split.z;\n            }\n            else\n            {\n                _2426 = _2412.fa_shadow_split.w;\n            }\n            _2418 = _2426;\n        }\n        _2402 = _2418;\n    }\n    return _2402;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2459 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2463;\n    if (conv.x < 0.5)\n    {\n        _2463 = _2459;\n    }\n    else\n    {\n        _2463 = (conv.y * conv.z) / (conv.z - (_2459 * (conv.z - conv.y)));\n    }\n    return _2463;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _715, thread float4& gl_FragCoord)\n{\n    float _2363;\n    if (gl_FragCoord.x >= _715.fa_stereo_px.x)\n    {\n        _2363 = _715.fa_stereo_px.x;\n    }\n    else\n    {\n        _2363 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2363, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2509 = fa_shadow_noise(_715, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2515 = float2(cos(_2509), sin(_2509));\n    float2 dir = _2515;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2524;\n        if (k < 0.0)\n        {\n            _2524 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2524 = k;\n        }\n        float _2543 = fast::clamp((_2524 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2562 = sqrt((float(i) + 0.5) * 0.0625) * _2543;\n            float2 param_3 = uv + (dir * (_2412.fa_shadow_bias.zw * _2562));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2576 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2576 < (zr - (_2562 * plane)))\n            {\n                sum += _2576;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2604 = sum / cnt;\n        float _2614;\n        if (k < 0.0)\n        {\n            _2614 = (-k) / fast::max(_2604, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2614 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2604, 0.0) * unit) * _2614) / texel_m, 1.5, 16.0);\n        dir = _2515;\n    }\n    float lit = 0.0;\n    int _2640 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2640; i_1++)\n    {\n        float _2659 = sqrt((float(i_1) + 0.5) / float(_2640)) * radius;\n        float2 param_7 = uv + (dir * (_2412.fa_shadow_bias.zw * _2659));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2659 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2640);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex)\n{\n    float _2705 = fast::max(_2412.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2710 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2716 = sqrt(1.0 - (_2710 * _2710));\n    float _2724 = fast::min(_2716 / fast::max(_2710, 0.20000000298023223876953125), 4.0);\n    float _2729;\n    if (_2412.fa_shadow_bias.y > 0.0)\n    {\n        _2729 = _2412.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2729 = 1.5 * _2412.fa_shadow_info[ci].x;\n    }\n    float4 _2754 = _2412.fa_shadow_mat[ci] * float4(world + (n * (_2729 * _2716)), 1.0);\n    float _2761 = _2754.x;\n    bool _2764 = _2761 < _2412.fa_shadow_rect[ci].x;\n    bool _2773;\n    if (!_2764)\n    {\n        _2773 = _2761 > _2412.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2773 = _2764;\n    }\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2754.y < _2412.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    bool _2791;\n    if (!_2782)\n    {\n        _2791 = _2754.y > _2412.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2791 = _2782;\n    }\n    bool _2798;\n    if (!_2791)\n    {\n        _2798 = _2754.z > 1.0;\n    }\n    else\n    {\n        _2798 = _2791;\n    }\n    if (_2798)\n    {\n        return -1.0;\n    }\n    float _2806;\n    if (_2412.fa_shadow_bias.x > 0.0)\n    {\n        _2806 = _2412.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2806 = 1.5 * _2412.fa_shadow_info[ci].x;\n    }\n    float2 param = _2754.xy;\n    float4 param_1 = _2412.fa_shadow_rect[ci];\n    float param_2 = _2754.z - ((_2806 * (1.0 + (0.5 * _2724))) / _2705);\n    float param_3 = _2412.fa_shadow_info[ci].x;\n    float param_4 = _2705;\n    float param_5 = _2705 * 0.25;\n    float param_6 = ((_2412.fa_shadow_info[ci].x * fast::min(_2724, 3.0)) * 0.5) / _2705;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2412.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2412.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex)\n{\n    if (_715.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3184 = int(_2412.fa_shadow_cfg.x + 0.5);\n    if (_3184 < 1)\n    {\n        return 1.0;\n    }\n    float _3199 = dot(world - _2412.fa_shadow_eye.xyz, _2412.fa_shadow_fwd.xyz);\n    int param = _3184 - 1;\n    if (_3199 > fa_shadow_split_at(param, _2412))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3211 = _3184 > 1;\n    bool _3218;\n    if (_3211)\n    {\n        _3218 = _3199 > _2412.fa_shadow_split.x;\n    }\n    else\n    {\n        _3218 = _3211;\n    }\n    if (_3218)\n    {\n        ci = 1;\n    }\n    bool _3222 = _3184 > 2;\n    bool _3229;\n    if (_3222)\n    {\n        _3229 = _3199 > _2412.fa_shadow_split.y;\n    }\n    else\n    {\n        _3229 = _3222;\n    }\n    if (_3229)\n    {\n        ci = 2;\n    }\n    bool _3233 = _3184 > 3;\n    bool _3240;\n    if (_3233)\n    {\n        _3240 = _3199 > _2412.fa_shadow_split.z;\n    }\n    else\n    {\n        _3240 = _3233;\n    }\n    if (_3240)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3251 = min(_3184, 4);\n    float _3292;\n    for (int c = ci; c < _3251; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3271 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3271;\n            break;\n        }\n        if (_3271 < 0.0)\n        {\n            continue;\n        }\n        s = _3271;\n        ci = c;\n        if (_2412.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3292 = fa_shadow_split_at(param_5, _2412);\n            }\n            else\n            {\n                _3292 = _2412.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3311 = _2412.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2412) - _3292, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3199 - (fa_shadow_split_at(param_7, _2412) - _3311)) / _3311, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3343;\n        if ((ci + 1) < _3184)\n        {\n            _3343 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3343 = 1.0;\n        }\n        s = mix(s, _3343, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3451 = _715.fa_ct_b.y > 0.5;\n    bool _3457;\n    if (_3451)\n    {\n        _3457 = _715.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3457 = _3451;\n    }\n    if (_3457)\n    {\n        float _3471 = dot(_715.fa_ct_fwd.xyz, fa_world_pos) + _715.fa_ct_fwd.w;\n        float4 _3479 = float4(fa_world_pos, 1.0);\n        float _3485 = dot(_715.fa_ct_vpw, _3479);\n        if (_3485 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3504 = float2(dot(_715.fa_ct_vpx, _3479), dot(_715.fa_ct_vpy, _3479)) / float2(_3485);\n            float _3509 = (_3504.x * 0.5) + 0.5;\n            float _3513;\n            if (_715.fa_ct_a.y > 0.5)\n            {\n                _3513 = (_3504.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3513 = 0.5 - (_3504.y * 0.5);\n            }\n            bool _3529 = _3509 >= 0.0;\n            bool _3535;\n            if (_3529)\n            {\n                _3535 = _3509 < 1.0;\n            }\n            else\n            {\n                _3535 = _3529;\n            }\n            bool _3541;\n            if (_3535)\n            {\n                _3541 = _3513 >= 0.0;\n            }\n            else\n            {\n                _3541 = _3535;\n            }\n            bool _3547;\n            if (_3541)\n            {\n                _3547 = _3513 < 1.0;\n            }\n            else\n            {\n                _3547 = _3541;\n            }\n            if (_3547)\n            {\n                float4 _3572 = fa_screen_tex.read(uint2(clamp(int2(float2(_3509, _3513) * _715.fa_ct_a.zw), int2(0), int2(_715.fa_ct_a.zw) - int2(1))), 0);\n                bool _3575 = _3572.w > 0.5;\n                bool _3591;\n                if (_3575)\n                {\n                    _3591 = abs(_3471 - _3572.x) <= (((0.00200000009499490261077880859375 * _3471) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3591 = _3575;\n                }\n                if (_3591)\n                {\n                    rt_hit = true;\n                    rt_vis = _3572.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3598 = !rt_hit;\n    bool _3605;\n    if (!_3598)\n    {\n        _3605 = _715.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3605 = _3598;\n    }\n    if (_3605)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3621;\n        if (_715.fa_ct_b.z > 0.5)\n        {\n            _3621 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3621 = rt_vis;\n        }\n        return _3621;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3644 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3647 = _3644.w > 0.5;\n    bool _3657;\n    if (_3647)\n    {\n        _3657 = abs(d - _3644.x) <= tol;\n    }\n    else\n    {\n        _3657 = _3647;\n    }\n    if (_3657)\n    {\n        best = fast::min(best, mod(floor(_3644.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex)\n{\n    bool _2864 = _715.fa_pbr.z < 0.5;\n    bool _2871;\n    if (!_2864)\n    {\n        _2871 = _2412.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2871 = _2864;\n    }\n    if (_2871)\n    {\n        return 1.0;\n    }\n    int param = (int(_2412.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2884 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2885 = _2884.x;\n    if (_2885 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2894 = int(_2885 + 0.5);\n    int param_1 = _2894;\n    float4 _2898 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2894 + 1;\n    float4 _2903 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2906 = _2898.y;\n    if (_2906 > 0.0)\n    {\n        float _2923 = 1.0 - smoothstep(0.75 * _2906, _2906, length(world - _2412.fa_shadow_eye.xyz));\n        fade = _2923;\n        if (_2923 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2898.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2947 = (_2894 + 2) + (face * 6);\n    int param_4 = _2947;\n    int param_5 = _2947 + 1;\n    int param_6 = _2947 + 3;\n    float4 _2961 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2947 + 4;\n    float4 _2966 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2947 + 5;\n    float4 _2971 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2983 = _2971.x * fast::max(dot(_2961, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2988 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3011 = fast::clamp(dot(n, _2961.xyz), -1.0, 1.0);\n    float _3030 = fast::min(sqrt(1.0 - (_3011 * _3011)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2961, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3033 = _2903.y;\n    float _3035;\n    if (_3033 > 0.0)\n    {\n        _3035 = _3033;\n    }\n    else\n    {\n        _3035 = 1.5 * _2983;\n    }\n    float4 _3055 = float4(world + (n * (_3035 * sqrt(1.0 - (_2988 * _2988)))), 1.0);\n    float _3059 = dot(_2961, _3055);\n    float _3062 = _2971.y;\n    if (_3059 < _3062)\n    {\n        return 1.0;\n    }\n    float2 _3077 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3055), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3055)) / float2(_3059);\n    float _3079 = _3077.x;\n    bool _3082 = _3079 < _2966.x;\n    bool _3091;\n    if (!_3082)\n    {\n        _3091 = _3079 > _2966.z;\n    }\n    else\n    {\n        _3091 = _3082;\n    }\n    bool _3100;\n    if (!_3091)\n    {\n        _3100 = _3077.y < _2966.y;\n    }\n    else\n    {\n        _3100 = _3091;\n    }\n    bool _3109;\n    if (!_3100)\n    {\n        _3109 = _3077.y > _2966.w;\n    }\n    else\n    {\n        _3109 = _3100;\n    }\n    if (_3109)\n    {\n        return 1.0;\n    }\n    float _3115 = _2903.x;\n    float _3117;\n    if (_3115 > 0.0)\n    {\n        _3117 = _3115;\n    }\n    else\n    {\n        _3117 = 1.5 * _2983;\n    }\n    float2 param_9 = _3077;\n    float4 param_10 = _2966;\n    float param_11 = _3059 - (_3117 * (1.0 + (0.5 * _3030)));\n    float param_12 = _2983;\n    float param_13 = 1.0;\n    float param_14 = _2971.z * 0.25;\n    float param_15 = (_2983 * fast::min(_3030, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3062, _2971.z);\n    int param_17 = int(_2898.z + 0.5);\n    float param_18 = _2898.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3677 = _715.fa_ct_b.w > 0.5;\n    bool _3683;\n    if (_3677)\n    {\n        _3683 = _715.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3683 = _3677;\n    }\n    bool _3689;\n    if (_3683)\n    {\n        _3689 = _2412.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3689 = _3683;\n    }\n    if (_3689)\n    {\n        int param = (int(_2412.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3701 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3702 = _3701.z;\n        if (_3702 > 0.5)\n        {\n            traced = true;\n            float _3715 = dot(_715.fa_ct_fwd.xyz, world) + _715.fa_ct_fwd.w;\n            float _3721 = ((0.00200000009499490261077880859375 * _3715) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3727 = float4(world, 1.0);\n            float _3732 = dot(_715.fa_ct_vpw, _3727);\n            if (_3732 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3749 = float2(dot(_715.fa_ct_vpx, _3727), dot(_715.fa_ct_vpy, _3727)) / float2(_3732);\n                float _3754 = (_3749.x * 0.5) + 0.5;\n                float _3758;\n                if (_715.fa_ct_a.y > 0.5)\n                {\n                    _3758 = (_3749.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3758 = 0.5 - (_3749.y * 0.5);\n                }\n                bool _3774 = _3754 >= 0.0;\n                bool _3780;\n                if (_3774)\n                {\n                    _3780 = _3754 < 1.0;\n                }\n                else\n                {\n                    _3780 = _3774;\n                }\n                bool _3786;\n                if (_3780)\n                {\n                    _3786 = _3758 >= 0.0;\n                }\n                else\n                {\n                    _3786 = _3780;\n                }\n                bool _3792;\n                if (_3786)\n                {\n                    _3792 = _3758 < 1.0;\n                }\n                else\n                {\n                    _3792 = _3786;\n                }\n                if (_3792)\n                {\n                    int2 _3799 = int2(_715.fa_ct_a.zw);\n                    int2 _3810 = clamp(int2(float2(_3754, _3758) * _715.fa_ct_a.zw), int2(0), _3799 - int2(1));\n                    float _3814;\n                    if (_3702 < 1.5)\n                    {\n                        _3814 = 1.0;\n                    }\n                    else\n                    {\n                        _3814 = (_3702 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3829 = fa_screen_tex.read(uint2(_3810), 0);\n                    bool _3832 = _3829.w > 0.5;\n                    bool _3842;\n                    if (_3832)\n                    {\n                        _3842 = abs(_3715 - _3829.x) <= _3721;\n                    }\n                    else\n                    {\n                        _3842 = _3832;\n                    }\n                    if (_3842)\n                    {\n                        best = mod(floor(_3829.z / _3814), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3810 + int2(-1);\n                        int2 param_2 = _3799;\n                        float param_3 = _3715;\n                        float param_4 = _3721;\n                        float param_5 = _3814;\n                        float param_6 = best;\n                        float _3868 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3868;\n                        int2 param_7 = _3810 + int2(0, -1);\n                        int2 param_8 = _3799;\n                        float param_9 = _3715;\n                        float param_10 = _3721;\n                        float param_11 = _3814;\n                        float param_12 = _3868;\n                        float _3883 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3883;\n                        int2 param_13 = _3810 + int2(1, -1);\n                        int2 param_14 = _3799;\n                        float param_15 = _3715;\n                        float param_16 = _3721;\n                        float param_17 = _3814;\n                        float param_18 = _3883;\n                        float _3898 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3898;\n                        int2 param_19 = _3810 + int2(-1, 0);\n                        int2 param_20 = _3799;\n                        float param_21 = _3715;\n                        float param_22 = _3721;\n                        float param_23 = _3814;\n                        float param_24 = _3898;\n                        float _3913 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3913;\n                        int2 param_25 = _3810 + int2(1, 0);\n                        int2 param_26 = _3799;\n                        float param_27 = _3715;\n                        float param_28 = _3721;\n                        float param_29 = _3814;\n                        float param_30 = _3913;\n                        float _3928 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3928;\n                        int2 param_31 = _3810 + int2(-1, 1);\n                        int2 param_32 = _3799;\n                        float param_33 = _3715;\n                        float param_34 = _3721;\n                        float param_35 = _3814;\n                        float param_36 = _3928;\n                        float _3943 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3943;\n                        int2 param_37 = _3810 + int2(0, 1);\n                        int2 param_38 = _3799;\n                        float param_39 = _3715;\n                        float param_40 = _3721;\n                        float param_41 = _3814;\n                        float param_42 = _3943;\n                        float _3958 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3958;\n                        int2 param_43 = _3810 + int2(1);\n                        int2 param_44 = _3799;\n                        float param_45 = _3715;\n                        float param_46 = _3721;\n                        float param_47 = _3814;\n                        float param_48 = _3958;\n                        float _3973 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3973;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3976 = !traced;\n    bool _3983;\n    if (!_3976)\n    {\n        _3983 = _715.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3983 = _3976;\n    }\n    if (_3983)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _715, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_screen_tex)\n{\n    bool _6135 = _715.fa_ct_a.x < 0.5;\n    bool _6142;\n    if (!_6135)\n    {\n        _6142 = _2412.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6142 = _6135;\n    }\n    if (_6142)\n    {\n        return 1.0;\n    }\n    int param = (int(_2412.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6155 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6156 = _6155.y;\n    float len = _6156;\n    if (_6156 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6166 = _715.fa_stereo_px.x > 0.0;\n    bool _6174;\n    if (_6166)\n    {\n        _6174 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n    }\n    else\n    {\n        _6174 = _6166;\n    }\n    float4 _6175;\n    if (_6174)\n    {\n        _6175 = _715.fa_camera_pos_r;\n    }\n    else\n    {\n        _6175 = _715.fa_camera_pos;\n    }\n    float _6186 = length(world - _6175.xyz);\n    float _6195 = 1.0 - smoothstep(0.5 * _715.fa_ct_b.x, _715.fa_ct_b.x, _6186);\n    if (_6195 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6201 = len;\n    float _6204 = fast::min(_6201, 0.89999997615814208984375 * dist);\n    len = _6204;\n    float _6209 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6186);\n    float _6214 = _6209 + (0.5 * _6204);\n    float3 _6220 = world + (gn * _6209);\n    float _6222 = fa_shadow_noise(_715, gl_FragCoord);\n    float occ = 0.0;\n    float _6283;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6237 = (float(k) + _6222) * 0.083333335816860198974609375;\n        float3 _6245 = _6220 + (l * (_6237 * len));\n        float4 _6251 = float4(_6245, 1.0);\n        float _6256 = dot(_715.fa_ct_vpw, _6251);\n        if (_6256 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6274 = float2(dot(_715.fa_ct_vpx, _6251), dot(_715.fa_ct_vpy, _6251)) / float2(_6256);\n        float _6278 = _6274.x * 0.5;\n        float _6279 = _6278 + 0.5;\n        if (_715.fa_ct_a.y > 0.5)\n        {\n            _6283 = (_6274.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6283 = 0.5 - (_6274.y * 0.5);\n        }\n        bool _6299 = _6279 < 0.0;\n        bool _6306;\n        if (!_6299)\n        {\n            _6306 = _6279 >= 1.0;\n        }\n        else\n        {\n            _6306 = _6299;\n        }\n        bool _6313;\n        if (!_6306)\n        {\n            _6313 = _6283 < 0.0;\n        }\n        else\n        {\n            _6313 = _6306;\n        }\n        bool _6320;\n        if (!_6313)\n        {\n            _6320 = _6283 >= 1.0;\n        }\n        else\n        {\n            _6320 = _6313;\n        }\n        if (_6320)\n        {\n            break;\n        }\n        float4 _6344 = fa_screen_tex.read(uint2(clamp(int2(float2(_6279, _6283) * _715.fa_ct_a.zw), int2(0), int2(_715.fa_ct_a.zw) - int2(1))), 0);\n        if (_6344.w < 0.5)\n        {\n            continue;\n        }\n        float _6362 = (dot(_715.fa_ct_fwd.xyz, _6245) + _715.fa_ct_fwd.w) - _6344.x;\n        if ((_6362 > _6209) && (_6362 < _6214))\n        {\n            occ = fast::max(occ, (1.0 - (_6237 * _6237)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6279, 0.5 - _6278), fast::min(_6283, 1.0 - _6283))));\n        }\n    }\n    return 1.0 - (occ * _6195);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7045 = fa_baked_keep(param, _715, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7045 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _715, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7071 = fa_light_sample_n(param_2, param_3, param_4, _715, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _11518 = _7071.color;\n    float _11519 = _7071.attenuation;\n    float _11520 = _7071.shadow;\n    bool _7074 = _7071.type == 0;\n    if (_7074 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7071.direction;\n        float _7085 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11520 = _7085;\n        _11518 *= _7085;\n    }\n    else\n    {\n        bool _7096 = _7071.type != 0;\n        bool _7102;\n        if (_7096)\n        {\n            _7102 = _11519 > 0.0;\n        }\n        else\n        {\n            _7102 = _7096;\n        }\n        if (_7102)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _715);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7071.direction;\n            float _7121 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _715, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex, fa_screen_tex);\n            _11520 = _7121;\n            _11518 *= _7121;\n        }\n    }\n    bool _7131 = _715.fa_ct_a.x > 0.5;\n    bool _7137;\n    if (_7131)\n    {\n        _7137 = _11519 > 0.0;\n    }\n    else\n    {\n        _7137 = _7131;\n    }\n    if (_7137)\n    {\n        float _7144;\n        if (_7074)\n        {\n            _7144 = 1000000000.0;\n        }\n        else\n        {\n            _7144 = _7071._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7071.direction;\n        float param_18 = _7144;\n        float _7162 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _715, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2412, fa_screen_tex);\n        _11520 *= _7162;\n        _11518 *= _7162;\n    }\n    float _7175 = _11519;\n    float _7176 = _7175 * _7045;\n    _11519 = _7176;\n    float3 _7180 = _11518;\n    float3 _7181 = _7180 * _7045;\n    _11518 = _7181;\n    return LightSample{ _7071.direction, _7181, _7176, _11520, _7071._distance, _7071.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7252 = v - (n * dot(v, n));\n    float3 t = _7252;\n    float _7256 = dot(_7252, _7252);\n    float l2 = _7256;\n    if (_7256 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7266;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7266 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7266 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7266;\n        l2 = dot(_7266, _7266);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7653;\n    if ((j == 0) || (j == 7))\n    {\n        _7653 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7663;\n        if ((j == 3) || (j == 4))\n        {\n            _7663 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7663 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7653 = _7663;\n    }\n    float _7684;\n    if ((j == 1) || (j == 2))\n    {\n        _7684 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7693;\n        if ((j == 5) || (j == 6))\n        {\n            _7693 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7693 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7684 = _7693;\n    }\n    return (pc + (ex * _7653)) + (ey * _7684);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7301 = dot(a, a);\n    float _7305 = dot(b, b);\n    if ((_7301 < 1.0000000195414813782625560981111e-24) || (_7305 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7319 = a * rsqrt(_7301);\n    float3 _7324 = b * rsqrt(_7305);\n    float _7328 = dot(_7319, _7324);\n    float _7331 = abs(_7328);\n    float g = (((((((((((0.0416471660137176513671875 * _7331) - 0.1924748718738555908203125) * _7331) + 0.4179156124591827392578125) * _7331) - 0.616057217121124267578125) * _7331) + 0.777722418308258056640625) * _7331) - 0.999542415142059326171875) * _7331) + 1.570791721343994140625;\n    if (_7328 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7328 * _7328), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7319, _7324) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7388 = a.z > 0.0;\n    bool _7392 = b.z > 0.0;\n    if (_7388 && _7392)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7388 != _7392)\n        {\n            float3 _7427 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7427.z = 0.0;\n            if (_7388)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7427;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7427;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7427;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7427;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7476 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7502 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7528 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7554 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7476;\n    float3 param_1 = _7502;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7502;\n    float3 param_7 = _7528;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7528;\n    float3 param_13 = _7554;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7554;\n    float3 param_19 = _7476;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7722 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7740;\n    for (int k = 0; k < (2 * _7722); k++)\n    {\n        bool _7737 = k >= _7722;\n        if (_7737)\n        {\n            _7740 = k - _7722;\n        }\n        else\n        {\n            _7740 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7722 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7786 = 2 * _7740;\n            int param_4 = _7786 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7786 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7786 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7737));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7834 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7737)\n        {\n            float2 _11790 = sum;\n            _11790.y = _11790.y + _7834;\n            sum = _11790;\n        }\n        else\n        {\n            float2 _11793 = sum;\n            _11793.x = _11793.x + _7834;\n            sum = _11793;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7858 = fa_light_base(param, _715);\n    int param_1 = _7858;\n    int param_2 = _7858 + 1;\n    int param_3 = _7858 + 2;\n    int param_4 = _7858 + 4;\n    float4 _7880 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7858 + 5;\n    float4 _7885 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7858 + 6;\n    float4 _7890 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7891 = _7890.w;\n    float3 _7896 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7898 = _7891 < 1.5;\n    bool _7905;\n    if (_7898)\n    {\n        _7905 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7896) >= 0.0;\n    }\n    else\n    {\n        _7905 = _7898;\n    }\n    if (_7905)\n    {\n        return float3(0.0);\n    }\n    bool _7914 = (_7891 > 0.5) && _7898;\n    float _7918 = _7914 ? 1.0539000034332275390625 : 1.0;\n    float3 _7921 = _7880.xyz;\n    float _7923 = _7880.w;\n    float3 _7929 = _7885.xyz;\n    float _7931 = _7885.w;\n    float3 up = _7929 * (_7931 * _7918);\n    float _7937;\n    if (_7914)\n    {\n        _7937 = (3.1415927410125732421875 * _7923) * _7923;\n    }\n    else\n    {\n        _7937 = (4.0 * _7923) * _7931;\n    }\n    if (_7891 > 1.5)\n    {\n        float3 _7963 = cross(_7921, -_7896);\n        float3 perp = _7963;\n        float _7967 = dot(_7963, _7963);\n        float3 _7970;\n        if (_7967 > 1.0000000133514319600180897396058e-10)\n        {\n            _7970 = perp * rsqrt(_7967);\n        }\n        else\n        {\n            _7970 = _7929;\n        }\n        perp = _7970;\n        up = _7970 * _7931;\n    }\n    float _7991 = fast::max(_7937, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8001 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8001;\n    float3 param_10 = n;\n    float3 param_11 = _7896;\n    float3 param_12 = _8001;\n    float3 param_13 = n;\n    float3 param_14 = _7921 * (_7923 * _7918);\n    float3 param_15 = _8001;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8032 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _8032;\n    float2 param_21 = _8032 + float2(64.0, 0.0);\n    float4 _8042 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7891;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8054 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8054.x) + (((f0 * _8042.x) + ((float3(f90) - f0) * _8042.y)) * _8054.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7896, _7896)) + _7991) / _7991) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _715) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5746 = 1.0 / alpha;\n    return ((2.0 + _5746) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5746)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5781 = fast::max(dot(L.nc, l), 0.0);\n    float _5787 = fast::max(dot(L.nc, h), 0.0);\n    float _5796 = ((_5787 * _5787) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5796) * _5796)) * (0.5 / fast::max(mix((2.0 * _5781) * L.coat_ndv, _5781 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5781)) * _5781;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8091;\n    if (bool(L.sheen_on))\n    {\n        _8091 = L.sheen_scale;\n    }\n    else\n    {\n        _8091 = 1.0;\n    }\n    float3 result = base * (L.keep * _8091);\n    float3 _8104 = fast::normalize(l + v);\n    int param = li;\n    float3 _8115 = fa_light_rgb(param, _715, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8124 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8104), 0.0);\n        float param_3 = _8124;\n        float param_4 = ndv;\n        result += ((L.sheen * _8115) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8124)) * _8124) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8104;\n        float param_8 = fast::max(dot(v, _8104), 0.0);\n        result += (_8115 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5649 = tdh / at;\n    float _5653 = bdh / ab;\n    float _5665 = ((_5649 * _5649) + (_5653 * _5653)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5665) * _5665);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5849 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5853 = fast::max(_5849 * 0.25, 1.0);\n    float _5875 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5879 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5875) * powr(sqrt(fast::max(1.0 - (_5875 * _5875), 0.0)), _5849)) * (_5849 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5879) * powr(sqrt(fast::max(1.0 - (_5879 * _5879), 0.0)), _5853)) * (_5853 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5926 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5939 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6005 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6005) * _6005);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5939 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5926);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5939;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5939 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5926, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5926));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4911 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4914 = _4911.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4914 * _4914, exp2((-9.27999973297119140625) * ndv)) * _4914) + _4911.y)) + _4911.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4342 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4349 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4356 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4362 = dot(bx.xyz, d);\n    float _4366 = dot(by.xyz, d);\n    float _4370 = dot(bz.xyz, d);\n    float _4376;\n    if (_4362 > 9.9999999747524270787835121154785e-07)\n    {\n        _4376 = (1.0 - _4342) / _4362;\n    }\n    else\n    {\n        float _4390;\n        if (_4362 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4390 = ((-1.0) - _4342) / _4362;\n        }\n        else\n        {\n            _4390 = 1000000015047466219876688855040.0;\n        }\n        _4376 = _4390;\n    }\n    float tx = _4376;\n    float _4407;\n    if (_4366 > 9.9999999747524270787835121154785e-07)\n    {\n        _4407 = (1.0 - _4349) / _4366;\n    }\n    else\n    {\n        float _4420;\n        if (_4366 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4420 = ((-1.0) - _4349) / _4366;\n        }\n        else\n        {\n            _4420 = 1000000015047466219876688855040.0;\n        }\n        _4407 = _4420;\n    }\n    float ty = _4407;\n    float _4436;\n    if (_4370 > 9.9999999747524270787835121154785e-07)\n    {\n        _4436 = (1.0 - _4356) / _4370;\n    }\n    else\n    {\n        float _4449;\n        if (_4370 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4449 = ((-1.0) - _4356) / _4370;\n        }\n        else\n        {\n            _4449 = 1000000015047466219876688855040.0;\n        }\n        _4436 = _4449;\n    }\n    float _4461 = tx;\n    float _4464 = (_4461 > 0.0) ? _4461 : 1000000015047466219876688855040.0;\n    tx = _4464;\n    float _4465 = ty;\n    float _4468 = (_4465 > 0.0) ? _4465 : 1000000015047466219876688855040.0;\n    ty = _4468;\n    float _4478 = fast::min(_4464, fast::min(_4468, (_4436 > 0.0) ? _4436 : 1000000015047466219876688855040.0));\n    if (_4478 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4494 = (fa_world_pos + (d * _4478)) - posw.xyz;\n    float3 _4499;\n    if (dot(_4494, _4494) > 1.0000000133514319600180897396058e-10)\n    {\n        _4499 = fast::normalize(_4494);\n    }\n    else\n    {\n        _4499 = d;\n    }\n    return _4499;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4174;\n    if (lv == 0)\n    {\n        _4174 = 0.0;\n    }\n    else\n    {\n        _4174 = res + 2.0;\n    }\n    float _4184;\n    if (lv == 0)\n    {\n        _4184 = 0.0;\n    }\n    else\n    {\n        _4184 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4174, _4184)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4230;\n    if (res > 64.5)\n    {\n        _4230 = 5.0;\n    }\n    else\n    {\n        _4230 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4245 = fast::clamp(rough, 0.0, 1.0) * (_4230 - 1.0);\n    int _4252 = int(fast::min(floor(_4245), _4230 - 2.0));\n    float _4257 = _4245 - float(_4252);\n    float3 param = d;\n    float2 _4261 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4252;\n    float2 param_4 = _4261;\n    float3 _4271 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4257 < 0.00200000009499490261077880859375)\n    {\n        return _4271;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4252 + 1;\n    float2 param_8 = _4261;\n    return mix(_4271, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4257));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _715, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4525 = (1.0 - _715.fa_rpa_tile.w) - _715.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4529 = _4525 > 0.0005000000237487256526947021484375;\n    bool _4536;\n    if (_4529)\n    {\n        _4536 = _715.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4536 = _4529;\n    }\n    if (_4536)\n    {\n        float _4542 = rough * rough;\n        float _4573 = 0.60000002384185791015625 * _4542;\n        outc = mix(mix(_715.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_715.fa_env_horizon.xyz, _715.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4542)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4573, 0.0500000007450580596923828125 + _4573, d.y))), ((_715.fa_env_sky.xyz + _715.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4542 * 0.60000002384185791015625)) * _4525;\n    }\n    float4 _4637;\n    float4 _4658;\n    float4 _4672;\n    float4 _4686;\n    float4 _4700;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _715.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4525;\n        bool _4627;\n        if (_4529)\n        {\n            _4627 = _715.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4627 = _4529;\n        }\n        bool run = _4627;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4637 = _715.fa_rpa_tile;\n            }\n            else\n            {\n                _4637 = _715.fa_rpb_tile;\n            }\n            origin = _4637.xy;\n            res = _4637.z;\n            wgt = _4637.w;\n            run = _4637.w > 0.0;\n            if (t == 1)\n            {\n                _4658 = _715.fa_rpa_pos;\n            }\n            else\n            {\n                _4658 = _715.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4672 = _715.fa_rpa_bx;\n            }\n            else\n            {\n                _4672 = _715.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4686 = _715.fa_rpa_by;\n            }\n            else\n            {\n                _4686 = _715.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4700 = _715.fa_rpa_bz;\n            }\n            else\n            {\n                _4700 = _715.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4658;\n                float4 param_2 = _4672;\n                float4 param_3 = _4686;\n                float4 param_4 = _4700;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_715);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _715, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5469 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5469, _5469) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5469), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5497;\n            if (L.aniso >= 0.0)\n            {\n                _5497 = L.b;\n            }\n            else\n            {\n                _5497 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5497, v), _5497), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5528 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5528.x) + (float3(L.f90) * _5528.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5598 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5598.x) + _5598.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _715, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _715)\n{\n    return fast::max(floor(_715.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _715)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _715).y;\n    }\n    return float2(_715.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6465 = fa_xm_size(param, _715);\n    int param_1 = k;\n    float2 _6469 = fa_xm_origin(param_1, _715);\n    float2 _6475 = (uv * _6465) - float2(0.5);\n    float2 _6478 = fract(_6475);\n    float2 _6481 = floor(_6475);\n    float2 param_2 = _6465;\n    float2 param_3 = _6469;\n    float2 param_4 = _6481;\n    float2 param_5 = _6465;\n    float2 param_6 = _6469;\n    float2 param_7 = _6481 + float2(1.0, 0.0);\n    float2 param_8 = _6465;\n    float2 param_9 = _6469;\n    float2 param_10 = _6481 + float2(0.0, 1.0);\n    float2 param_11 = _6465;\n    float2 param_12 = _6469;\n    float2 param_13 = _6481 + float2(1.0);\n    float4 _6523 = float4(_6478.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6523), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6523), float4(_6478.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6542 = fast::max(_715.fa_tr_b.w - 1.0, 0.0);\n    float _6546 = fast::clamp(lod, 0.0, _6542);\n    int _6550 = int(floor(_6546));\n    int param = _6550;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1, _715, fa_shadow_smp, fa_screen_tex);\n    float _6560 = float(_6550);\n    float _6561 = _6546 - _6560;\n    bool _6563 = _6561 > 0.001000000047497451305389404296875;\n    bool _6570;\n    if (_6563)\n    {\n        _6570 = _6560 < _6542;\n    }\n    else\n    {\n        _6570 = _6563;\n    }\n    if (_6570)\n    {\n        int param_2 = _6550 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _715, fa_shadow_smp, fa_screen_tex), float4(_6561));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6596 = fa_env_brdf(param, param_1);\n    float3 _6620 = ((float3(1.0) - fast::clamp((f0 * _6596.x) + (float3(f90) * _6596.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6620;\n    float _6626 = fast::max(s.thickness, 0.0);\n    bool _6631 = _6626 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6631)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6626);\n    }\n    bool _6656 = _715.fa_tr_a.w > 1.5;\n    bool _6662;\n    if (_6656)\n    {\n        _6662 = _715.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6662 = _6656;\n    }\n    bool _6669;\n    if (!_6662)\n    {\n        _6669 = _715.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6669 = _6662;\n    }\n    if (_6669)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6684 = float4(fa_world_pos, 1.0);\n    float _6689 = dot(_715.fa_ct_vpw, _6684);\n    float2 uv0 = float2(0.5);\n    if (_6689 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6707 = float2(dot(_715.fa_ct_vpx, _6684), dot(_715.fa_ct_vpy, _6684)) / float2(_6689);\n        float _6715;\n        if (_715.fa_ct_a.y > 0.5)\n        {\n            _6715 = (_6707.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6715 = 0.5 - (_6707.y * 0.5);\n        }\n        uv0 = float2((_6707.x * 0.5) + 0.5, _6715);\n    }\n    if (_715.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6736 = fa_xm_size(param_2, _715);\n        float2 _6744 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6736);\n        if (fa_screen_tex.read(uint2(int2(_6744)), 0).w > 0.5)\n        {\n            int _6764 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6787 = abs(dx) > _6764;\n                    bool _6795;\n                    if (!_6787)\n                    {\n                        _6795 = abs(dy) > _6764;\n                    }\n                    else\n                    {\n                        _6795 = _6787;\n                    }\n                    if (_6795)\n                    {\n                        continue;\n                    }\n                    float4 _6816 = fa_screen_tex.read(uint2(int2(fast::clamp(_6744 + float2(float(dx), float(dy)), float2(0.0), _6736 - float2(1.0)))), 0);\n                    if (_6816.w > 0.5)\n                    {\n                        acc += _6816.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6620 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6631)\n    {\n        float4 _6864 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6626), 1.0);\n        float _6869 = dot(_715.fa_ct_vpw, _6864);\n        uv = float2(0.5);\n        if (_6869 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6886 = float2(dot(_715.fa_ct_vpx, _6864), dot(_715.fa_ct_vpy, _6864)) / float2(_6869);\n            float _6894;\n            if (_715.fa_ct_a.y > 0.5)\n            {\n                _6894 = (_6886.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6894 = 0.5 - (_6886.y * 0.5);\n            }\n            uv = float2((_6886.x * 0.5) + 0.5, _6894);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_715.fa_tr_b.w - 1.0, 0.0);\n    float4 _6928 = fa_xm_sample(param_3, param_4, _715, fa_shadow_smp, fa_screen_tex);\n    bool _6932 = _715.fa_tr_a.w > 1.10000002384185791015625;\n    bool _6938;\n    if (_6932)\n    {\n        _6938 = _715.fa_tr_a.w < 1.5;\n    }\n    else\n    {\n        _6938 = _6932;\n    }\n    if (_6938)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)) * (1.0 - fast::clamp(_6928.w, 0.0, 1.0)), 0.0, 0.980000019073486328125);\n    }\n    return through * _6928.xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2412)\n{\n    if (_2412.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3371 = int(_2412.fa_shadow_cfg.x + 0.5);\n    float _3381 = dot(world - _2412.fa_shadow_eye.xyz, _2412.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3386 = _3371 > 0;\n    bool _3395;\n    if (_3386)\n    {\n        int param = _3371 - 1;\n        _3395 = _3381 <= fa_shadow_split_at(param, _2412);\n    }\n    else\n    {\n        _3395 = _3386;\n    }\n    if (_3395)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3401 = _3371 > 1;\n        bool _3408;\n        if (_3401)\n        {\n            _3408 = _3381 > _2412.fa_shadow_split.x;\n        }\n        else\n        {\n            _3408 = _3401;\n        }\n        if (_3408)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3414 = _3371 > 2;\n        bool _3421;\n        if (_3414)\n        {\n            _3421 = _3381 > _2412.fa_shadow_split.y;\n        }\n        else\n        {\n            _3421 = _3414;\n        }\n        if (_3421)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3427 = _3371 > 3;\n        bool _3434;\n        if (_3427)\n        {\n            _3434 = _3381 > _2412.fa_shadow_split.z;\n        }\n        else\n        {\n            _3434 = _3427;\n        }\n        if (_3434)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8262 = int2(frag) & int2(3);\n    int _8265 = _8262.x;\n    int _8268 = _8262.y;\n    int _8269 = _8268 & 1;\n    int _8282 = _8268 >> 1;\n    return (float((4 * ((2 * ((_8265 & 1) ^ _8269)) + _8269)) + ((2 * ((_8265 >> 1) ^ _8282)) + _8282)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _715, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8305 = _715.fa_retro.z > 0.5;\n    if (_8305)\n    {\n        float3 param = c;\n        float3 _8310 = fa_linear_to_srgb(param);\n        c = _8310;\n    }\n    float _8315 = exp2(_715.fa_retro.x) - 1.0;\n    float _8320;\n    if (_715.fa_retro.y > 0.5)\n    {\n        float _8330;\n        if (gl_FragCoord.x >= _715.fa_stereo_px.x)\n        {\n            _8330 = _715.fa_stereo_px.x;\n        }\n        else\n        {\n            _8330 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8330, 0.0);\n        _8320 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8320 = 0.5;\n    }\n    c = floor((c * _8315) + float3(_8320)) / float3(_8315);\n    if (_8305)\n    {\n        float3 param_2 = c;\n        float3 _8360 = fa_srgb_to_linear(param_2);\n        c = _8360;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _715 [[buffer(1)]], constant fa_shadows& _2412 [[buffer(7)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11039 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11039 = -_11039;\n    }\n    float2 param = in.fa_uv;\n    float2 _10177 = fa_retro_uv(param, _715, gl_FragCoord);\n    bool _10184 = _715.fa_stereo_px.x > 0.0;\n    bool _10192;\n    if (_10184)\n    {\n        _10192 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n    }\n    else\n    {\n        _10192 = _10184;\n    }\n    float4 _10193;\n    if (_10192)\n    {\n        _10193 = _715.fa_camera_pos_r;\n    }\n    else\n    {\n        _10193 = _715.fa_camera_pos;\n    }\n    float3 _10205 = fast::normalize(_10193.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _715, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11039, in.fa_world_tangent, _10177, in.fa_vertex_color, _10205, short(gl_FrontFacing) };\n    Surface _10213 = fa_standard_surface(param_2, _715, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11070 = _10213.albedo;\n    float _11071 = _10213.alpha;\n    float3 _11072 = _10213.normal;\n    float _11073 = _10213.metallic;\n    float _11074 = _10213.roughness;\n    float _11075 = _10213.occlusion;\n    float3 _11076 = _10213.emission;\n    float _11077 = _10213.clearcoat;\n    float _11078 = _10213.clearcoat_roughness;\n    float3 _11079 = _10213.sheen_color;\n    float _11080 = _10213.sheen_roughness;\n    float _11081 = _10213.anisotropy;\n    float _11082 = _10213.anisotropy_rotation;\n    float _11083 = _10213.specular;\n    float _11084 = _10213.ior;\n    float3 _11085 = _10213.specular_color;\n    float _11086 = _10213.transmission;\n    float _11087 = _10213.thickness;\n    float3 _11088 = _10213.attenuation_color;\n    float _11089 = _10213.attenuation_distance;\n    float _11090 = _10213.hair;\n    float _11091 = _10213.hair_shift;\n    float _11092 = _10213.hair_secondary_shift;\n    float3 _11093 = _10213.hair_secondary_color;\n    float _11094 = _10213.hair_wrap;\n    float2 _11095 = _10213.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11039, in.fa_world_tangent, _10177, in.fa_vertex_color, _10205, short(gl_FrontFacing) };\n    Surface param_4 = _10213;\n    surface(param_3, param_4, points);\n    _11070 = param_4.albedo;\n    _11071 = param_4.alpha;\n    _11072 = param_4.normal;\n    _11073 = param_4.metallic;\n    _11074 = param_4.roughness;\n    _11075 = param_4.occlusion;\n    _11076 = param_4.emission;\n    _11077 = param_4.clearcoat;\n    _11078 = param_4.clearcoat_roughness;\n    _11079 = param_4.sheen_color;\n    _11080 = param_4.sheen_roughness;\n    _11081 = param_4.anisotropy;\n    _11082 = param_4.anisotropy_rotation;\n    _11083 = param_4.specular;\n    _11084 = param_4.ior;\n    _11085 = param_4.specular_color;\n    _11086 = param_4.transmission;\n    _11087 = param_4.thickness;\n    _11088 = param_4.attenuation_color;\n    _11089 = param_4.attenuation_distance;\n    _11090 = param_4.hair;\n    _11091 = param_4.hair_shift;\n    _11092 = param_4.hair_secondary_shift;\n    _11093 = param_4.hair_secondary_color;\n    _11094 = param_4.hair_wrap;\n    _11095 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _11039;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11070 = param_7;\n    _11072 = param_8;\n    if (_715.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _11070, _11071, _11072, _11073, _11074, _11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, _11092, _11093, _11094, _11095 };\n        float3 param_10 = _11039;\n        fa_apply_weather(param_9, param_10, fa_footprint, _715, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11070 = param_9.albedo;\n        _11071 = param_9.alpha;\n        _11072 = param_9.normal;\n        _11073 = param_9.metallic;\n        _11074 = param_9.roughness;\n        _11075 = param_9.occlusion;\n        _11076 = param_9.emission;\n        _11077 = param_9.clearcoat;\n        _11078 = param_9.clearcoat_roughness;\n        _11079 = param_9.sheen_color;\n        _11080 = param_9.sheen_roughness;\n        _11081 = param_9.anisotropy;\n        _11082 = param_9.anisotropy_rotation;\n        _11083 = param_9.specular;\n        _11084 = param_9.ior;\n        _11085 = param_9.specular_color;\n        _11086 = param_9.transmission;\n        _11087 = param_9.thickness;\n        _11088 = param_9.attenuation_color;\n        _11089 = param_9.attenuation_distance;\n        _11090 = param_9.hair;\n        _11091 = param_9.hair_shift;\n        _11092 = param_9.hair_secondary_shift;\n        _11093 = param_9.hair_secondary_color;\n        _11094 = param_9.hair_wrap;\n        _11095 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_715.fa_emissive.w > 0.5)\n    {\n        result = _11070;\n    }\n    else\n    {\n        float3 _10265 = fast::normalize(_11072);\n        float _10272 = fast::clamp(_11073, 0.0, 1.0);\n        float _10276 = fast::clamp(_11074, 0.0500000007450580596923828125, 1.0);\n        float _10280 = _10276 * _10276;\n        float _10284 = _10280 * _10280;\n        float _10289 = fast::max(dot(_10265, _10205), 9.9999997473787516355514526367188e-05);\n        float _10295 = 1.0 - _10272;\n        float _10296 = fast::clamp(_11086, 0.0, 1.0) * _10295;\n        float3 _10305 = (_11070 * _10295) * (1.0 - _10296);\n        float3 _10312 = mix(float3(0.039999999105930328369140625), _11070, float3(_10272));\n        float3 f0 = _10312;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _11039, in.fa_world_tangent, _10177, in.fa_vertex_color, _10205, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _11070, _11071, _11072, _11073, _11074, _11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, _11092, _11093, _11094, _11095 };\n        float3 param_13 = _10265;\n        float3 param_14 = _10205;\n        float param_15 = _10272;\n        float param_16 = _10276;\n        float3 param_17 = _10312;\n        FaLayers _10328 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10265;\n        float3 lit = (fa_indirect_diffuse(param_18, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10305) * _11075;\n        if (_10328.on)\n        {\n            lit *= _10328.base_scale;\n        }\n        int _10350 = fa_cl_ndir + fa_cl_local;\n        float _10438;\n        for (int ln = 0; ln < _10350; ln++)\n        {\n            int param_19 = ln;\n            int _10363 = fa_cl_light(param_19, _715, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10363;\n            if (fa_baked_keep(param_20, _715, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _11039;\n            bool _10376 = _715.fa_leaf_a.x > 0.0;\n            bool _10383;\n            if (_10376)\n            {\n                int param_21 = _10363;\n                _10383 = fa_light_type(param_21, _715, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _10383 = _10376;\n            }\n            if (_10383)\n            {\n                int param_22 = _10363;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _11039;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24, _715, fa_light_tex, fa_shadow_smp);\n            }\n            int param_25 = _10363;\n            float3 param_26 = in.fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _10402 = fa_light_shadowed(param_25, param_26, param_27, fa_rt_slope, _715, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2412, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _10409 = dot(_10265, _10402.direction);\n            float _10410 = fast::max(_10409, 0.0);\n            float _10416 = _10402.attenuation * _10402.shadow;\n            float3 _10421 = fast::normalize(_10402.direction + _10205);\n            float _10426 = fast::max(dot(_10265, _10421), 0.0);\n            float _10431 = fast::max(dot(_10205, _10421), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10328.on)\n                {\n                    _10438 = _10328.f90;\n                }\n                else\n                {\n                    _10438 = 1.0;\n                }\n                int param_28 = _10363;\n                float3 param_29 = in.fa_world_pos;\n                float3 param_30 = _10265;\n                float3 param_31 = _10205;\n                float3 param_32 = _10305;\n                float3 param_33 = f0;\n                float param_34 = _10438;\n                float param_35 = _10276;\n                float param_36 = _10289;\n                float param_37 = _10416;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, _715, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10328.on)\n                {\n                    FaLayers param_38 = _10328;\n                    float3 param_39 = area;\n                    int param_40 = _10363;\n                    float3 param_41 = _10265;\n                    float3 param_42 = _10205;\n                    float3 param_43 = _10402.direction;\n                    float param_44 = _10289;\n                    float param_45 = _10416;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, _715, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10328.on)\n                {\n                    FaLayers param_46 = _10328;\n                    float3 param_47 = _10305;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10265;\n                    float3 param_50 = _10205;\n                    float3 param_51 = _10402.direction;\n                    float3 param_52 = _10421;\n                    float param_53 = _10410;\n                    float param_54 = _10289;\n                    float param_55 = _10426;\n                    float param_56 = _10431;\n                    float param_57 = _10280;\n                    float param_58 = _10284;\n                    int param_59 = _10363;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59, _715, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10416));\n                }\n                else\n                {\n                    float _10540 = ((_10426 * _10426) * (_10284 - 1.0)) + 1.0;\n                    int param_60 = _10363;\n                    lit += (((_10305 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10431, 5.0))) * (((_10284 / ((3.1415927410125732421875 * _10540) * _10540)) * (0.5 / fast::max(mix((2.0 * _10410) * _10289, _10410 + _10289, _10280), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10410))) * (fa_light_rgb(param_60, _715, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10410 * _10416));\n                }\n            }\n            if (_10376 && (!fa_light_is_area))\n            {\n                float _10608 = fast::clamp(-_10409, 0.0, 1.0);\n                if (_10608 > 0.0)\n                {\n                    int param_61 = _10363;\n                    lit += (((_10305 * _715.fa_leaf_b.xyz) * (fa_light_rgb(param_61, _715, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_10416 * _10608) * powr(fast::clamp(dot(_10205, -_10402.direction), 9.9999997473787516355514526367188e-05, 1.0), _715.fa_leaf_a.y)) * _715.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10328;\n        float3 param_63 = _10265;\n        float3 param_64 = _10205;\n        float3 param_65 = f0;\n        float param_66 = _10276;\n        float param_67 = _11075;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67, _715, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10296 > 0.0)\n        {\n            float _10669;\n            if (_10328.on)\n            {\n                _10669 = _10328.f90;\n            }\n            else\n            {\n                _10669 = 1.0;\n            }\n            float _10677;\n            if (_10328.on)\n            {\n                _10677 = _10328.base_scale;\n            }\n            else\n            {\n                _10677 = 1.0;\n            }\n            Surface param_68 = Surface{ _11070, _11071, _11072, _11073, _11074, _11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, _11092, _11093, _11094, _11095 };\n            float3 param_69 = _10265;\n            float3 param_70 = _10205;\n            float param_71 = _10276;\n            float3 param_72 = f0;\n            float param_73 = _10669;\n            float param_74 = _10677;\n            float param_75 = _10296;\n            float param_76 = fa_tr_blend;\n            float3 _10701 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, _715, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_76;\n            lit += _10701;\n        }\n        result = lit;\n    }\n    float3 _10708 = result;\n    float3 _10709 = _10708 + _11076;\n    result = _10709;\n    float3 param_77 = _10709;\n    float3 param_78 = in.fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78, _2412);\n    bool _10718 = _715.fa_fog.w > 0.0;\n    bool _10725;\n    if (!_10718)\n    {\n        _10725 = _715.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10725 = _10718;\n    }\n    if (_10725)\n    {\n        bool _10741;\n        if (_10184)\n        {\n            _10741 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n        }\n        else\n        {\n            _10741 = _10184;\n        }\n        float4 _10742;\n        if (_10741)\n        {\n            _10742 = _715.fa_camera_pos_r;\n        }\n        else\n        {\n            _10742 = _715.fa_camera_pos;\n        }\n        float3 _10752 = in.fa_world_pos - _10742.xyz;\n        float _10758 = dot(_10752, _715.fa_fog_c.xyz);\n        bool _10762 = _715.fa_fog_c.w > 0.5;\n        float _10763;\n        if (_10762)\n        {\n            _10763 = _10758;\n        }\n        else\n        {\n            _10763 = length(_10752);\n        }\n        float _10775 = _10763 - _715.fa_fog_b.x;\n        if (_10775 > 0.0)\n        {\n            float _10784 = _715.fa_fog.w * _10775;\n            float tau = _10784 * _10784;\n            if (_715.fa_fog_b.y > 0.0)\n            {\n                float _10800;\n                if (_10762)\n                {\n                    _10800 = in.fa_world_pos.y - (_715.fa_fog_c.y * _10758);\n                }\n                else\n                {\n                    bool _10820;\n                    if (_10184)\n                    {\n                        _10820 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10820 = _10184;\n                    }\n                    float4 _10821;\n                    if (_10820)\n                    {\n                        _10821 = _715.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10821 = _715.fa_camera_pos;\n                    }\n                    _10800 = _10821.y;\n                }\n                float _10840 = mix(_10800, in.fa_world_pos.y, fast::clamp(_715.fa_fog_b.x / _10763, 0.0, 1.0));\n                float _10844 = in.fa_world_pos.y - _10840;\n                float _10849 = _10840 - _715.fa_fog_b.z;\n                float _10854 = in.fa_world_pos.y - _715.fa_fog_b.z;\n                bool _10857 = _10849 <= 0.0;\n                bool _10858 = !_10857;\n                bool _10864;\n                if (_10858)\n                {\n                    _10864 = _715.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10864 = _10857;\n                }\n                float _10865;\n                if (_10864)\n                {\n                    _10865 = _715.fa_fog_b.y;\n                }\n                else\n                {\n                    _10865 = _715.fa_fog_b.y * exp(-fast::min(_715.fa_fog_b.w * _10849, 80.0));\n                }\n                bool _10892;\n                if (_10858)\n                {\n                    _10892 = _715.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10892 = _10857;\n                }\n                float _10893;\n                if (_10892)\n                {\n                    _10893 = _715.fa_fog_b.y * _10849;\n                }\n                else\n                {\n                    _10893 = (_715.fa_fog_b.y * (1.0 - exp(-fast::min(_715.fa_fog_b.w * _10849, 80.0)))) / _715.fa_fog_b.w;\n                }\n                bool _10918 = _10854 <= 0.0;\n                bool _10925;\n                if (!_10918)\n                {\n                    _10925 = _715.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10925 = _10918;\n                }\n                float _10926;\n                if (_10925)\n                {\n                    _10926 = _715.fa_fog_b.y * _10854;\n                }\n                else\n                {\n                    _10926 = (_715.fa_fog_b.y * (1.0 - exp(-fast::min(_715.fa_fog_b.w * _10854, 80.0)))) / _715.fa_fog_b.w;\n                }\n                float _10953;\n                if (abs(_10844) < 0.001000000047497451305389404296875)\n                {\n                    _10953 = _10865;\n                }\n                else\n                {\n                    _10953 = (_10926 - _10893) / _10844;\n                }\n                tau += (_10775 * fast::max(_10953, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_715.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10763 - _715.fa_retro_b.x) / fast::max(_715.fa_retro_b.y - _715.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _715.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11001 = fa_tr_blend;\n    float _11004 = fast::max(_11001, fast::min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11004;\n    if (_11004 > 0.0)\n    {\n        float _11010 = 1.0 - fa_tr_blend;\n        result /= float3(_11010);\n        _11071 *= _11010;\n    }\n    if (_715.fa_retro.x > 0.0)\n    {\n        float3 param_79 = result;\n        float3 _11027 = fa_retro_depth(param_79, _715, gl_FragCoord);\n        result = _11027;\n    }\n    out.fa_frag_color = float4(result, _11071);\n    return out;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "msl_buffer_n": 0
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_350",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _381)\n{\n    int _384 = int(_381.fa_skin_info.y);\n    return (_384 == (-2)) ? fa_anim_header : _384;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _381, thread uint& gl_VertexIndex)\n{\n    int _394 = fa_morph_header(fa_anim_header, _381);\n    if (_394 < 0)\n    {\n        return;\n    }\n    int param = _394;\n    float4 _403 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _409 = min(int(_403.x), 64);\n    int _413 = int(_403.y);\n    int _418 = max(int(_403.z), 1);\n    int _422 = int(_403.w);\n    int _425 = _422 & 1;\n    int _426 = 1 + _425;\n    int _430 = _426 + ((_422 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _413)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _469;\n    for (int i = 0; i < _409; i++)\n    {\n        int param_1 = (_394 + 1) + (i >> 1);\n        float4 _464 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _469 = _464.xy;\n        }\n        else\n        {\n            _469 = _464.zw;\n        }\n        int _487 = ((int(_469.x) * _413) + int(gl_VertexIndex)) * _430;\n        int param_2 = _487;\n        int param_3 = _418;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _469.y);\n        if (shading)\n        {\n            if (_425 != 0)\n            {\n                int param_4 = _487 + 1;\n                int param_5 = _418;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _469.y);\n            }\n            if ((_422 & 2) != 0)\n            {\n                int param_6 = _487 + _426;\n                int param_7 = _418;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _469.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _546 = tangent;\n    float3 _548 = _546.xyz + dt;\n    tangent.x = _548.x;\n    tangent.y = _548.y;\n    tangent.z = _548.z;\n    bool _562;\n    if (shading)\n    {\n        _562 = int(_381.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _562 = shading;\n    }\n    if (_562)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_422 & 2) != 0)\n        {\n            float4 _578 = tangent;\n            float4 _580 = tangent;\n            float4 _585 = tangent;\n            float3 _587 = _585.xyz * rsqrt(fast::max(dot(_578.xyz, _580.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _587.x;\n            tangent.y = _587.y;\n            tangent.z = _587.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _381, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _381, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points)\n{\n    bool _199 = _93.fa_stereo.x > 0.5;\n    int _200;\n    if (_199)\n    {\n        _200 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _200 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_200].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_200].pos.xyz;\n    int _230;\n    if (_199)\n    {\n        _230 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _230 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_230].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _93.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _130 = _93.fa_retro.x > 0.0;\n    bool _138;\n    if (_130)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _130;\n    }\n    if (_138)\n    {\n        float2 _151 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _152 = p;\n        float _155 = p.w;\n        float _166 = p.w;\n        float2 _167 = (floor(((_152.xy / float2(_155)) * _151) + float2(0.5)) / _151) * _166;\n        p.x = _167.x;\n        p.y = _167.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _179;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _179 = uv * p.w;\n    }\n    else\n    {\n        _179 = uv;\n    }\n    return _179;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _619 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float2 _763 = _619.uv;\n    VertexData param_6 = _619;\n    vertex0(param_6, _93, gl_InstanceIndex, fa_vs_points);\n    _763 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _648 = fa_view_proj_eye(_93, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _648;\n    float4 param_7 = _648;\n    float4 _651 = fa_retro_snap(param_7, _93);\n    clip = _651;\n    float2 param_8 = _763;\n    float4 param_9 = _651;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _93);\n    float inside = 1.0;\n    if (_93.fa_stereo.x > 0.5)\n    {\n        float _670 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _794 = clip;\n        inside = _794.w + (_670 * _794.x);\n        _794.x = (0.5 * _794.x) + ((0.5 * _670) * _794.w);\n        clip = _794;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _381 [[buffer(3)]], constant fa_inst_base& _724 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(_381.fa_skin_info.w);\n    fa_inst_begin(fa_inst_tint);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _381, gl_VertexIndex);\n    float4x4 param_3 = _724.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, gl_InstanceIndex, fa_vs_points, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_89",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_355",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_669",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _359 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _359) & 65535u);\n    return float((weights[i >> 1] >> _359) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _393)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_393.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _406 = int(_393.fa_skin_layout.x);\n    if (_406 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _423 = as_type<float>(weights[i]);\n            int _436 = base + ((int(joints[i]) + ((_423 < 0.0) ? 256 : 0)) * 3);\n            float _439 = abs(_423);\n            int param = _436;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _439);\n            int param_1 = _436 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _439);\n            int param_2 = _436 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _439);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _406)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _491 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_491 == 0.0)\n            {\n                break;\n            }\n            int _502 = base + (param_6 * 3);\n            total += _491;\n            int param_7 = _502;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _491);\n            int param_8 = _502 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _491);\n            int param_9 = _502 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _491);\n        }\n        if ((_406 < 8) && (total > 0.0))\n        {\n            float4 _540 = float4(total);\n            r0 /= _540;\n            r1 /= _540;\n            r2 /= _540;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _84.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points)\n{\n    bool _189 = _84.fa_stereo.x > 0.5;\n    int _190;\n    if (_189)\n    {\n        _190 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _190 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_190].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_190].pos.xyz;\n    int _220;\n    if (_189)\n    {\n        _220 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _220 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_220].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex)\n{\n    bool _91 = _84.fa_stereo.x > 0.5;\n    bool _101;\n    if (_91)\n    {\n        _101 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84.fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84.fa_view_proj;\n    }\n    return _103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _84)\n{\n    bool _120 = _84.fa_retro.x > 0.0;\n    bool _128;\n    if (_120)\n    {\n        _128 = p.w > 0.0;\n    }\n    else\n    {\n        _128 = _120;\n    }\n    if (_128)\n    {\n        float2 _141 = float2(_84.fa_retro.x * _84.fa_retro.y, _84.fa_retro.x) * 0.5;\n        float4 _142 = p;\n        float _145 = p.w;\n        float _156 = p.w;\n        float2 _157 = (floor(((_142.xy / float2(_145)) * _141) + float2(0.5)) / _141) * _156;\n        p.x = _157.x;\n        p.y = _157.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _84)\n{\n    float2 _169;\n    if (_84.fa_retro.z > 0.5)\n    {\n        _169 = uv * p.w;\n    }\n    else\n    {\n        _169 = uv;\n    }\n    return _169;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _614 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _84);\n    float2 _753 = _614.uv;\n    VertexData param_6 = _614;\n    vertex0(param_6, _84, gl_InstanceIndex, fa_vs_points);\n    _753 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _643 = fa_view_proj_eye(_84, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _643;\n    float4 param_7 = _643;\n    float4 _646 = fa_retro_snap(param_7, _84);\n    clip = _646;\n    float2 param_8 = _753;\n    float4 param_9 = _646;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _84);\n    float inside = 1.0;\n    if (_84.fa_stereo.x > 0.5)\n    {\n        float _665 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _788 = clip;\n        inside = _788.w + (_665 * _788.x);\n        _788.x = (0.5 * _788.x) + ((0.5 * _665) * _788.w);\n        clip = _788;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _84 [[buffer(0)]], constant fa_skin& _393 [[buffer(3)]], constant fa_inst_base& _695 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(_393.fa_skin_info.w);\n    float4x4 _709 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _393);\n    float4x4 param_3 = _695.fa_base_model * _709;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _84, gl_InstanceIndex, fa_vs_points, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_79",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_366",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_639",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _418)\n{\n    int _644 = int(_418.fa_skin_info.y);\n    return (_644 == (-2)) ? fa_anim_header : _644;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _418, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _654 = fa_morph_header(fa_anim_header, _418);\n    if (_654 < 0)\n    {\n        return;\n    }\n    int param = _654;\n    float4 _663 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _669 = min(int(_663.x), 64);\n    int _673 = int(_663.y);\n    int _678 = max(int(_663.z), 1);\n    int _682 = int(_663.w);\n    int _685 = _682 & 1;\n    int _686 = 1 + _685;\n    int _690 = _686 + ((_682 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _673)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _729;\n    for (int i = 0; i < _669; i++)\n    {\n        int param_1 = (_654 + 1) + (i >> 1);\n        float4 _724 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _729 = _724.xy;\n        }\n        else\n        {\n            _729 = _724.zw;\n        }\n        int _747 = ((int(_729.x) * _673) + int(gl_VertexIndex)) * _690;\n        int param_2 = _747;\n        int param_3 = _678;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _729.y);\n        if (shading)\n        {\n            if (_685 != 0)\n            {\n                int param_4 = _747 + 1;\n                int param_5 = _678;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _729.y);\n            }\n            if ((_682 & 2) != 0)\n            {\n                int param_6 = _747 + _686;\n                int param_7 = _678;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _729.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _806 = tangent;\n    float3 _808 = _806.xyz + dt;\n    tangent.x = _808.x;\n    tangent.y = _808.y;\n    tangent.z = _808.z;\n    bool _822;\n    if (shading)\n    {\n        _822 = int(_418.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _822 = shading;\n    }\n    if (_822)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_682 & 2) != 0)\n        {\n            float4 _838 = tangent;\n            float4 _840 = tangent;\n            float4 _845 = tangent;\n            float3 _847 = _845.xyz * rsqrt(fast::max(dot(_838.xyz, _840.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _847.x;\n            tangent.y = _847.y;\n            tangent.z = _847.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _418, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _418, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _384 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _384) & 65535u);\n    return float((weights[i >> 1] >> _384) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _418)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_418.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _431 = int(_418.fa_skin_layout.x);\n    if (_431 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _448 = as_type<float>(weights[i]);\n            int _461 = base + ((int(joints[i]) + ((_448 < 0.0) ? 256 : 0)) * 3);\n            float _464 = abs(_448);\n            int param = _461;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _464);\n            int param_1 = _461 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _464);\n            int param_2 = _461 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _464);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _431)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _516 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_516 == 0.0)\n            {\n                break;\n            }\n            int _527 = base + (param_6 * 3);\n            total += _516;\n            int param_7 = _527;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _516);\n            int param_8 = _527 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _516);\n            int param_9 = _527 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _516);\n        }\n        if ((_431 < 8) && (total > 0.0))\n        {\n            float4 _565 = float4(total);\n            r0 /= _565;\n            r1 /= _565;\n            r2 /= _565;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _283 = cross(model[1].xyz, model[2].xyz);\n    float _287 = (dot(model[0].xyz, _283) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_283 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _287, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _287), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points)\n{\n    bool _214 = _109.fa_stereo.x > 0.5;\n    int _215;\n    if (_214)\n    {\n        _215 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _215 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_215].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_215].pos.xyz;\n    int _245;\n    if (_214)\n    {\n        _245 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _245 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_245].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex)\n{\n    bool _116 = _109.fa_stereo.x > 0.5;\n    bool _126;\n    if (_116)\n    {\n        _126 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109.fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109.fa_view_proj;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _109)\n{\n    bool _145 = _109.fa_retro.x > 0.0;\n    bool _153;\n    if (_145)\n    {\n        _153 = p.w > 0.0;\n    }\n    else\n    {\n        _153 = _145;\n    }\n    if (_153)\n    {\n        float2 _166 = float2(_109.fa_retro.x * _109.fa_retro.y, _109.fa_retro.x) * 0.5;\n        float4 _167 = p;\n        float _170 = p.w;\n        float _181 = p.w;\n        float2 _182 = (floor(((_167.xy / float2(_170)) * _166) + float2(0.5)) / _166) * _181;\n        p.x = _182.x;\n        p.y = _182.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _109)\n{\n    float2 _194;\n    if (_109.fa_retro.z > 0.5)\n    {\n        _194 = uv * p.w;\n    }\n    else\n    {\n        _194 = uv;\n    }\n    return _194;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _879 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _109);\n    float2 _1033 = _879.uv;\n    VertexData param_6 = _879;\n    vertex0(param_6, _109, gl_InstanceIndex, fa_vs_points);\n    _1033 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _908 = fa_view_proj_eye(_109, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _908;\n    float4 param_7 = _908;\n    float4 _911 = fa_retro_snap(param_7, _109);\n    clip = _911;\n    float2 param_8 = _1033;\n    float4 param_9 = _911;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _109);\n    float inside = 1.0;\n    if (_109.fa_stereo.x > 0.5)\n    {\n        float _930 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1076 = clip;\n        inside = _1076.w + (_930 * _1076.x);\n        _1076.x = (0.5 * _1076.x) + ((0.5 * _930) * _1076.w);\n        clip = _1076;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _418 [[buffer(3)]], constant fa_inst_base& _981 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _418, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(_418.fa_skin_info.w);\n    float4x4 _995 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _418);\n    float4x4 param_6 = _981.fa_base_model * _995;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _109, gl_InstanceIndex, fa_vs_points, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_392",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_926",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _72)\n{\n    return _72.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _72)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _72.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points)\n{\n    bool _184 = _72.fa_stereo.x > 0.5;\n    int _186;\n    if (_184)\n    {\n        _186 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _186 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_186].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_186].pos.xyz;\n    int _215;\n    if (_184)\n    {\n        _215 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _215 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_215].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex)\n{\n    bool _81 = _72.fa_stereo.x > 0.5;\n    bool _91;\n    if (_81)\n    {\n        _91 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72.fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72.fa_view_proj;\n    }\n    return _93;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _72)\n{\n    bool _109 = _72.fa_retro.x > 0.0;\n    bool _117;\n    if (_109)\n    {\n        _117 = p.w > 0.0;\n    }\n    else\n    {\n        _117 = _109;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72.fa_retro.x * _72.fa_retro.y, _72.fa_retro.x) * 0.5;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / float2(_134)) * _130) + float2(0.5)) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _72)\n{\n    float2 _158;\n    if (_72.fa_retro.z > 0.5)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, constant fa_vel_params& _332, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _336;\n    if (has_prev)\n    {\n        _336 = _332.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _336 = has_prev;\n    }\n    fa_vtime = fa_time_now(_72);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _351 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _72);\n    float3 _553 = _351.world_pos;\n    float2 _556 = _351.uv;\n    VertexData param_6 = _351;\n    vertex0(param_6, _72, gl_InstanceIndex, fa_vs_points);\n    _553 = param_6.world_pos;\n    _556 = param_6.uv;\n    float4 _365 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _383 = fa_view_proj_eye(_72, gl_InstanceIndex) * _365;\n    float4 clip = _383;\n    float4 param_7 = _383;\n    float4 _389 = fa_retro_snap(param_7, _72);\n    clip = _389;\n    float2 param_8 = _556;\n    float4 param_9 = _389;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _72);\n    fa_pre_depth = -(_72.fa_light_vp * float4(_553, 1.0)).z;\n    fa_pre_r0 = float3(_72.fa_light_vp[0].x, _72.fa_light_vp[1].x, _72.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_72.fa_light_vp[0].y, _72.fa_light_vp[1].y, _72.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_72.fa_light_vp[0].z, _72.fa_light_vp[1].z, _72.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_336)\n    {\n        fa_vtime.x = _332.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _72);\n        vertex0(param_16, _72, gl_InstanceIndex, fa_vs_points);\n        fa_vel_cur = float3((_332.fa_vel_vp * _365).xyw);\n        fa_vel_prev = float3((_332.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _72 [[buffer(0)]], constant fa_vel_params& _332 [[buffer(2)]], constant fa_inst_base& _511 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _511.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _72, gl_InstanceIndex, fa_vs_points, _332, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _218, thread float4& gl_FragCoord)\n{\n    float2 _223;\n    if (_218.fa_retro_b.z > 0.5)\n    {\n        _223 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _223 = uv;\n    }\n    return _223;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _201 = fa_linear_to_srgb(param);\n        c = _201;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _210 = fa_srgb_to_linear(param_1);\n            c = _210;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _68;\n    if (bool(i.front_facing))\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _93 = fast::normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _121 = fast::normalize(((_93 * m.x) + ((cross(_68, _93) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _124;\n    if (bool(i.front_facing))\n    {\n        _124 = _121;\n    }\n    else\n    {\n        _124 = -_121;\n    }\n    return _124;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _218, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w));\n    float param = _218.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _276 = fa_tex_fix(param_2, param_3);\n    float4 _986 = base_t;\n    _986.x = _276.x;\n    _986.y = _276.y;\n    _986.z = _276.z;\n    base_t = _986;\n    float4 _291 = (_986 * _218.fa_base_color) * i.vertex_color;\n    float3 _929 = i.world_normal;\n    float2 _952 = float2(0.0);\n    if (_218.fa_maps.z > 0.5)\n    {\n        float param_4 = _218.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _329 = fa_tex_fix(param_6, param_7);\n        float3 m = (_329 * 2.0) - float3(1.0);\n        bool _337 = _218.fa_layers_f.w > 0.5;\n        bool _344;\n        if (_337)\n        {\n            _344 = _218.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _344 = _337;\n        }\n        if (_344)\n        {\n            _952 = m.xy;\n        }\n        else\n        {\n            float3 _353 = m;\n            float2 _355 = _353.xy * _218.fa_maps.x;\n            float3 _994 = _353;\n            _994.x = _355.x;\n            _994.y = _355.y;\n            m = _994;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _994;\n            _929 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w));\n    float param_10 = _218.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _386 = fa_tex_fix(param_12, param_13);\n    float4 _997 = mrt;\n    _997.x = _386.x;\n    _997.y = _386.y;\n    _997.z = _386.z;\n    mrt = _997;\n    float4 _418 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w));\n    float param_14 = _218.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _418.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _430 = fa_tex_fix(param_16, param_17);\n    float param_18 = _218.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _462 = fa_tex_fix(param_20, param_21);\n    float _934 = _218.fa_layers_a.x;\n    float _935 = _218.fa_layers_a.y;\n    float _938 = _218.fa_layers_a.z;\n    float _937 = _218.fa_layers_b.w;\n    float _940 = _218.fa_layers_c.x;\n    if (_218.fa_layers_c.z > 0.5)\n    {\n        if (mod(_218.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _934 *= _430.y;\n            _935 *= _430.z;\n            _937 *= _418.w;\n        }\n        if (_218.fa_layers_c.z > 1.5)\n        {\n            _938 *= mrt.x;\n            _940 *= mrt.w;\n        }\n    }\n    return Surface{ _291.xyz, _291.w, _929, fast::clamp(_218.fa_pbr.x * _386.z, 0.0, 1.0), fast::clamp(_218.fa_pbr.y * _386.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_218.fa_maps.y * (_430.x - 1.0)), _218.fa_emissive.xyz + (_218.fa_model_emissive.xyz * _462), _934, _935, _218.fa_layers_b.xyz, _937, _938, _218.fa_layers_a.w, _940, _218.fa_layers_c.y, _218.fa_layers_d.xyz, _218.fa_tr_a.x, _218.fa_tr_a.y, _218.fa_tr_b.xyz, _218.fa_tr_a.z, _218.fa_layers_e.x, _218.fa_layers_e.y, _218.fa_layers_e.z, _218.fa_layers_f.xyz, _218.fa_layers_e.w, _952 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _218 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _800 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _800 = -_800;\n    }\n    float2 param = in.fa_uv;\n    float2 _632 = fa_retro_uv(param, _218, gl_FragCoord);\n    bool _640 = _218.fa_stereo_px.x > 0.0;\n    bool _648;\n    if (_640)\n    {\n        _648 = gl_FragCoord.x >= _218.fa_stereo_px.x;\n    }\n    else\n    {\n        _648 = _640;\n    }\n    float4 _649;\n    if (_648)\n    {\n        _649 = _218.fa_camera_pos_r;\n    }\n    else\n    {\n        _649 = _218.fa_camera_pos;\n    }\n    float3 _662 = fast::normalize(_649.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _800, in.fa_world_tangent, _632, in.fa_vertex_color, _662, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _800, in.fa_world_tangent, _632, in.fa_vertex_color, _662, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _218, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, points);\n    float3 _677 = fast::normalize(param_3.normal);\n    float3 _692 = fast::normalize(float3(dot(in.fa_pre_r0, _677), dot(in.fa_pre_r1, _677), dot(in.fa_pre_r2, _677)));\n    float _704 = _692.z;\n    float2 e = _692.xy / float2((abs(_692.x) + abs(_692.y)) + abs(_704));\n    if (_704 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _747 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _754;\n    if (_747)\n    {\n        _754 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _754 = _747;\n    }\n    if (_754)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
            "msl_buffer_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_306",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_487",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_218",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _394)\n{\n    int _397 = int(_394.fa_skin_info.y);\n    return (_397 == (-2)) ? fa_anim_header : _397;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _394, thread uint& gl_VertexIndex)\n{\n    int _407 = fa_morph_header(fa_anim_header, _394);\n    if (_407 < 0)\n    {\n        return;\n    }\n    int param = _407;\n    float4 _416 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _422 = min(int(_416.x), 64);\n    int _426 = int(_416.y);\n    int _431 = max(int(_416.z), 1);\n    int _435 = int(_416.w);\n    int _438 = _435 & 1;\n    int _439 = 1 + _438;\n    int _443 = _439 + ((_435 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _426)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _482;\n    for (int i = 0; i < _422; i++)\n    {\n        int param_1 = (_407 + 1) + (i >> 1);\n        float4 _477 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _482 = _477.xy;\n        }\n        else\n        {\n            _482 = _477.zw;\n        }\n        int _500 = ((int(_482.x) * _426) + int(gl_VertexIndex)) * _443;\n        int param_2 = _500;\n        int param_3 = _431;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _482.y);\n        if (shading)\n        {\n            if (_438 != 0)\n            {\n                int param_4 = _500 + 1;\n                int param_5 = _431;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _482.y);\n            }\n            if ((_435 & 2) != 0)\n            {\n                int param_6 = _500 + _439;\n                int param_7 = _431;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _482.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _559 = tangent;\n    float3 _561 = _559.xyz + dt;\n    tangent.x = _561.x;\n    tangent.y = _561.y;\n    tangent.z = _561.z;\n    bool _575;\n    if (shading)\n    {\n        _575 = int(_394.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _575 = shading;\n    }\n    if (_575)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_435 & 2) != 0)\n        {\n            float4 _591 = tangent;\n            float4 _593 = tangent;\n            float4 _598 = tangent;\n            float3 _600 = _598.xyz * rsqrt(fast::max(dot(_591.xyz, _593.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _600.x;\n            tangent.y = _600.y;\n            tangent.z = _600.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _394, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _394, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _103)\n{\n    return _103.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _103)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * _103.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points)\n{\n    bool _214 = _103.fa_stereo.x > 0.5;\n    int _215;\n    if (_214)\n    {\n        _215 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _215 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_215].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_215].pos.xyz;\n    int _244;\n    if (_214)\n    {\n        _244 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _244 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_244].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex)\n{\n    bool _111 = _103.fa_stereo.x > 0.5;\n    bool _121;\n    if (_111)\n    {\n        _121 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _121 = _111;\n    }\n    float4x4 _123;\n    if (_121)\n    {\n        _123 = _103.fa_view_proj_r;\n    }\n    else\n    {\n        _123 = _103.fa_view_proj;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _103)\n{\n    bool _139 = _103.fa_retro.x > 0.0;\n    bool _147;\n    if (_139)\n    {\n        _147 = p.w > 0.0;\n    }\n    else\n    {\n        _147 = _139;\n    }\n    if (_147)\n    {\n        float2 _160 = float2(_103.fa_retro.x * _103.fa_retro.y, _103.fa_retro.x) * 0.5;\n        float4 _161 = p;\n        float _164 = p.w;\n        float _175 = p.w;\n        float2 _176 = (floor(((_161.xy / float2(_164)) * _160) + float2(0.5)) / _160) * _175;\n        p.x = _176.x;\n        p.y = _176.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _103)\n{\n    float2 _188;\n    if (_103.fa_retro.z > 0.5)\n    {\n        _188 = uv * p.w;\n    }\n    else\n    {\n        _188 = uv;\n    }\n    return _188;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, constant fa_vel_params& _625, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _629;\n    if (has_prev)\n    {\n        _629 = _625.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _629 = has_prev;\n    }\n    fa_vtime = fa_time_now(_103);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _644 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _103);\n    float3 _864 = _644.world_pos;\n    float2 _867 = _644.uv;\n    VertexData param_6 = _644;\n    vertex0(param_6, _103, gl_InstanceIndex, fa_vs_points);\n    _864 = param_6.world_pos;\n    _867 = param_6.uv;\n    float4 _658 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _676 = fa_view_proj_eye(_103, gl_InstanceIndex) * _658;\n    float4 clip = _676;\n    float4 param_7 = _676;\n    float4 _682 = fa_retro_snap(param_7, _103);\n    clip = _682;\n    float2 param_8 = _867;\n    float4 param_9 = _682;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _103);\n    fa_pre_depth = -(_103.fa_light_vp * float4(_864, 1.0)).z;\n    fa_pre_r0 = float3(_103.fa_light_vp[0].x, _103.fa_light_vp[1].x, _103.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_103.fa_light_vp[0].y, _103.fa_light_vp[1].y, _103.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_103.fa_light_vp[0].z, _103.fa_light_vp[1].z, _103.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_629)\n    {\n        fa_vtime.x = _625.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _103);\n        vertex0(param_16, _103, gl_InstanceIndex, fa_vs_points);\n        fa_vel_cur = float3((_625.fa_vel_vp * _658).xyw);\n        fa_vel_prev = float3((_625.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _103 [[buffer(0)]], constant fa_vel_params& _625 [[buffer(2)]], constant fa_skin& _394 [[buffer(3)]], constant fa_inst_base& _827 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(_394.fa_skin_info.w);\n    fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _394, gl_VertexIndex);\n    float4x4 param_3 = _827.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _103, gl_InstanceIndex, fa_vs_points, _625, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_100",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_369",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_600",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_804",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_218",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_406.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _418 = int(_406.fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = as_type<float>(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _503 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_503 == 0.0)\n            {\n                break;\n            }\n            int _514 = base + (param_6 * 3);\n            total += _503;\n            int param_7 = _514;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _503);\n            int param_8 = _514 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _503);\n            int param_9 = _514 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _503);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            float4 _552 = float4(total);\n            r0 /= _552;\n            r1 /= _552;\n            r2 /= _552;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _94)\n{\n    return _94.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _94)\n{\n    float3 _272 = cross(model[1].xyz, model[2].xyz);\n    float _276 = (dot(model[0].xyz, _272) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_272 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _276, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _276), texcoord0 * _94.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points)\n{\n    bool _204 = _94.fa_stereo.x > 0.5;\n    int _205;\n    if (_204)\n    {\n        _205 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _205 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_205].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_205].pos.xyz;\n    int _234;\n    if (_204)\n    {\n        _234 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _234 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_234].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _94.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _94.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _94.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _94)\n{\n    bool _129 = _94.fa_retro.x > 0.0;\n    bool _137;\n    if (_129)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _129;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_94.fa_retro.x * _94.fa_retro.y, _94.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _94)\n{\n    float2 _178;\n    if (_94.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, constant fa_vel_params& _619, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _623;\n    if (has_prev)\n    {\n        _623 = _619.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _623 = has_prev;\n    }\n    fa_vtime = fa_time_now(_94);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _638 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _94);\n    float3 _849 = _638.world_pos;\n    float2 _852 = _638.uv;\n    VertexData param_6 = _638;\n    vertex0(param_6, _94, gl_InstanceIndex, fa_vs_points);\n    _849 = param_6.world_pos;\n    _852 = param_6.uv;\n    float4 _652 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _670 = fa_view_proj_eye(_94, gl_InstanceIndex) * _652;\n    float4 clip = _670;\n    float4 param_7 = _670;\n    float4 _676 = fa_retro_snap(param_7, _94);\n    clip = _676;\n    float2 param_8 = _852;\n    float4 param_9 = _676;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _94);\n    fa_pre_depth = -(_94.fa_light_vp * float4(_849, 1.0)).z;\n    fa_pre_r0 = float3(_94.fa_light_vp[0].x, _94.fa_light_vp[1].x, _94.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_94.fa_light_vp[0].y, _94.fa_light_vp[1].y, _94.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_94.fa_light_vp[0].z, _94.fa_light_vp[1].z, _94.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_623)\n    {\n        fa_vtime.x = _619.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _94);\n        vertex0(param_16, _94, gl_InstanceIndex, fa_vs_points);\n        fa_vel_cur = float3((_619.fa_vel_vp * _652).xyw);\n        fa_vel_prev = float3((_619.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _94 [[buffer(0)]], constant fa_vel_params& _619 [[buffer(2)]], constant fa_skin& _406 [[buffer(3)]], constant fa_inst_base& _793 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(_406.fa_skin_info.w);\n    float4x4 _807 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _406);\n    float4x4 param_3 = _793.fa_base_model * _807;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _94, gl_InstanceIndex, fa_vs_points, _619, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_91",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_381",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_594",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_770",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_218",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _431)\n{\n    int _656 = int(_431.fa_skin_info.y);\n    return (_656 == (-2)) ? fa_anim_header : _656;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _431, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _666 = fa_morph_header(fa_anim_header, _431);\n    if (_666 < 0)\n    {\n        return;\n    }\n    int param = _666;\n    float4 _675 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _681 = min(int(_675.x), 64);\n    int _685 = int(_675.y);\n    int _690 = max(int(_675.z), 1);\n    int _694 = int(_675.w);\n    int _697 = _694 & 1;\n    int _698 = 1 + _697;\n    int _702 = _698 + ((_694 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _685)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _741;\n    for (int i = 0; i < _681; i++)\n    {\n        int param_1 = (_666 + 1) + (i >> 1);\n        float4 _736 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _741 = _736.xy;\n        }\n        else\n        {\n            _741 = _736.zw;\n        }\n        int _759 = ((int(_741.x) * _685) + int(gl_VertexIndex)) * _702;\n        int param_2 = _759;\n        int param_3 = _690;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _741.y);\n        if (shading)\n        {\n            if (_697 != 0)\n            {\n                int param_4 = _759 + 1;\n                int param_5 = _690;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _741.y);\n            }\n            if ((_694 & 2) != 0)\n            {\n                int param_6 = _759 + _698;\n                int param_7 = _690;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _741.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _818 = tangent;\n    float3 _820 = _818.xyz + dt;\n    tangent.x = _820.x;\n    tangent.y = _820.y;\n    tangent.z = _820.z;\n    bool _834;\n    if (shading)\n    {\n        _834 = int(_431.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _834 = shading;\n    }\n    if (_834)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_694 & 2) != 0)\n        {\n            float4 _850 = tangent;\n            float4 _852 = tangent;\n            float4 _857 = tangent;\n            float3 _859 = _857.xyz * rsqrt(fast::max(dot(_850.xyz, _852.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _859.x;\n            tangent.y = _859.y;\n            tangent.z = _859.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _431, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _431, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _397 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _397) & 65535u);\n    return float((weights[i >> 1] >> _397) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _431)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_431.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _443 = int(_431.fa_skin_layout.x);\n    if (_443 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _460 = as_type<float>(weights[i]);\n            int _473 = base + ((int(joints[i]) + ((_460 < 0.0) ? 256 : 0)) * 3);\n            float _476 = abs(_460);\n            int param = _473;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _476);\n            int param_1 = _473 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _476);\n            int param_2 = _473 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _476);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _443)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _528 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_528 == 0.0)\n            {\n                break;\n            }\n            int _539 = base + (param_6 * 3);\n            total += _528;\n            int param_7 = _539;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _528);\n            int param_8 = _539 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _528);\n            int param_9 = _539 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _528);\n        }\n        if ((_443 < 8) && (total > 0.0))\n        {\n            float4 _577 = float4(total);\n            r0 /= _577;\n            r1 /= _577;\n            r2 /= _577;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _297 = cross(model[1].xyz, model[2].xyz);\n    float _301 = (dot(model[0].xyz, _297) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_297 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _301, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _301), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points)\n{\n    bool _229 = _119.fa_stereo.x > 0.5;\n    int _230;\n    if (_229)\n    {\n        _230 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _230 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_230].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_230].pos.xyz;\n    int _259;\n    if (_229)\n    {\n        _259 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _259 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_259].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _126 = _119.fa_stereo.x > 0.5;\n    bool _136;\n    if (_126)\n    {\n        _136 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119.fa_view_proj;\n    }\n    return _138;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _154 = _119.fa_retro.x > 0.0;\n    bool _162;\n    if (_154)\n    {\n        _162 = p.w > 0.0;\n    }\n    else\n    {\n        _162 = _154;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / float2(_179)) * _175) + float2(0.5)) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _203;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, constant fa_vel_params& _884, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _888;\n    if (has_prev)\n    {\n        _888 = _884.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _888 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _903 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1129 = _903.world_pos;\n    float2 _1132 = _903.uv;\n    VertexData param_6 = _903;\n    vertex0(param_6, _119, gl_InstanceIndex, fa_vs_points);\n    _1129 = param_6.world_pos;\n    _1132 = param_6.uv;\n    float4 _917 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _935 = fa_view_proj_eye(_119, gl_InstanceIndex) * _917;\n    float4 clip = _935;\n    float4 param_7 = _935;\n    float4 _941 = fa_retro_snap(param_7, _119);\n    clip = _941;\n    float2 param_8 = _1132;\n    float4 param_9 = _941;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _119);\n    fa_pre_depth = -(_119.fa_light_vp * float4(_1129, 1.0)).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_888)\n    {\n        fa_vtime.x = _884.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _119);\n        vertex0(param_16, _119, gl_InstanceIndex, fa_vs_points);\n        fa_vel_cur = float3((_884.fa_vel_vp * _917).xyw);\n        fa_vel_prev = float3((_884.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _884 [[buffer(2)]], constant fa_skin& _431 [[buffer(3)]], constant fa_inst_base& _1078 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _431, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(_431.fa_skin_info.w);\n    float4x4 _1092 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _431);\n    float4x4 param_6 = _1078.fa_base_model * _1092;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _119, gl_InstanceIndex, fa_vs_points, _884, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_116",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_406",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_859",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_1055",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_218",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          },
          {
            "storage_buffer": {
              "slot": 17,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _46)\n{\n    float3 _130 = cross(model[1].xyz, model[2].xyz);\n    float _135 = (dot(model[0].xyz, _130) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_130 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _135, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _135), texcoord0 * _46.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _46, thread uint& gl_InstanceIndex)\n{\n    bool _55 = _46.fa_stereo.x > 0.5;\n    int _57;\n    if (_55)\n    {\n        _57 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _57 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_57].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_57].pos.xyz;\n    int _92;\n    if (_55)\n    {\n        _92 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _92 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_92].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _46 [[buffer(0)]], constant fa_inst_base& _211 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _211.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _46);\n    vertex0(param_6, fa_vs_points, _46, gl_InstanceIndex);\n    out.gl_Position = _46.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_46",
            "msl_buffer_n": 0
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_211",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
              "inner_struct_name": "points_item",
              "readonly": true,
              "msl_buffer_n": 8
            }
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _278)\n{\n    int _281 = int(_278.fa_skin_info.y);\n    return (_281 == (-2)) ? fa_anim_header : _281;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _278, thread uint& gl_VertexIndex)\n{\n    int _291 = fa_morph_header(fa_anim_header, _278);\n    if (_291 < 0)\n    {\n        return;\n    }\n    int param = _291;\n    float4 _300 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _306 = min(int(_300.x), 64);\n    int _310 = int(_300.y);\n    int _315 = max(int(_300.z), 1);\n    int _319 = int(_300.w);\n    int _322 = _319 & 1;\n    int _323 = 1 + _322;\n    int _327 = _323 + ((_319 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _310)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _366;\n    for (int i = 0; i < _306; i++)\n    {\n        int param_1 = (_291 + 1) + (i >> 1);\n        float4 _361 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _366 = _361.xy;\n        }\n        else\n        {\n            _366 = _361.zw;\n        }\n        int _384 = ((int(_366.x) * _310) + int(gl_VertexIndex)) * _327;\n        int param_2 = _384;\n        int param_3 = _315;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _366.y);\n        if (shading)\n        {\n            if (_322 != 0)\n            {\n                int param_4 = _384 + 1;\n                int param_5 = _315;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _366.y);\n            }\n            if ((_319 & 2) != 0)\n            {\n                int param_6 = _384 + _323;\n                int param_7 = _315;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _366.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _443 = tangent;\n    float3 _445 = _443.xyz + dt;\n    tangent.x = _445.x;\n    tangent.y = _445.y;\n    tangent.z = _445.z;\n    bool _459;\n    if (shading)\n    {\n        _459 = int(_278.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _459 = shading;\n    }\n    if (_459)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_319 & 2) != 0)\n        {\n            float4 _475 = tangent;\n            float4 _477 = tangent;\n            float4 _482 = tangent;\n            float3 _484 = _482.xyz * rsqrt(fast::max(dot(_475.xyz, _477.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _484.x;\n            tangent.y = _484.y;\n            tangent.z = _484.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _278, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _278, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _165 = (dot(model[0].xyz, _160) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _165, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _165), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _86 = _78.fa_stereo.x > 0.5;\n    int _87;\n    if (_86)\n    {\n        _87 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _87 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_87].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_87].pos.xyz;\n    int _122;\n    if (_86)\n    {\n        _122 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _122 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_122].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_skin& _278 [[buffer(3)]], constant fa_inst_base& _509 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(_278.fa_skin_info.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _278, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = _509.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _78);\n    vertex0(param_9, fa_vs_points, _78, gl_InstanceIndex);\n    out.gl_Position = _78.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_78",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_278",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_509",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _255 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _255) & 65535u);\n    return float((weights[i >> 1] >> _255) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _289)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_289.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _302 = int(_289.fa_skin_layout.x);\n    if (_302 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _319 = as_type<float>(weights[i]);\n            int _332 = base + ((int(joints[i]) + ((_319 < 0.0) ? 256 : 0)) * 3);\n            float _335 = abs(_319);\n            int param = _332;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _335);\n            int param_1 = _332 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _335);\n            int param_2 = _332 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _335);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _302)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _387 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_387 == 0.0)\n            {\n                break;\n            }\n            int _398 = base + (param_6 * 3);\n            total += _387;\n            int param_7 = _398;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _387);\n            int param_8 = _398 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _387);\n            int param_9 = _398 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _387);\n        }\n        if ((_302 < 8) && (total > 0.0))\n        {\n            float4 _436 = float4(total);\n            r0 /= _436;\n            r1 /= _436;\n            r2 /= _436;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67)\n{\n    float3 _149 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _149) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_149 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * _67.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex)\n{\n    bool _75 = _67.fa_stereo.x > 0.5;\n    int _76;\n    if (_75)\n    {\n        _76 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _76 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_76].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_76].pos.xyz;\n    int _111;\n    if (_75)\n    {\n        _111 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _111 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_111].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _67 [[buffer(0)]], constant fa_skin& _289 [[buffer(3)]], constant fa_inst_base& _500 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(_289.fa_skin_info.w);\n    float4x4 _515 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _289);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param_3 = _500.fa_base_model * _515;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _67);\n    vertex0(param_9, fa_vs_points, _67, gl_InstanceIndex);\n    out.gl_Position = _67.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt"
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_67",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_289",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_500",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _281 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _281) & 65535u);\n    return float((weights[i >> 1] >> _281) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _315)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_315.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _328 = int(_315.fa_skin_layout.x);\n    if (_328 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _345 = as_type<float>(weights[i]);\n            int _358 = base + ((int(joints[i]) + ((_345 < 0.0) ? 256 : 0)) * 3);\n            float _361 = abs(_345);\n            int param = _358;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _361);\n            int param_1 = _358 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _361);\n            int param_2 = _358 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _361);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _328)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _413 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_413 == 0.0)\n            {\n                break;\n            }\n            int _424 = base + (param_6 * 3);\n            total += _413;\n            int param_7 = _424;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _413);\n            int param_8 = _424 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _413);\n            int param_9 = _424 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _413);\n        }\n        if ((_328 < 8) && (total > 0.0))\n        {\n            float4 _462 = float4(total);\n            r0 /= _462;\n            r1 /= _462;\n            r2 /= _462;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _315)\n{\n    int _541 = int(_315.fa_skin_info.y);\n    return (_541 == (-2)) ? fa_anim_header : _541;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _315, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _551 = fa_morph_header(fa_anim_header, _315);\n    if (_551 < 0)\n    {\n        return;\n    }\n    int param = _551;\n    float4 _560 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _566 = min(int(_560.x), 64);\n    int _570 = int(_560.y);\n    int _575 = max(int(_560.z), 1);\n    int _579 = int(_560.w);\n    int _582 = _579 & 1;\n    int _583 = 1 + _582;\n    int _587 = _583 + ((_579 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _570)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _626;\n    for (int i = 0; i < _566; i++)\n    {\n        int param_1 = (_551 + 1) + (i >> 1);\n        float4 _621 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _626 = _621.xy;\n        }\n        else\n        {\n            _626 = _621.zw;\n        }\n        int _644 = ((int(_626.x) * _570) + int(gl_VertexIndex)) * _587;\n        int param_2 = _644;\n        int param_3 = _575;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _626.y);\n        if (shading)\n        {\n            if (_582 != 0)\n            {\n                int param_4 = _644 + 1;\n                int param_5 = _575;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _626.y);\n            }\n            if ((_579 & 2) != 0)\n            {\n                int param_6 = _644 + _583;\n                int param_7 = _575;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _626.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _703 = tangent;\n    float3 _705 = _703.xyz + dt;\n    tangent.x = _705.x;\n    tangent.y = _705.y;\n    tangent.z = _705.z;\n    bool _719;\n    if (shading)\n    {\n        _719 = int(_315.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _719 = shading;\n    }\n    if (_719)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_579 & 2) != 0)\n        {\n            float4 _735 = tangent;\n            float4 _737 = tangent;\n            float4 _742 = tangent;\n            float3 _744 = _742.xyz * rsqrt(fast::max(dot(_735.xyz, _737.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _744.x;\n            tangent.y = _744.y;\n            tangent.z = _744.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _315, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _315, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _94)\n{\n    float3 _175 = cross(model[1].xyz, model[2].xyz);\n    float _180 = (dot(model[0].xyz, _175) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_175 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _180, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _180), texcoord0 * _94.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _94.fa_stereo.x > 0.5;\n    int _102;\n    if (_101)\n    {\n        _102 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _102 = int(gl_InstanceIndex);\n    }\n    if (fa_vs_points.data[_102].pos.w < 0.5)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_102].pos.xyz;\n    int _137;\n    if (_101)\n    {\n        _137 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _137 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_137].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _94 [[buffer(0)]], constant fa_skin& _315 [[buffer(3)]], constant fa_inst_base& _766 [[buffer(6)]], const device fa_vs_points_buf& fa_vs_points [[buffer(8)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(_315.fa_skin_info.w);\n    float4x4 _781 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _315);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _315, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = _766.fa_base_model * _781;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _94);\n    vertex0(param_12, fa_vs_points, _94, gl_InstanceIndex);\n    out.gl_Position = _94.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt"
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_94",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_315",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_766",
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
              "struct_name": "fa_vs_points_buf",
              "inst_name": "fa_vs_points",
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
