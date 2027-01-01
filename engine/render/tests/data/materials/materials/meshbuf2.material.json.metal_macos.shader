{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _263 = cross(model[1].xyz, model[2].xyz);\n    float _266 = (dot(model[0].xyz, _263) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_263 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _266, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _266), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _169 = _62.fa_stereo.x > 0.5;\n    int _171;\n    if (_169)\n    {\n        _171 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _171 = int(gl_InstanceIndex);\n    }\n    bool _184 = fa_vs_points.data[_171].pos.w < 0.5;\n    bool _208;\n    if (!_184)\n    {\n        int _196;\n        if (_169)\n        {\n            _196 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _196 = int(gl_InstanceIndex);\n        }\n        _208 = ((device float*)&fa_vs_extra.data[_196].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _208 = _184;\n    }\n    if (_208)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_171].pos.xyz;\n    int _225;\n    if (_169)\n    {\n        _225 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _225 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_225].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _108;\n    if (_100)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _100;\n    }\n    if (_108)\n    {\n        float2 _121 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _122 = p;\n        float _125 = p.w;\n        float _136 = p.w;\n        float2 _137 = (floor(((_122.xy / float2(_125)) * _121) + float2(0.5)) / _121) * _136;\n        p.x = _137.x;\n        p.y = _137.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _149;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _149 = uv * p.w;\n    }\n    else\n    {\n        _149 = uv;\n    }\n    return _149;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _349 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float2 _475 = _349.uv;\n    VertexData param_6 = _349;\n    vertex0(param_6, _62, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _475 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _378 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _378;\n    float4 param_7 = _378;\n    float4 _381 = fa_retro_snap(param_7, _62);\n    clip = _381;\n    float2 param_8 = _475;\n    float4 param_9 = _381;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _400 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _498 = clip;\n        inside = _498.w + (_400 * _498.x);\n        _498.x = (0.5 * _498.x) + ((0.5 * _400) * _498.w);\n        clip = _498;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], constant fa_inst_base& _430 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _430.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, fa_vs_points, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nconstant spvUnsafeArray<float, 63> _7484 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    float2 _11154;\n    if (_1277.fa_retro_b.z > 0.5)\n    {\n        _11154 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11154 = uv;\n    }\n    return _11154;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    bool _2351 = _1277.fa_cl_info.x < 0.0;\n    bool _2358;\n    if (!_2351)\n    {\n        _2358 = _1277.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2358 = _2351;\n    }\n    bool _2366;\n    if (!_2358)\n    {\n        _2366 = _1277.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2366 = _2358;\n    }\n    bool _2373;\n    if (!_2366)\n    {\n        _2373 = _1277.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2373 = _2366;\n    }\n    bool _2380;\n    if (!_2373)\n    {\n        _2380 = _1277.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2380 = _2373;\n    }\n    if (_2380)\n    {\n        return float4(0.0);\n    }\n    float4 _2389 = float4(world_pos, 1.0);\n    float _2395 = dot(_1277.fa_cl_vpw, _2389);\n    if (!(_2395 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2417 = float2(dot(_1277.fa_cl_vpx, _2389), dot(_1277.fa_cl_vpy, _2389)) / float2(_2395);\n    int _2421 = int(_1277.fa_cl_grid.x);\n    int _2425 = int(_1277.fa_cl_grid.y);\n    int param = (int(_1277.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_1277.fa_cl_fwd.xyz, world_pos) + _1277.fa_cl_fwd.w, _1277.fa_cl_grid.w) / _1277.fa_cl_grid.w) * _1277.fa_cl_grid.z)), 0, int(_1277.fa_cl_info.y) - 1) * _2425) + clamp(int(floor(((_2417.y * 0.5) + 0.5) * _1277.fa_cl_grid.y)), 0, _2425 - 1)) * _2421)) + clamp(int(floor(((_2417.x * 0.5) + 0.5) * _1277.fa_cl_grid.x)), 0, _2421 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2501 = fa_cluster_texel(param, fa_shadow_smp, _1277, fa_light_tex);\n    return int2(int(_2501.x), int(_2501.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9466 = dot(_1277.fa_ct_fwd.xyz, world_pos) + _1277.fa_ct_fwd.w;\n    float _9469 = fwidth(_9466);\n    bool _9472 = _1277.fa_ct_b.y > 0.5;\n    bool _9479;\n    if (!_9472)\n    {\n        _9479 = _1277.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9479 = _9472;\n    }\n    if (_9479)\n    {\n        fa_rt_slope = fast::min(1.5 * _9469, 0.100000001490116119384765625 * _9466);\n    }\n    fa_cl_ndir = int(_1277.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9494 = fa_cluster_lookup(param, fa_shadow_smp, _1277, fa_light_tex);\n    fa_cl_slot = _9494.x;\n    fa_cl_local = _9494.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _10733;\n    if (info.x < 0.0)\n    {\n        _10733 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10733 = info.x;\n    }\n    int _10744 = int(_10733);\n    int param = _10744 + (level0 >> 1);\n    float4 _10751 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _10756;\n    if ((level0 & 1) == 0)\n    {\n        _10756 = _10751.xy;\n    }\n    else\n    {\n        _10756 = _10751.zw;\n    }\n    float2 _10774 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10777 = fract(uv);\n    float2 _10791 = fast::min(floor((_10777 * _10774) * float2(0.0078125)), ceil(_10774 * float2(0.0078125)) - float2(1.0));\n    int _10807 = (int(_10756.x) + (int(_10791.y) * int(_10756.y))) + int(_10791.x);\n    int param_1 = (_10744 + 8) + (_10807 >> 2);\n    float4 _10815 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _10818 = _10807 & 3;\n    float _10822;\n    if (_10818 == 0)\n    {\n        _10822 = _10815.x;\n    }\n    else\n    {\n        float _10830;\n        if (_10818 == 1)\n        {\n            _10830 = _10815.y;\n        }\n        else\n        {\n            float _10838;\n            if (_10818 == 2)\n            {\n                _10838 = _10815.z;\n            }\n            else\n            {\n                _10838 = _10815.w;\n            }\n            _10830 = _10838;\n        }\n        _10822 = _10830;\n    }\n    float _10852 = fast::max(_10822 - 1.0, 0.0);\n    float _10856 = floor(_10852 * 0.000244140625);\n    float _10861 = _10852 - (_10856 * 4096.0);\n    float _10865 = floor(_10861 * 0.015625);\n    float2 _10881 = fast::max(floor(info.yz * exp2(-_10856)), float2(1.0));\n    return float4((((float2(_10861 - (_10865 * 64.0), _10865) * 136.0) + float2(4.0)) + fast::clamp((_10777 * _10881) - (fast::min(floor(_10791 * exp2(float(level0) - _10856)), ceil(_10881 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10881 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _10934 = dx * info.yz;\n    float2 _10939 = dy * info.yz;\n    float _10943 = dot(_10934, _10934);\n    float _10947 = dot(_10939, _10939);\n    float _10968 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10977 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10943, _10947), fast::max(_10943, _10947) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10968);\n    float _10980 = floor(_10977);\n    weight = _10977 - _10980;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10980);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10980 + 1.0, _10968));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _11007 = dx * tap.zw;\n    float2 _11012 = dy * tap.zw;\n    float _11020 = fast::max(length(_11007), length(_11012)) * side;\n    float _11024;\n    if (_11020 > 4.0)\n    {\n        _11024 = 4.0 / _11020;\n    }\n    else\n    {\n        _11024 = 1.0;\n    }\n    return float4(_11007 * _11024, _11012 * _11024);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _11066 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _11072 = fast::min(_11066, float2(128.0) - _11066);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_11072.x, _11072.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _11138 = fa_linear_to_srgb(param);\n        c = _11138;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _11146 = fa_srgb_to_linear(param_1);\n            c = _11146;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _1089;\n    if (bool(i.front_facing))\n    {\n        _1089 = i.world_normal;\n    }\n    else\n    {\n        _1089 = -i.world_normal;\n    }\n    float3 _1112 = fast::normalize(i.world_tangent.xyz - (_1089 * dot(_1089, i.world_tangent.xyz)));\n    float3 _1135 = fast::normalize(((_1112 * m.x) + ((cross(_1089, _1112) * i.world_tangent.w) * m.y)) + (_1089 * m.z));\n    float3 _1138;\n    if (bool(i.front_facing))\n    {\n        _1138 = _1135;\n    }\n    else\n    {\n        _1138 = -_1135;\n    }\n    return _1138;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _11283 = dfdx(i.uv);\n    float2 _11287 = dfdy(i.uv);\n    float4 base_t;\n    if (_1277.fa_vt[0].z > 0.5)\n    {\n        float4 param = _1277.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _11283;\n        float2 param_3 = _11287;\n        float param_4 = _1277.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _11283;\n        float2 param_9 = _11287;\n        float4 param_10 = param_5;\n        float param_11 = _1277.fa_vt[0].w;\n        float4 _11327 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _11283;\n        float2 param_13 = _11287;\n        float4 param_14 = param_6;\n        float param_15 = _1277.fa_vt[0].w;\n        float4 _11338 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_11327.xy, _11327.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_11338.xy, _11338.zw)), float4(param_7));\n        if (_1277.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _1277.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_19 = _1277.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11397 = fa_tex_fix(param_21, param_22);\n    float4 _17512 = base_t;\n    _17512.x = _11397.x;\n    _17512.y = _11397.y;\n    _17512.z = _11397.z;\n    base_t = _17512;\n    float4 _11411 = (_17512 * _1277.fa_base_color) * i.vertex_color;\n    float3 _17143 = i.world_normal;\n    float2 _17166 = float2(0.0);\n    if (_1277.fa_maps.z > 0.5)\n    {\n        float2 _11431 = dfdx(i.uv);\n        float2 _11435 = dfdy(i.uv);\n        float4 normal_t;\n        if (_1277.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _1277.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11431;\n            float2 param_26 = _11435;\n            float param_27 = _1277.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _11431;\n            float2 param_32 = _11435;\n            float4 param_33 = param_28;\n            float param_34 = _1277.fa_vt[1].w;\n            float4 _11474 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11431;\n            float2 param_36 = _11435;\n            float4 param_37 = param_29;\n            float param_38 = _1277.fa_vt[1].w;\n            float4 _11485 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11474.xy, _11474.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11485.xy, _11485.zw)), float4(param_30));\n            if (_1277.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _1277.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n        }\n        float param_42 = _1277.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11544 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11544 * 2.0) - float3(1.0);\n        bool _11551 = _1277.fa_layers_f.w > 0.5;\n        bool _11558;\n        if (_11551)\n        {\n            _11558 = _1277.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11558 = _11551;\n        }\n        if (_11558)\n        {\n            _17166 = m.xy;\n        }\n        else\n        {\n            float3 _11567 = m;\n            float2 _11569 = _11567.xy * _1277.fa_maps.x;\n            float3 _17521 = _11567;\n            _17521.x = _11569.x;\n            _17521.y = _11569.y;\n            m = _17521;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17521;\n            _17143 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11583 = dfdx(i.uv);\n    float2 _11587 = dfdy(i.uv);\n    float4 mrt;\n    if (_1277.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _1277.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11583;\n        float2 param_51 = _11587;\n        float param_52 = _1277.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _11583;\n        float2 param_57 = _11587;\n        float4 param_58 = param_53;\n        float param_59 = _1277.fa_vt[2].w;\n        float4 _11626 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11583;\n        float2 param_61 = _11587;\n        float4 param_62 = param_54;\n        float param_63 = _1277.fa_vt[2].w;\n        float4 _11637 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11626.xy, _11626.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11637.xy, _11637.zw)), float4(param_55));\n        if (_1277.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _1277.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_67 = _1277.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11695 = fa_tex_fix(param_69, param_70);\n    float4 _17525 = mrt;\n    _17525.x = _11695.x;\n    _17525.y = _11695.y;\n    _17525.z = _11695.z;\n    mrt = _17525;\n    float2 _11719 = dfdx(i.uv);\n    float2 _11723 = dfdy(i.uv);\n    float4 occ_t;\n    if (_1277.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _1277.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11719;\n        float2 param_74 = _11723;\n        float param_75 = _1277.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _11719;\n        float2 param_80 = _11723;\n        float4 param_81 = param_76;\n        float param_82 = _1277.fa_vt[3].w;\n        float4 _11762 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11719;\n        float2 param_84 = _11723;\n        float4 param_85 = param_77;\n        float param_86 = _1277.fa_vt[3].w;\n        float4 _11773 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11762.xy, _11762.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11773.xy, _11773.zw)), float4(param_78));\n        if (_1277.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _1277.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_90 = _1277.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11832 = fa_tex_fix(param_92, param_93);\n    float2 _11844 = dfdx(i.uv);\n    float2 _11848 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_1277.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _1277.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11844;\n        float2 param_97 = _11848;\n        float param_98 = _1277.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _11844;\n        float2 param_103 = _11848;\n        float4 param_104 = param_99;\n        float param_105 = _1277.fa_vt[4].w;\n        float4 _11887 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11844;\n        float2 param_107 = _11848;\n        float4 param_108 = param_100;\n        float param_109 = _1277.fa_vt[4].w;\n        float4 _11898 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11887.xy, _11887.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11898.xy, _11898.zw)), float4(param_101));\n        if (_1277.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _1277.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    if (_1277.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _1277.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11968 = fa_tex_fix(param_115, param_116);\n    float _17148 = _1277.fa_layers_a.x;\n    float _17149 = _1277.fa_layers_a.y;\n    float _17152 = _1277.fa_layers_a.z;\n    float _17151 = _1277.fa_layers_b.w;\n    float _17154 = _1277.fa_layers_c.x;\n    if (_1277.fa_layers_c.z > 0.5)\n    {\n        if (mod(_1277.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _17148 *= _11832.y;\n            _17149 *= _11832.z;\n            _17151 *= occ_t.w;\n        }\n        if (_1277.fa_layers_c.z > 1.5)\n        {\n            _17152 *= mrt.x;\n            _17154 *= mrt.w;\n        }\n    }\n    return Surface{ _11411.xyz, _11411.w, _17143, fast::clamp(_1277.fa_pbr.x * _11695.z, 0.0, 1.0), fast::clamp(_1277.fa_pbr.y * _11695.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_1277.fa_maps.y * (_11832.x - 1.0)), _1277.fa_emissive.xyz + (_1277.fa_model_emissive.xyz * _11968), _17148, _17149, _1277.fa_layers_b.xyz, _17151, _17152, _1277.fa_layers_a.w, _17154, _1277.fa_layers_c.y, _1277.fa_layers_d.xyz, _1277.fa_tr_a.x, _1277.fa_tr_a.y, _1277.fa_tr_b.xyz, _1277.fa_tr_a.z, _1277.fa_layers_e.x, _1277.fa_layers_e.y, _1277.fa_layers_e.z, _1277.fa_layers_f.xyz, _1277.fa_layers_e.w, _17166 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _14861 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _14866;\n    if ((level0 & 1) == 0)\n    {\n        _14866 = _14861.xy;\n    }\n    else\n    {\n        _14866 = _14861.zw;\n    }\n    float2 _14884 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _14898 = fast::min(floor((uv * _14884) * float2(0.0078125)), ceil(_14884 * float2(0.0078125)) - float2(1.0));\n    int _14914 = (int(_14866.x) + (int(_14898.y) * int(_14866.y))) + int(_14898.x);\n    int param_1 = (base_levels + 8) + (_14914 >> 2);\n    float4 _14922 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _14925 = _14914 & 3;\n    float _14929;\n    if (_14925 == 0)\n    {\n        _14929 = _14922.x;\n    }\n    else\n    {\n        float _14937;\n        if (_14925 == 1)\n        {\n            _14937 = _14922.y;\n        }\n        else\n        {\n            float _14945;\n            if (_14925 == 2)\n            {\n                _14945 = _14922.z;\n            }\n            else\n            {\n                _14945 = _14922.w;\n            }\n            _14937 = _14945;\n        }\n        _14929 = _14937;\n    }\n    float _14959 = fast::max(_14929 - 1.0, 0.0);\n    float _14963 = floor(_14959 * 0.000244140625);\n    float _14968 = _14959 - (_14963 * 4096.0);\n    float _14972 = floor(_14968 * 0.015625);\n    float2 _14988 = fast::max(floor(g0.yz * exp2(-_14963)), float2(1.0));\n    return float4(((float2(_14968 - (_14972 * 64.0), _14972) * 136.0) + float2(4.0)) + fast::clamp((uv * _14988) - (fast::min(floor(_14898 * exp2(float(level0) - _14963)), ceil(_14988 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _14988);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _15035 = int(_1277.fa_retro_b.w + 0.5);\n    int param = _15035 - 1;\n    float4 _15040 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _15035;\n    float4 _15045 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _15035 + 1;\n    float4 _15050 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _15035 + 2;\n    float4 _15055 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _15035 + 3;\n    float4 _15060 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _15035 + 4;\n    float4 _15065 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _15071 = float4(world, 1.0);\n    float _15078 = dot(_15045, _15071);\n    float3 _15085 = dfdx(world);\n    float3 _15088 = dfdy(world);\n    float2 _15093 = _15060.xy;\n    float2 _15096 = (float3(dot(_15040, _15071), _15078, dot(_15050, _15071)).xz * _15093) + float2(0.5);\n    bool _15100 = any(_15096 < float2(0.0));\n    bool _15107;\n    if (!_15100)\n    {\n        _15107 = any(_15096 > float2(1.0));\n    }\n    else\n    {\n        _15107 = _15100;\n    }\n    if (_15107)\n    {\n        return;\n    }\n    float3 _15113 = _15040.xyz;\n    float3 _15117 = _15050.xyz;\n    float2 _15125 = _15055.yz;\n    float2 _15126 = (float2(dot(_15113, _15085), dot(_15117, _15085)) * _15093) * _15125;\n    float2 _15142 = (float2(dot(_15113, _15088), dot(_15117, _15088)) * _15093) * _15125;\n    float _15146 = dot(_15126, _15126);\n    float _15150 = dot(_15142, _15142);\n    float4 param_6 = _15055;\n    int param_7 = int(_15055.x + 0.5);\n    float2 param_8 = _15096;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_15146, _15150), fast::max(_15146, _15150) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _15060.z - 1.0));\n    float4 _15183 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _15188 = _15183.xy - float2(0.5);\n    float2 _15191 = floor(_15188);\n    int2 _15192 = int2(_15191);\n    float2 _15203 = _15188 - _15191;\n    float4 _15210 = fa_emissive_tex.read(uint2(_15192), 0);\n    float4 _15218 = fa_emissive_tex.read(uint2((_15192 + int2(1, 0))), 0);\n    float4 _15226 = fa_emissive_tex.read(uint2((_15192 + int2(0, 1))), 0);\n    float4 _15234 = fa_emissive_tex.read(uint2((_15192 + int2(1))), 0);\n    int2 _15241 = _15192 + int2(int(_15055.w + 0.5), 0);\n    float4 _15243 = fa_emissive_tex.read(uint2(_15241), 0);\n    float4 _15253 = fa_emissive_tex.read(uint2((_15241 + int2(1, 0))), 0);\n    float4 _15263 = fa_emissive_tex.read(uint2((_15241 + int2(0, 1))), 0);\n    float4 _15273 = fa_emissive_tex.read(uint2((_15241 + int2(1))), 0);\n    float _15284 = ((_15210.w * 65280.0) + (_15243.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15293 = ((_15218.w * 65280.0) + (_15253.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15302 = ((_15226.w * 65280.0) + (_15263.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15311 = ((_15234.w * 65280.0) + (_15273.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15318 = _15203.x;\n    float _15326 = _15203.y;\n    float _15329 = _15065.y;\n    float _15344 = 1.0 - smoothstep(0.0, _1277.fa_leaf_b.w, (_15078 - (_15065.x + (mix(mix(_15284, _15293, _15318), mix(_15302, _15311, _15318), _15326) * _15329))) * _15065.z);\n    if (_15344 <= 0.0)\n    {\n        return;\n    }\n    float4 _15355 = float4(_15318);\n    float4 _15365 = float4(_15326);\n    float4 _15366 = mix(mix(_15210, _15218, _15355), mix(_15226, _15234, _15355), _15365);\n    float4 _15383 = mix(mix(_15243, _15253, _15355), mix(_15263, _15273, _15355), _15365);\n    float2 _15393 = float2(1.0) / fast::max(_15093 * _15183.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _15431 = (_15383.xy * 2.0) - float2(1.0);\n    float3 _15451 = (fast::normalize(float3(-((mix(_15293 - _15284, _15311 - _15302, _15326) * _15329) / _15393.x), 1.0, -((mix(_15302 - _15284, _15311 - _15293, _15318) * _15329) / _15393.y))) * sqrt(fast::max(1.0 - dot(_15431, _15431), 0.0))) + float3(_15431.x, 0.0, _15431.y);\n    float3 _15476;\n    if (_15060.w > 0.5)\n    {\n        float3 param_10 = _15366.xyz;\n        float param_11 = 1.0;\n        float3 _15483 = fa_tex_fix(param_10, param_11);\n        _15476 = _15483;\n    }\n    else\n    {\n        _15476 = _15366.xyz;\n    }\n    float3 _15489 = float3(_15344);\n    s.albedo = mix(s.albedo, _15476, _15489);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_15113 * _15451.x) + (_15045.xyz * _15451.y)) + (_15117 * _15451.z)), _15489));\n    s.roughness = mix(s.roughness, _15383.z, _15344);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2581 = rect.zw - rect.xy;\n    float2 _2585 = _2581 * atlas;\n    float2 _2589 = ddx * _2585;\n    float2 _2593 = ddy * _2585;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2581)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2589, _2589), dot(_2593, _2593)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2626 = _1277.fa_counts.y < 0.5;\n    bool _2633;\n    if (!_2626)\n    {\n        _2633 = _1277.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2633 = _2626;\n    }\n    if (_2633)\n    {\n        return;\n    }\n    float3 _2639 = dfdx(world_pos);\n    float3 _2642 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2646 = fa_cluster_texel(param, fa_shadow_smp, _1277, fa_light_tex);\n    int _2650 = int(_2646.w);\n    if (_2650 < 1)\n    {\n        return;\n    }\n    int _2660 = int(_1277.fa_counts.y + 0.5);\n    int param_1 = _2660;\n    float4 _2664 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2667 = _2664.yz;\n    int _2671 = int(_2664.w);\n    int param_2 = _2660 + 1;\n    float4 _2676 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2677 = _2676.x;\n    int _2683 = int(_1277.fa_counts.w + 0.5) - 1;\n    int _2687 = int(_2646.z);\n    float3 _2952;\n    for (int k = 0; k < _2650; k++)\n    {\n        int _2700 = _2687 + k;\n        int param_3 = _2671 + (_2700 >> 2);\n        int _2717 = (_2660 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2700 & 3]) * 7);\n        int param_4 = _2717 + 6;\n        float4 _2722 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2722.w + 0.5) >> _2683) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2717;\n        float4 _2737 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2717 + 1;\n        float4 _2742 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2717 + 2;\n        float4 _2747 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2750 = _2737.xyz;\n        float _2755 = dot(_2750, world_pos) + _2737.w;\n        float3 _2757 = _2742.xyz;\n        float _2762 = dot(_2757, world_pos) + _2742.w;\n        float3 _2764 = _2747.xyz;\n        float _2769 = dot(_2764, world_pos) + _2747.w;\n        bool _2774 = abs(_2755) > 0.5;\n        bool _2782;\n        if (!_2774)\n        {\n            _2782 = abs(_2762) > 0.5;\n        }\n        else\n        {\n            _2782 = _2774;\n        }\n        bool _2790;\n        if (!_2782)\n        {\n            _2790 = abs(_2769) > 0.5;\n        }\n        else\n        {\n            _2790 = _2782;\n        }\n        if (_2790)\n        {\n            continue;\n        }\n        float _2805 = fast::clamp(dot(geo_normal, fast::normalize(_2764)) * _2722.z, 0.0, 1.0);\n        if (_2805 <= 0.0)\n        {\n            continue;\n        }\n        float _2825 = (fast::clamp((0.5 - abs(_2769)) * 10.0, 0.0, 1.0) * _2805) * _2722.x;\n        float2 _2833 = float2(_2755 + 0.5, 0.5 - _2762);\n        float2 _2843 = float2(dot(_2750, _2639), dot(_2757, _2639));\n        float2 _2853 = float2(dot(_2750, _2642), dot(_2757, _2642));\n        int param_8 = _2717 + 5;\n        float4 _2858 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2717 + 3;\n        float4 _2863 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2717 + 4;\n        float4 _2868 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2858.xyz;\n        bool _2878 = _2863.z > _2863.x;\n        if (_2878)\n        {\n            float4 param_11 = _2863;\n            float2 param_12 = _2833;\n            float2 param_13 = _2667;\n            float2 param_14 = _2843;\n            float2 param_15 = _2853;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2677 > 0.5) && (_2677 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2904 = fa_dc_to_linear(param_16);\n                float4 _17262 = tx;\n                _17262.x = _2904.x;\n                _17262.y = _2904.y;\n                _17262.z = _2904.z;\n                tx = _17262;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2825 * tex_a) * _2858.w, 0.0, 1.0)));\n        if (_2868.z > _2868.x)\n        {\n            float4 param_17 = _2868;\n            float2 param_18 = _2833;\n            float2 param_19 = _2667;\n            float2 param_20 = _2843;\n            float2 param_21 = _2853;\n            float4 _2948 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2677 > 1.5)\n            {\n                float3 param_22 = _2948.xyz;\n                float3 _2958 = fa_dc_to_srgb(param_22);\n                _2952 = _2958;\n            }\n            else\n            {\n                _2952 = _2948.xyz;\n            }\n            float3 _2967 = (_2952 * 2.0) - float3(1.0);\n            float2 _2972 = _2967.xy * _2722.y;\n            float3 _2994 = (fast::normalize(_2750) * _2972.x) + (fast::normalize(_2757) * _2972.y);\n            float3 _2997 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2997, fast::normalize((_2997 * fast::max(_2967.z, 0.0500000007450580596923828125)) + (_2994 - (_2997 * dot(_2997, _2994)))), float3(fast::clamp(_2825 * (_2878 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _12297 = ix < org.x;\n    bool _12306;\n    if (!_12297)\n    {\n        _12306 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12306 = _12297;\n    }\n    bool _12314;\n    if (!_12306)\n    {\n        _12314 = iz < org.y;\n    }\n    else\n    {\n        _12314 = _12306;\n    }\n    bool _12323;\n    if (!_12314)\n    {\n        _12323 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12323 = _12314;\n    }\n    if (_12323)\n    {\n        return 0.0;\n    }\n    int _12333 = ((ix & 31) * 32) + (iz & 31);\n    int _12338 = base + (_12333 >> 2);\n    float4 _12349 = fa_light_tex.read(uint2(int2(_12338 & 1023, _12338 >> 10)), 0);\n    int _12352 = _12333 & 3;\n    float _12356;\n    if (_12352 == 0)\n    {\n        _12356 = _12349.x;\n    }\n    else\n    {\n        float _12364;\n        if (_12352 == 1)\n        {\n            _12364 = _12349.y;\n        }\n        else\n        {\n            float _12372;\n            if (_12352 == 2)\n            {\n                _12372 = _12349.z;\n            }\n            else\n            {\n                _12372 = _12349.w;\n            }\n            _12364 = _12372;\n        }\n        _12356 = _12364;\n    }\n    return float(y < (_12356 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_1277.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _12402 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _12407 = _12402.xz - float2(0.5);\n    float2 _12410 = floor(_12407);\n    float2 _12414 = _12407 - _12410;\n    int _12418 = int(_12410.x);\n    int _12422 = int(_12410.y);\n    int _12426 = int(_1277.fa_weather3.x);\n    int2 _12434 = int2(int(_1277.fa_weather3.y), int(_1277.fa_weather3.z));\n    int param = _12418;\n    int param_1 = _12422;\n    float _12442 = _12402.y;\n    float param_2 = _12442;\n    int param_3 = _12426;\n    int2 param_4 = _12434;\n    int _12450 = _12418 + 1;\n    int param_5 = _12450;\n    int param_6 = _12422;\n    float param_7 = _12442;\n    int param_8 = _12426;\n    int2 param_9 = _12434;\n    int _12464 = _12422 + 1;\n    int param_10 = _12418;\n    int param_11 = _12464;\n    float param_12 = _12442;\n    int param_13 = _12426;\n    int2 param_14 = _12434;\n    int param_15 = _12450;\n    int param_16 = _12464;\n    float param_17 = _12442;\n    int param_18 = _12426;\n    int2 param_19 = _12434;\n    float _12494 = _12414.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _12494), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _12494), _12414.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _1277)\n{\n    return _1277.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _12084 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _12094 = _12084 + float3(dot(_12084, _12084.yzx + float3(33.3300018310546875)));\n    return fract((_12094.x + _12094.y) * _12094.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _12108 = floor(p);\n    float2 _12111 = fract(p);\n    float2 _12119 = (_12111 * _12111) * (float2(3.0) - (_12111 * 2.0));\n    float2 _12124 = mod(_12108, float2(period));\n    float2 _12131 = mod(_12108 + float2(1.0), float2(period));\n    float2 param = _12124;\n    float2 param_1 = float2(_12131.x, _12124.y);\n    float _12143 = _12119.x;\n    float2 param_2 = float2(_12124.x, _12131.y);\n    float2 param_3 = _12131;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _12143), mix(fa_hash21(param_2), fa_hash21(param_3), _12143), _12119.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _1277)\n{\n    float _12186 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_12186 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _12194 = xz * 3.0;\n    float2 _12200 = mod(floor(_12194), float2(3840.0));\n    float2 param = _12200 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _12218 = fract(_12194) - float2(0.5);\n    float2 param_1 = _12200 + float2(3.0);\n    float2 param_2 = _12200 + float2(29.0);\n    float2 _12236 = _12218 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _12200 + float2(17.0);\n    float _12248 = fract((_1277.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _12251 = length(_12236);\n    float _12256 = _12251 - (_12248 * 0.3499999940395355224609375);\n    return (_12236 / float2(fast::max(_12251, 9.9999997473787516355514526367188e-05))) * ((sin(_12256 * 70.0) * (((1.0 - _12248) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_12256)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_12218.x), abs(_12218.y))))) * _12186);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _12510 = fast::clamp(_1277.fa_weather.x, 0.0, 1.0);\n    float wet = _12510;\n    float _12514 = fast::clamp(_1277.fa_weather.y, 0.0, 1.0);\n    float snow = _12514;\n    float _12518 = fast::clamp(_1277.fa_weather.w, 0.0, 1.0);\n    float pud = _12518;\n    if (((_12510 <= 0.0) && (_12514 <= 0.0)) && (_12518 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12536 = 1.0 - fa_shelter(param, fa_shadow_smp, _1277, fa_light_tex, fa_world_pos);\n    float _12538 = wet;\n    float _12539 = _12538 * _12536;\n    wet = _12539;\n    float _12541 = snow;\n    float _12542 = _12541 * _12536;\n    snow = _12542;\n    float _12544 = pud;\n    float _12545 = _12544 * _12536;\n    pud = _12545;\n    if (((_12539 <= 0.0) && (_12542 <= 0.0)) && (_12545 <= 0.0))\n    {\n        return;\n    }\n    float3 _12560 = s.normal;\n    float _12564 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12560).y);\n    float _12567 = s.metallic;\n    float _12569 = 1.0 - fast::clamp(_12567, 0.0, 1.0);\n    float _12573 = 1.0 - _12564;\n    float _12574 = wet * _12573;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12574) * _12569));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12574);\n    float _12597 = (0.300000011920928955078125 * _12574) * _12569;\n    if (_12597 > s.clearcoat)\n    {\n        s.clearcoat = _12597;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12610;\n    if (pud > 0.0)\n    {\n        _12610 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12610 = 0.0;\n    }\n    if (_12610 > 0.0)\n    {\n        float2 _12628 = fa_world_pos.xz + fa_weather_origin(_1277);\n        float2 param_1 = _12628 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12628 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12660 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12610) * _12573;\n        if (_12660 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12660));\n            float _12675 = fast::clamp(_1277.fa_weather2.x, 0.0, 1.0);\n            if (_12675 > 0.0)\n            {\n                float2 param_5 = _12628;\n                float param_6 = _12675;\n                float param_7 = fa_footprint;\n                float2 _12687 = fa_ripples(param_5, param_6, param_7, _1277);\n                n += (float3(_12687.x, 0.0, _12687.y) * _12660);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12660));\n            s.metallic *= (1.0 - _12660);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12660);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12660);\n            s.clearcoat = fast::max(s.clearcoat, _12660);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_1277.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12564 * 0.949999988079071044921875));\n    s.metallic *= _12573;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12564);\n    s.clearcoat *= _12573;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _13389 = float(3 << rootLevel);\n    float span = _13389;\n    float3 _13395 = floor(rel / float3(_13389));\n    bool _13398 = any(_13395 < float3(0.0));\n    bool _13406;\n    if (!_13398)\n    {\n        _13406 = any(_13395 >= dims);\n    }\n    else\n    {\n        _13406 = _13398;\n    }\n    if (_13406)\n    {\n        return 0;\n    }\n    int _13426 = int((_13395.x + (dims.x * (_13395.y + (dims.y * _13395.z)))) + 0.5);\n    int param = base + (_13426 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_13426 & 3]);\n    float3 org = _13395 * span;\n    int _13444 = rootLevel + 2;\n    for (int k = 0; (k < _13444) && (code > 0); k++)\n    {\n        float _13457 = span;\n        float _13458 = _13457 * 0.5;\n        span = _13458;\n        float3 _13460 = org;\n        float3 _13465 = step(_13460 + float3(_13458), rel);\n        org = _13460 + (_13465 * _13458);\n        int _13483 = int(((_13465.x + (2.0 * _13465.y)) + (4.0 * _13465.z)) + 0.5);\n        int param_1 = (base + code) + (_13483 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_13483 & 3]);\n    }\n    int _13500;\n    if (code < 0)\n    {\n        _13500 = -code;\n    }\n    else\n    {\n        _13500 = 0;\n    }\n    return _13500;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6590 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6593 = _6590.x;\n    float _6595 = _6590.z;\n    float2 e = float2(_6593, _6595);\n    if (_6590.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6595)) * ((_6593 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6593)) * ((_6595 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13515 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13523 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13531 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _13535 = fast::max(_13515.w, 9.9999997473787516355514526367188e-05);\n    float3 _13543 = (fa_world_pos - _13515.xyz) / float3(_13535);\n    int _13550 = region + int(_13531.x + 0.5);\n    int param_3 = _13550;\n    float3 param_4 = _13543;\n    float3 param_5 = _13523.xyz;\n    int param_6 = int(_13523.w + 0.5);\n    int _13564 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_13564 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13578 = _13543 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13582 = _13550 + _13564;\n    int param_7 = _13582;\n    float4 _13584 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _13588 = _13584.x < 0.0;\n    int _13591;\n    if (_13588)\n    {\n        _13591 = min(int(_13584.y + 0.5), 8);\n    }\n    else\n    {\n        _13591 = 1;\n    }\n    float _13605 = 0.3257350027561187744140625 * n.y;\n    float _13609 = 0.3257350027561187744140625 * n.z;\n    float _13613 = 0.3257350027561187744140625 * n.x;\n    float _13620 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13627 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13636 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13643 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13656 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13666 = 8 + int(_13531.w);\n    int _13678;\n    float _13834;\n    float _13847;\n    float _13861;\n    for (int i = 0; i < _13591; i++)\n    {\n        if (_13588)\n        {\n            int param_8 = (_13582 + 1) + (i / 4);\n            _13678 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _13678 = _13564;\n        }\n        float4 brick = _13584;\n        if (_13588)\n        {\n            int param_9 = _13550 + _13678;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _13711 = int(brick.x + 0.5);\n        int _13714 = _13711 & 15;\n        float _13718 = float(1 << _13714);\n        bool _13721 = !_13588;\n        bool _13727;\n        if (_13721)\n        {\n            _13727 = (_13711 & 16) != 0;\n        }\n        else\n        {\n            _13727 = _13721;\n        }\n        bool _13731 = (_13711 & 32) != 0;\n        float3 spot = _13543;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13588)\n        {\n            float3 _13740 = spot;\n            float3 _13749 = fast::clamp(_13740, brick.yzw, brick.yzw + float3(3.0 * _13718));\n            float _13756 = 1.0 - (length(_13740 - _13749) / _13718);\n            within = _13756;\n            spot = _13749;\n            if (!(_13756 > 0.0))\n            {\n                continue;\n            }\n            float _13766 = 1.0 - within;\n            pull = within / fast::max(_13766 * _13766, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13535 * _13718;\n            info.x = float(_13714);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13793 = (spot - brick.yzw) / float3(_13718);\n        float3 _13796 = floor(_13793);\n        float3 _13797 = fast::clamp(_13796, float3(0.0), float3(2.0));\n        float3 _13802 = fast::clamp(_13793 - _13797, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13666; k++)\n        {\n            float _13820 = float(k & 1);\n            float _13824 = float((k >> 1) & 1);\n            float _13828 = float((k >> 2) & 1);\n            if (_13820 > 0.5)\n            {\n                _13834 = _13802.x;\n            }\n            else\n            {\n                _13834 = 1.0 - _13802.x;\n            }\n            if (_13824 > 0.5)\n            {\n                _13847 = _13802.y;\n            }\n            else\n            {\n                _13847 = 1.0 - _13802.y;\n            }\n            if (_13828 > 0.5)\n            {\n                _13861 = _13802.z;\n            }\n            else\n            {\n                _13861 = 1.0 - _13802.z;\n            }\n            float w = (_13834 * _13847) * _13861;\n            float3 _13875 = _13797 + float3(_13820, _13824, _13828);\n            int _13888 = int(((_13875.x + (4.0 * _13875.y)) + (16.0 * _13875.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13550 + _13678) + 1) + (_13888 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _13908 = int(blocks[_13888 & 3]);\n            if (_13908 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13908 < 0))\n            {\n                continue;\n            }\n            float2 _13935 = float2(float(_13908 % 102) * 10.0, 1024.0 + (float(_13908 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13731)\n            {\n                float2 param_11 = _13935 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13958 = ((_13578 - (brick.yzw + (_13875 * _13718))) * _13535) - moved;\n            float _13961 = length(_13958);\n            if (_13961 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13970 = _13958 / float3(_13961);\n                float _13977 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13970, n)) * 0.5);\n                w *= (_13977 * _13977);\n                if (!_13727)\n                {\n                    float3 param_12 = _13970;\n                    float2 param_13 = (_13935 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _13998 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _14005 = fast::min(_13961 / _13531.y, 1.0);\n                    float _14008 = _13998.x;\n                    if (_14005 > _14008)\n                    {\n                        float _14021 = fast::max(_13998.y - (_14008 * _14008), 0.0);\n                        float _14026 = _14005 - _14008;\n                        float _14035 = _14021 / fast::max(_14021 + (_14026 * _14026), 9.9999999600419720025001879548654e-13);\n                        w *= ((_14035 * _14035) * _14035);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13935 + float2(0.5, 10.5);\n            float4 _14055 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13935 + float2(1.5, 10.5);\n            float4 _14060 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13935 + float2(2.5, 10.5);\n            float4 _14065 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13935 + float2(3.5, 10.5);\n            float4 _14070 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13935 + float2(4.5, 10.5);\n            float4 _14075 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13935 + float2(5.5, 10.5);\n            float4 _14080 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13935 + float2(6.5, 10.5);\n            here += ((((((((((_14055.xyz * 0.2820948064327239990234375) + (float3(_14055.w, _14060.xy) * _13605)) + (float3(_14060.zw, _14065.x) * _13609)) + (_14065.yzw * _13613)) + (_14070.xyz * _13620)) + (float3(_14070.w, _14075.xy) * _13627)) + (float3(_14075.zw, _14080.x) * _13636)) + (_14080.yzw * _13643)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13656)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _14171 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_14171 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_14171 / total));\n        weights += _14171;\n        if (_13721 || (_14171 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13796, float3(1.0)), 2.0);\n        }\n        if (_13588 && (_14171 > strongest))\n        {\n            strongest = _14171;\n            spacing = _13535 * _13718;\n            info.x = float(_13714);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13531.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _14245 = !moving;\n    bool _14252;\n    if (_14245)\n    {\n        _14252 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14252 = _14245;\n    }\n    if (_14252)\n    {\n        return;\n    }\n    float4 _14257 = slot;\n    float _14259 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14257;\n    spacing = _14259;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _14268 = left * layer.w;\n    bool _14271 = !(left > 0.001000000047497451305389404296875);\n    bool _14278;\n    if (!_14271)\n    {\n        _14278 = !(_14268 > 0.0);\n    }\n    else\n    {\n        _14278 = _14271;\n    }\n    if (_14278)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14268);\n    left -= _14268;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _14296 = int(_1277.fa_pv.x + 0.5);\n    int _14301 = int(_1277.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _14301) && (i < 8); i++)\n    {\n        int param = _14296;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _14343 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _14343;\n        if (!(_14343.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14301 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _7410 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7418 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7421 = int(_7410);\n    int _7424 = int(_7418);\n    float _7434 = _7418 - float(_7424);\n    int _7488 = (_7421 * 9) + _7424;\n    int _7508 = ((_7421 + 1) * 9) + _7424;\n    return mix(mix(_7484[_7488], _7484[_7488 + 1], _7434), mix(_7484[_7508], _7484[_7508 + 1], _7434), _7410 - float(_7421));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _17052 = false;\n    float _17053 = 1.0;\n    float _17054 = 1.0;\n    float _17055 = 1.0;\n    float _17056 = 0.0;\n    float _17057 = 0.0;\n    float _17058 = 0.0;\n    float _17059 = 0.0;\n    float _17061 = 1.0;\n    bool _17062 = false;\n    float3 _17063 = float3(0.0);\n    float _17064 = 1.0;\n    float _17065 = 1.0;\n    float _17066 = 1.0;\n    float _17067 = 0.0;\n    float _17068 = 0.0;\n    float3 _17069 = float3(1.0, 0.0, 0.0);\n    float3 _17070 = float3(0.0, 0.0, 1.0);\n    float _17071 = 1.0;\n    float _17072 = 1.0;\n    bool _17073 = false;\n    float _17074 = 0.0;\n    float3 _17075 = float3(1.0, 0.0, 0.0);\n    float _17076 = 0.0;\n    float _17077 = 0.0;\n    float3 _17078 = float3(1.0);\n    float _17079 = 0.0;\n    float _7567 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7571 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7576 = (_7567 != 1.0) || (_7571 != 1.5);\n    bool _7584;\n    if (!_7576)\n    {\n        _7584 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7584 = _7576;\n    }\n    if (_7584)\n    {\n        float _7592 = (_7571 - 1.0) / (_7571 + 1.0);\n        f0 = mix(fast::min(float3(_7592 * _7592) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7567, s.albedo, float3(metallic));\n        _17053 = mix(_7567, 1.0, metallic);\n        _17052 = true;\n    }\n    float _7619 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7619 > 0.0)\n    {\n        float _7627 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _17056 = _7619;\n        _17057 = _7627;\n        float _7634 = _7627 * _7627;\n        _17058 = _7634;\n        _17059 = _7634 * _7634;\n        float _7646 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _17061 = _7646;\n        _17054 = 1.0 - (_7619 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7646, 0.0, 1.0), 5.0))));\n        _17052 = true;\n    }\n    float3 _7665 = fast::max(s.sheen_color, float3(0.0));\n    float _7674 = fast::max(_7665.x, fast::max(_7665.y, _7665.z));\n    if (_7674 > 0.0)\n    {\n        float _7682 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _17062 = true;\n        _17063 = _7665;\n        _17064 = _7682;\n        _17065 = _7682 * _7682;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7682;\n        float _7699 = fa_sheen_albedo(param, param_1);\n        _17067 = _7699;\n        _17066 = 1.0 - fast::min(_7674 * _7699, 1.0);\n        _17052 = true;\n    }\n    _17055 = _17054 * _17066;\n    float _7718 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7718 != 0.0)\n    {\n        float3 _7733 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7733;\n        if (dot(_7733, _7733) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7749 = t;\n        float3 _7750 = fast::normalize(_7749);\n        t = _7750;\n        float3 _7775 = fast::normalize((_7750 * cos(s.anisotropy_rotation)) + ((cross(n, _7750) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _17069 = _7775;\n        _17070 = cross(n, _7775);\n        float _7785 = roughness * roughness;\n        float _7791 = mix(_7785, 1.0, _7718 * _7718);\n        bool _7793 = _7718 > 0.0;\n        _17071 = _7793 ? _7791 : _7785;\n        _17072 = _7793 ? _7785 : _7791;\n        _17068 = _7718;\n        _17052 = true;\n    }\n    float _7810 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7810 > 0.0)\n    {\n        float3 _7825 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7825;\n        if (dot(_7825, _7825) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7840 = t_1;\n        float3 _7841 = fast::normalize(_7840);\n        t_1 = _7841;\n        float3 _7850 = cross(n, _7841) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _17075 = fast::normalize((t_1 * s.hair_flow.x) + (_7850 * s.hair_flow.y));\n        }\n        else\n        {\n            _17075 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7850 * sin(s.anisotropy_rotation)));\n        }\n        _17073 = true;\n        _17074 = _7810;\n        _17076 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _17077 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _17078 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _17079 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7810;\n        _17052 = true;\n    }\n    return FaLayers{ short(_17052), _17053, _17054, _17055, _17056, _17057, _17058, _17059, i.world_normal, _17061, short(_17062), _17063, _17064, _17065, _17066, _17067, _17068, _17069, _17070, _17071, _17072, short(_17073), _17074, _17075, _17076, _17077, _17078, _17079 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_1277.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6570 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6570;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _1277)\n{\n    return 1.0 + (3.0 * fast::clamp(_1277.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _7222 = (1.0 - _1277.fa_rpa_tile.w) - _1277.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _7227 = _1277.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_7222 > 0.0005000000237487256526947021484375)\n    {\n        if (_7227)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1277.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _1277, fa_env_smp, fa_probe_atlas) * _7222;\n            }\n        }\n        else\n        {\n            amb = _1277.fa_ambient.xyz * _7222;\n        }\n    }\n    bool _7277 = _1277.fa_rpa_tile.w > 0.0;\n    if (_7277)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1277.fa_rpa_tile.xy;\n            float param_4 = _1277.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _1277, fa_env_smp, fa_probe_atlas) * _1277.fa_rpa_tile.w);\n        }\n    }\n    bool _7308 = _1277.fa_rpb_tile.w > 0.0;\n    if (_7308)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1277.fa_rpb_tile.xy;\n            float param_7 = _1277.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _1277, fa_env_smp, fa_probe_atlas) * _1277.fa_rpb_tile.w);\n        }\n    }\n    if ((_7227 || _7277) || _7308)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12775 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = rec + 1;\n    float4 _12780 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = rec + 2;\n    float4 _12785 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = rec + 3;\n    float4 _12790 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    bool _12793 = _12790.z < 0.5;\n    bool _12801;\n    if (!_12793)\n    {\n        _12801 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12801 = _12793;\n    }\n    if (_12801)\n    {\n        return float3(0.0);\n    }\n    float _12808 = fast::max(_12775.w, 9.9999997473787516355514526367188e-05);\n    float3 _12811 = _12780.xyz;\n    float3 _12815 = _12775.xyz;\n    float3 _12819 = (fa_world_pos - _12815) / float3(_12808);\n    float3 _12828 = fast::min(_12819 + float3(0.5), (_12811 - float3(0.5)) - _12819);\n    float _12837 = fast::min(_12828.x, fast::min(_12828.y, _12828.z));\n    if (!(_12837 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12852 = _12811 - float3(1.0);\n    float3 _12853 = fast::clamp(_12819, float3(0.0), _12852);\n    float3 _12861 = fast::min(floor(_12853), fast::max(_12811 - float3(2.0), float3(0.0)));\n    float3 _12865 = _12853 - _12861;\n    float3 _12876 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12808));\n    int _12881 = int(_12785.y + 0.5);\n    float _12886 = 0.3257350027561187744140625 * n.y;\n    float _12890 = 0.3257350027561187744140625 * n.z;\n    float _12894 = 0.3257350027561187744140625 * n.x;\n    float _12901 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12908 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12917 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12924 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12937 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12944 = 8 + int(_12790.w);\n    float _12971;\n    float _12984;\n    float _12998;\n    for (int k = 0; k < _12944; k++)\n    {\n        float _12957 = float(k & 1);\n        float _12961 = float((k >> 1) & 1);\n        float _12965 = float((k >> 2) & 1);\n        if (_12957 > 0.5)\n        {\n            _12971 = _12865.x;\n        }\n        else\n        {\n            _12971 = 1.0 - _12865.x;\n        }\n        if (_12961 > 0.5)\n        {\n            _12984 = _12865.y;\n        }\n        else\n        {\n            _12984 = 1.0 - _12865.y;\n        }\n        if (_12965 > 0.5)\n        {\n            _12998 = _12865.z;\n        }\n        else\n        {\n            _12998 = 1.0 - _12865.z;\n        }\n        float _13008 = (_12971 * _12984) * _12998;\n        if (!(_13008 > 0.0))\n        {\n            continue;\n        }\n        float3 _13021 = fast::min(_12861 + float3(_12957, _12961, _12965), _12852);\n        int _13041 = int(((_12785.x + _13021.x) + (_12780.x * (_13021.y + (_12780.y * _13021.z)))) + 0.5);\n        float2 _13055 = float2(float(_13041 % _12881) * 10.0, 1024.0 + (float(_13041 / _12881) * 11.0));\n        float2 param_4 = _13055 + float2(9.5, 10.5);\n        float4 _13063 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _13066 = _13063.y < 0.5;\n        bool _13075;\n        if (!_13066)\n        {\n            _13075 = _13063.x > _12790.y;\n        }\n        else\n        {\n            _13075 = _13066;\n        }\n        if (_13075)\n        {\n            continue;\n        }\n        float3 _13087 = _12876 - (_12815 + (_13021 * _12808));\n        float _13090 = length(_13087);\n        float3 _13096 = _13087 / float3(fast::max(_13090, 9.9999997473787516355514526367188e-05));\n        float _13106 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_13096, n) + 1.0) * 0.5);\n        float w = _13008 * (_13106 * _13106);\n        float3 param_5 = _13096;\n        float2 param_6 = (_13055 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _13125 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _13132 = _13090 / fast::max(_12785.z, 9.9999997473787516355514526367188e-05);\n        float _13135 = _13125.x;\n        if (_13132 > _13135)\n        {\n            float _13148 = fast::max(_13125.y - (_13135 * _13135), 0.0);\n            float _13153 = _13132 - _13135;\n            float _13162 = _13148 / fast::max(_13148 + (_13153 * _13153), 9.9999999600419720025001879548654e-13);\n            w *= ((_13162 * _13162) * _13162);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _13055 + float2(0.5, 10.5);\n        float2 param_8 = _13055 + float2(1.5, 10.5);\n        float2 param_9 = _13055 + float2(2.5, 10.5);\n        float2 param_10 = _13055 + float2(3.5, 10.5);\n        float2 param_11 = _13055 + float2(4.5, 10.5);\n        float2 param_12 = _13055 + float2(5.5, 10.5);\n        float2 param_13 = _13055 + float2(6.5, 10.5);\n        float2 param_14 = _13055 + float2(7.5, 10.5);\n        float2 param_15 = _13055 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12886)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12890)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12894)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12901)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12908)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12917)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12924)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12937)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12837 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _13286;\n    if (_1277.fa_gi.z > 0.5)\n    {\n        _13286 = _12790.x;\n    }\n    else\n    {\n        _13286 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12785.w * _13286);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _13306 = _1277.fa_stereo_px.x > 0.0;\n    bool _13314;\n    if (_13306)\n    {\n        _13314 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _13314 = _13306;\n    }\n    float4 _13315;\n    if (_13314)\n    {\n        _13315 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _13315 = _1277.fa_camera_pos;\n    }\n    float3 _13327 = fast::normalize(_13315.xyz - fa_world_pos);\n    int _13332 = int(_1277.fa_gi.x + 0.5);\n    int _13337 = int(_1277.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _13337) && (k < 8); k++)\n    {\n        int param = _13332 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _13327;\n        float3 _13362 = fa_gi_grid(param, param_1, param_2, param_3, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _13367 = param_3 * left;\n        acc += (_13362 * _13367);\n        left -= _13367;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14680 = 1.0 - fa_pv_cover;\n    float left = _14680;\n    if ((_1277.fa_gi.y > 0.5) && (_14680 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14695 = fa_gi_light(param, param_1, param_2, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14695;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _1277, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_1277.fa_gi_px.x > 0.5)\n    {\n        float4 _14736 = float4(fa_world_pos, 1.0);\n        float2 _14755 = float2(dot(_1277.fa_ct_vpx, _14736), dot(_1277.fa_ct_vpy, _14736)) / float2(fast::max(dot(_1277.fa_ct_vpw, _14736), 9.9999997473787516355514526367188e-05));\n        float _14764;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _14764 = (_14755.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14764 = 0.5 - (_14755.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14755.x * 0.5) + 0.5, _14764) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_1277.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1277.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _1277, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_1277.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = (int(_1277.fa_cl_info.x) + int(_1277.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _1277, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _1277)\n{\n    return li * ((_1277.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _9396;\n    if (fa_lm.z > 0.5)\n    {\n        _9396 = 0.0;\n    }\n    else\n    {\n        _9396 = (1.0 - fast::clamp(_1277.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9412 = _1277.fa_gi_px.y > 0.5;\n    if ((_9396 >= 1.0) && (!_9412))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 3;\n    float4 _9427 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _9442;\n    if (_9412)\n    {\n        _9442 = (int(_9427.y + 0.5) & (int(_1277.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9442 = _9412;\n    }\n    if (_9442)\n    {\n        return 0.0;\n    }\n    bool _9447 = _9396 < 1.0;\n    bool _9453;\n    if (_9447)\n    {\n        _9453 = _9427.w > 0.5;\n    }\n    else\n    {\n        _9453 = _9447;\n    }\n    return _9453 ? _9396 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 3;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277);\n    float3 _9715 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n    int param_2 = li;\n    float3 _9721;\n    if (fa_light_type(param_2, fa_shadow_smp, _1277, fa_light_tex) < 0.5)\n    {\n        _9721 = fast::normalize(_9715);\n    }\n    else\n    {\n        _9721 = fast::normalize(_9715 - world_pos);\n    }\n    float3 _9736;\n    if (dot(gn, _9721) < 0.0)\n    {\n        _9736 = -gn;\n    }\n    else\n    {\n        _9736 = gn;\n    }\n    return _9736;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1390 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1403 = abs(_1390 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1409 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1409 * 4096.0), _1409);\n    float2 param_1 = fract(_1390);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1403.x, _1403.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1544 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1557 = (c - (ru * hx)) - p;\n        float3 _1563 = ru * (2.0 * hx);\n        float _1569 = fast::max(dot(_1563, _1563), 9.9999999392252902907785028219223e-09);\n        float _1573 = dot(_1557, _1563);\n        float t = fast::clamp((-_1573) / _1569, 0.0, 1.0);\n        if (_1544)\n        {\n            float _1588 = dot(r, _1563);\n            float _1594 = _1569 - (_1588 * _1588);\n            if (abs(_1594) > (9.9999997473787516355514526367188e-06 * _1569))\n            {\n                t = fast::clamp(((dot(r, _1557) * _1588) - _1573) / _1594, 0.0, 1.0);\n            }\n        }\n        return (p + _1557) + (_1563 * t);\n    }\n    float3 q = p;\n    float _1626 = dot(r, axis);\n    bool _1633;\n    if (_1544)\n    {\n        _1633 = abs(_1626) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1633 = _1544;\n    }\n    if (_1633)\n    {\n        float _1643 = dot(c - p, axis) / _1626;\n        if (_1643 > 0.0)\n        {\n            q = p + (r * _1643);\n        }\n    }\n    float3 _1656 = q - c;\n    float2 xy = float2(dot(_1656, ru), dot(_1656, uu));\n    if (shape > 0.5)\n    {\n        float _1671 = length(xy);\n        if (_1671 > hx)\n        {\n            xy *= (hx / _1671);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _1150 = abs(d);\n    float _1152 = _1150.x;\n    float _1154 = _1150.y;\n    bool _1155 = _1152 >= _1154;\n    bool _1163;\n    if (_1155)\n    {\n        _1163 = _1152 >= _1150.z;\n    }\n    else\n    {\n        _1163 = _1155;\n    }\n    int _1164;\n    if (_1163)\n    {\n        _1164 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _1177;\n        if (_1154 >= _1150.z)\n        {\n            _1177 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _1177 = (d.z > 0.0) ? 4 : 5;\n        }\n        _1164 = _1177;\n    }\n    return _1164;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1464 = dot(d, right);\n    float _1468 = dot(d, up);\n    float _1479;\n    if (((_1464 * _1464) + (_1468 * _1468)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1479 = precise::atan2(_1468, _1464) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1479 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1479 - floor(_1479)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1709 = fa_light_base(param, _1277);\n    bool _1713 = _1277.fa_ambient.w > 4.5;\n    int param_1 = _1709;\n    float4 _1717 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1709 + 1;\n    float4 _1722 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1725 = _1722.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1735 = _1713 && (_1725 > 2.5);\n    fa_light_is_area = _1735;\n    bool _1737 = _1725 < 0.5;\n    float3 l;\n    if (_1737)\n    {\n        l = fast::normalize(_1717.xyz);\n        if (_1713)\n        {\n            int param_3 = _1709 + 6;\n            float4 _1751 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1753 = _1751.z;\n            if (_1753 > 0.5)\n            {\n                int param_4 = _1709 + 4;\n                float4 _1761 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1709 + 5;\n                float4 _1766 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1787 = _1753 < 1.5;\n                bool _1794;\n                if (!_1787)\n                {\n                    _1794 = _1753 > 2.5;\n                }\n                else\n                {\n                    _1794 = _1787;\n                }\n                if (_1794)\n                {\n                    float2 param_6 = _1751.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1761.xyz) * _1761.w, (-dot(world_pos, _1766.xyz)) * _1766.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1753 > 1.5)\n                {\n                    int param_8 = _1709 + 7;\n                    int param_9 = _1709 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1751.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1834 = _1717.xyz;\n        float3 _1836 = _1834 - world_pos;\n        float3 to_light = _1836;\n        float _1839 = length(_1836);\n        float reach = _1839;\n        bool front = true;\n        if (_1735)\n        {\n            int param_14 = _1709 + 7;\n            reach = fast::max(_1839 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1709 + 4;\n            float4 _1862 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1709 + 5;\n            float4 _1867 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1709 + 6;\n            float4 _1872 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1873 = _1872.w;\n            int param_18 = _1709 + 2;\n            float3 _1880 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1882 = _1873 > 1.5;\n            bool _1890;\n            if (!_1882)\n            {\n                _1890 = dot(_1880, to_light) < 0.0;\n            }\n            else\n            {\n                _1890 = _1882;\n            }\n            front = _1890;\n            float3 r = float3(0.0);\n            bool _1896 = _1277.fa_stereo_px.x > 0.0;\n            bool _1907;\n            if (_1896)\n            {\n                _1907 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n            }\n            else\n            {\n                _1907 = _1896;\n            }\n            float4 _1908;\n            if (_1907)\n            {\n                _1908 = _1277.fa_camera_pos_r;\n            }\n            else\n            {\n                _1908 = _1277.fa_camera_pos;\n            }\n            float3 _1921 = _1908.xyz - world_pos;\n            bool _1925 = dot(n, n) > 0.5;\n            bool _1933;\n            if (_1925)\n            {\n                _1933 = dot(_1921, _1921) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1933 = _1925;\n            }\n            if (_1933)\n            {\n                r = reflect(-fast::normalize(_1921), fast::normalize(n));\n            }\n            float3 param_19 = _1834;\n            float3 param_20 = _1880;\n            float3 param_21 = _1862.xyz;\n            float3 param_22 = _1867.xyz;\n            float param_23 = _1862.w;\n            float param_24 = _1867.w;\n            float param_25 = _1873;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1969 = length(to_light);\n        dist = _1969;\n        l = to_light / float3(fast::max(_1969, 9.9999997473787516355514526367188e-05));\n        float _1983 = reach / fast::max(_1717.w, 0.001000000047497451305389404296875);\n        float _1989 = fast::clamp(1.0 - (_1983 * _1983), 0.0, 1.0);\n        float _1991;\n        if (front)\n        {\n            _1991 = _1989 * _1989;\n        }\n        else\n        {\n            _1991 = 0.0;\n        }\n        atten = _1991;\n        bool _2002 = _1725 < 2.5;\n        if ((_1725 > 1.5) && _2002)\n        {\n            int param_28 = _1709 + 2;\n            float4 _2010 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _2020 = _2010.w;\n            int param_29 = _1709 + 3;\n            float4 _2025 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _2026 = _2025.x;\n            float cos_inner = _2026;\n            if (_2026 > 1.5)\n            {\n                cos_inner = mix(_2020, 1.0, 0.25);\n            }\n            atten *= smoothstep(_2020, cos_inner, dot(-l, fast::normalize(_2010.xyz)));\n        }\n        if (_1713 && (_1725 < 1.5))\n        {\n            int param_30 = _1709 + 6;\n            float4 _2050 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_2050.z > 0.5)\n            {\n                float3 _2058 = -to_light;\n                int param_31 = _1709 + 4;\n                int param_32 = _1709 + 5;\n                float3 _2072 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2076 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2085 = float3(dot(_2058, _2072), dot(_2058, _2076), dot(_2058, cross(_2072, _2076)));\n                float3 param_33 = _2085;\n                int _2089 = fa_cube_face(param_33);\n                int param_34 = _2089;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _2116 = float2(dot(_2085, cross(param_35, param_36)), dot(_2085, param_36)) / float2(fast::max(dot(_2085, param_35), 9.9999997473787516355514526367188e-05));\n                int _2120 = _2089 / 3;\n                float2 param_37 = _2050.xy + (float2(float(_2089 - (_2120 * 3)), float(_2120)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _2116.x), 0.5 - (0.5 * _2116.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1709 + 7;\n            float4 _2150 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_2150.z > 0.5)\n            {\n                int param_40 = _1709 + 2;\n                int param_41 = _1709 + 4;\n                int param_42 = _1709 + 5;\n                float2 param_43 = _2150.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1713 && _2002)\n            {\n                int param_48 = _1709 + 6;\n                float4 _2197 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1709 + 7;\n                float4 _2202 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _2205 = _2197.z > 0.5;\n                bool _2212;\n                if (!_2205)\n                {\n                    _2212 = _2202.z > 0.5;\n                }\n                else\n                {\n                    _2212 = _2205;\n                }\n                if (_2212)\n                {\n                    int param_50 = _1709 + 2;\n                    float4 _2219 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _2223 = fast::normalize(_2219.xyz);\n                    int param_51 = _1709 + 4;\n                    float4 _2228 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1709 + 5;\n                    float4 _2233 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_2205)\n                    {\n                        float3 _2241 = -to_light;\n                        float _2248 = _2219.w;\n                        float _2264 = 0.5 / fast::max(dot(_2241, _2223) * (sqrt(fast::max(1.0 - (_2248 * _2248), 0.0)) / fast::max(_2248, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _2197.xy;\n                        float2 param_54 = float2(0.5 + (dot(_2241, _2228.xyz) * _2264), 0.5 - (dot(_2241, _2233.xyz) * _2264));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_2202.z > 0.5)\n                    {\n                        float2 param_55 = _2202.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2223;\n                        float3 param_58 = _2228.xyz;\n                        float3 param_59 = _2233.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _17040 = _1722.xyz * atten;\n    if (_1713)\n    {\n        _17040 *= fa_light_tint;\n    }\n    int _2333;\n    if (_1737)\n    {\n        _2333 = 0;\n    }\n    else\n    {\n        _2333 = ((_1725 > 1.5) && (_1725 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _17040, atten, 1.0, dist, _2333 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _3088)\n{\n    float _3076;\n    if (i == 0)\n    {\n        _3076 = _3088.fa_shadow_split.x;\n    }\n    else\n    {\n        float _3094;\n        if (i == 1)\n        {\n            _3094 = _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            float _3102;\n            if (i == 2)\n            {\n                _3102 = _3088.fa_shadow_split.z;\n            }\n            else\n            {\n                _3102 = _3088.fa_shadow_split.w;\n            }\n            _3094 = _3102;\n        }\n        _3076 = _3094;\n    }\n    return _3076;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    int param = (int(_3088.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3544 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _3088);\n    int _3547 = entry & 3;\n    float _3550;\n    if (_3547 == 0)\n    {\n        _3550 = _3544.x;\n    }\n    else\n    {\n        float _3558;\n        if (_3547 == 1)\n        {\n            _3558 = _3544.y;\n        }\n        else\n        {\n            float _3566;\n            if (_3547 == 2)\n            {\n                _3566 = _3544.z;\n            }\n            else\n            {\n                _3566 = _3544.w;\n            }\n            _3558 = _3566;\n        }\n        _3550 = _3558;\n    }\n    return _3550;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _3088)\n{\n    float _3593 = 0.125 * exp2(float(level0));\n    float _3599 = exp2(float(got - level0));\n    float _3622 = _3593 * _3599;\n    return float4(_3088.fa_vsm_win[got].xy + (floor((page + floor(((_3088.fa_vsm_win[level0].xy - _3088.fa_vsm_win[got].xy) / float2(_3593)) + float2(0.5))) / float2(_3599)) * _3622), _3622, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    float _3641 = 0.125 * exp2(float(level0));\n    float2 _3650 = floor((at - _3088.fa_vsm_win[level0].xy) / float2(_3641));\n    float _3652 = _3650.x;\n    bool _3653 = _3652 < 0.0;\n    bool _3660;\n    if (!_3653)\n    {\n        _3660 = _3650.y < 0.0;\n    }\n    else\n    {\n        _3660 = _3653;\n    }\n    bool _3667;\n    if (!_3660)\n    {\n        _3667 = _3652 >= 64.0;\n    }\n    else\n    {\n        _3667 = _3660;\n    }\n    bool _3674;\n    if (!_3667)\n    {\n        _3674 = _3650.y >= 64.0;\n    }\n    else\n    {\n        _3674 = _3667;\n    }\n    if (_3674)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3690 = (int2(_3088.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3650)) & int2(63);\n    int param = level0;\n    int param_1 = (_3690.y * 64) + _3690.x;\n    float _3702 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _3088);\n    if (_3702 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3714 = (int(_3702 + 0.5) >> 14) & 15;\n    if (_3714 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3714;\n        float2 param_4 = _3650;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _3088).xyz, _3702);\n    }\n    return float4(_3088.fa_vsm_win[level0].xy + (_3650 * _3641), _3641, _3702);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _3088)\n{\n    int _3751 = int(found.w + 0.5);\n    int _3759 = (_3751 & 16383) - 1;\n    int _3765 = int(_3088.fa_vsm_az.w + 0.5);\n    float _3769 = found.z * 0.0078125;\n    float _3774;\n    if (_3088.fa_shadow_bias.y > 0.0)\n    {\n        _3774 = _3088.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3774 = found.z * 0.01171875;\n    }\n    float _3787 = _3774 * b.z;\n    int _3813 = _3759 / _3765;\n    float2 _3824 = float2(float(_3759 - (_3813 * _3765)), float(_3813)) * 136.0;\n    uv = ((_3824 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3787)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _3088.fa_vsm_atlas.xy;\n    rect = float4((_3824 + float2(0.5)) / _3088.fa_vsm_atlas.xy, (_3824 + float2(135.5)) / _3088.fa_vsm_atlas.xy);\n    float _3858 = fast::max(_3088.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3863;\n    if (_3088.fa_shadow_bias.x > 0.0)\n    {\n        _3863 = _3088.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3863 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3787)) - _3088.fa_vsm_ax.w) * _3088.fa_vsm_ay.w, 0.0, 1.0) - ((_3863 * (1.0 + (0.5 * b.w))) / _3858), _3769, _3858, ((_3769 * fast::min(b.w, 3.0)) * 0.5) / _3858);\n    fa_vsm_fresh = float(_3751 >> 18);\n    return (_3751 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _3088)\n{\n    float _3391 = fast::max(_3088.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3396 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3402 = sqrt(1.0 - (_3396 * _3396));\n    float _3410 = fast::min(_3402 / fast::max(_3396, 0.20000000298023223876953125), 4.0);\n    float _3415;\n    if (_3088.fa_shadow_bias.y > 0.0)\n    {\n        _3415 = _3088.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3415 = 1.5 * _3088.fa_shadow_info[ci].x;\n    }\n    float4 _3440 = _3088.fa_shadow_mat[ci] * float4(world + (n * (_3415 * _3402)), 1.0);\n    rect = _3088.fa_shadow_rect[ci];\n    uv = _3440.xy;\n    z = float4(0.0);\n    float _3448 = _3440.x;\n    bool _3451 = _3448 < rect.x;\n    bool _3460;\n    if (!_3451)\n    {\n        _3460 = _3448 > rect.z;\n    }\n    else\n    {\n        _3460 = _3451;\n    }\n    bool _3469;\n    if (!_3460)\n    {\n        _3469 = _3440.y < rect.y;\n    }\n    else\n    {\n        _3469 = _3460;\n    }\n    bool _3478;\n    if (!_3469)\n    {\n        _3478 = _3440.y > rect.w;\n    }\n    else\n    {\n        _3478 = _3469;\n    }\n    bool _3485;\n    if (!_3478)\n    {\n        _3485 = _3440.z > 1.0;\n    }\n    else\n    {\n        _3485 = _3478;\n    }\n    if (_3485)\n    {\n        return false;\n    }\n    float _3494;\n    if (_3088.fa_shadow_bias.x > 0.0)\n    {\n        _3494 = _3088.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3494 = 1.5 * _3088.fa_shadow_info[ci].x;\n    }\n    z = float4(_3440.z - ((_3494 * (1.0 + (0.5 * _3410))) / _3391), _3088.fa_shadow_info[ci].x, _3391, ((_3088.fa_shadow_info[ci].x * fast::min(_3410, 3.0)) * 0.5) / _3391);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _3135 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _3139;\n    if (conv.x < 0.5)\n    {\n        _3139 = _3135;\n    }\n    else\n    {\n        _3139 = (conv.y * conv.z) / (conv.z - (_3135 * (conv.z - conv.y)));\n    }\n    return _3139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    float _3037;\n    if (gl_FragCoord.x >= _1277.fa_stereo_px.x)\n    {\n        _3037 = _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _3037 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_3037, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _3185 = fa_shadow_noise(_1277, gl_FragCoord) * 6.283185482025146484375;\n    float2 _3191 = float2(cos(_3185), sin(_3185));\n    float2 dir = _3191;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _3200;\n        if (k < 0.0)\n        {\n            _3200 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _3200 = k;\n        }\n        float _3222 = fast::clamp((_3200 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3240 = sqrt((float(i) + 0.5) * 0.0625) * _3222;\n            float2 param_3 = uv + (dir * (_3088.fa_shadow_bias.zw * _3240));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3254 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_3254 < (zr - (_3240 * plane)))\n            {\n                sum += _3254;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3282 = sum / cnt;\n        float _3292;\n        if (k < 0.0)\n        {\n            _3292 = (-k) / fast::max(_3282, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3292 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3282, 0.0) * unit) * _3292) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _3191;\n    }\n    float lit = 0.0;\n    int _3326 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3326; i_1++)\n    {\n        float _3345 = sqrt((float(i_1) + 0.5) / float(_3326)) * radius;\n        float2 param_7 = uv + (dir * (_3088.fa_shadow_bias.zw * _3345));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3345 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3326);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    if (_1277.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4846 = int(_3088.fa_shadow_cfg.x + 0.5);\n    if (_4846 < 1)\n    {\n        return 1.0;\n    }\n    bool _4855 = _3088.fa_shadow_lcfg.y > 0.5;\n    float _4865 = dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz);\n    float _4868;\n    if (_4855)\n    {\n        _4868 = _3088.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4846 - 1;\n        _4868 = fa_shadow_split_at(param, _3088);\n    }\n    if (_4865 > _4868)\n    {\n        return 1.0;\n    }\n    int _4890 = int(_3088.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4855)\n    {\n        int _4907 = int(_3088.fa_vsm_sel.w + 0.5);\n        float _4922 = log2(fast::max(((_3088.fa_vsm_sel.x * _4865) + _3088.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3088.fa_vsm_sel.z;\n        int _4927 = clamp(int(floor(_4922)), 0, _4907);\n        own = _4927;\n        if (((_3088.fa_shadow_cfg.y > 0.0) && (_4922 > 0.0)) && (_4927 < _4907))\n        {\n            t = fast::clamp((fract(_4922) - (1.0 - _3088.fa_shadow_cfg.y)) / _3088.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4952 = (_4890 == 2) && (own < _4907);\n        wide = _4952;\n        int _4954;\n        if (_4952)\n        {\n            _4954 = min((own + 2), _4907);\n        }\n        else\n        {\n            _4954 = own;\n        }\n        m = _4954;\n        end = _4907 + 1;\n        tries = _4907 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4970 = _4846 > 1;\n        bool _4977;\n        if (_4970)\n        {\n            _4977 = _4865 > _3088.fa_shadow_split.x;\n        }\n        else\n        {\n            _4977 = _4970;\n        }\n        if (_4977)\n        {\n            m = 1;\n        }\n        bool _4981 = _4846 > 2;\n        bool _4988;\n        if (_4981)\n        {\n            _4988 = _4865 > _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            _4988 = _4981;\n        }\n        if (_4988)\n        {\n            m = 2;\n        }\n        bool _4992 = _4846 > 3;\n        bool _4999;\n        if (_4992)\n        {\n            _4999 = _4865 > _3088.fa_shadow_split.z;\n        }\n        else\n        {\n            _4999 = _4992;\n        }\n        if (_4999)\n        {\n            m = 3;\n        }\n        int _5003 = min(_4846, 4);\n        end = _5003;\n        tries = _5003;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4855)\n    {\n        pa = float4(dot(world, _3088.fa_vsm_ax.xyz), dot(world, _3088.fa_vsm_ay.xyz), dot(n, _3088.fa_vsm_ax.xyz), dot(n, _3088.fa_vsm_ay.xyz));\n        float _5039 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _5045 = sqrt(1.0 - (_5039 * _5039));\n        pb = float4(dot(world, _3088.fa_vsm_az.xyz), dot(n, _3088.fa_vsm_az.xyz), _5045, fast::min(_5045 / fast::max(_5039, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _5138;\n    int _5209;\n    float _5237;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4855)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _5092 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _3088);\n            float _5094 = _5092.w;\n            bool _5095 = _5094 >= 0.0;\n            has = _5095;\n            none = (_5094 > (-1.5)) && (!_5095);\n            if (_5095)\n            {\n                float4 param_3 = _5092;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _5115 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _3088);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5115;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _5131 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _3088);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5131;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _5138 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _5138 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4890;\n            float param_25 = _3088.fa_shadow_cfg.w;\n            float param_26 = _5138;\n            float _5180 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1277, gl_FragCoord, _3088, fa_shadow_tex);\n            v = _5180;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5209 = end;\n            }\n            else\n            {\n                _5209 = m + 1;\n            }\n            m = _5209;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4855)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_3088.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5237 = fa_shadow_split_at(param_27, _3088);\n                }\n                else\n                {\n                    _5237 = _3088.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5256 = _3088.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _3088) - _5237, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4865 - (fa_shadow_split_at(param_29, _3088) - _5256)) / _5256, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4855)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4855)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5305 = fast::max(_3088.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _3088.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4865 - (_3088.fa_shadow_split.x - _5305)) / _5305, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5326;\n        if ((found + 1) < _4846)\n        {\n            _5326 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5326 = 1.0;\n        }\n        s = mix(s, _5326, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5516 = _1277.fa_ct_b.y > 0.5;\n    bool _5522;\n    if (_5516)\n    {\n        _5522 = _1277.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5522 = _5516;\n    }\n    if (_5522)\n    {\n        float _5536 = dot(_1277.fa_ct_fwd.xyz, fa_world_pos) + _1277.fa_ct_fwd.w;\n        float4 _5544 = float4(fa_world_pos, 1.0);\n        float _5550 = dot(_1277.fa_ct_vpw, _5544);\n        if (_5550 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5569 = float2(dot(_1277.fa_ct_vpx, _5544), dot(_1277.fa_ct_vpy, _5544)) / float2(_5550);\n            float _5574 = (_5569.x * 0.5) + 0.5;\n            float _5578;\n            if (_1277.fa_ct_a.y > 0.5)\n            {\n                _5578 = (_5569.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5578 = 0.5 - (_5569.y * 0.5);\n            }\n            bool _5594 = _5574 >= 0.0;\n            bool _5600;\n            if (_5594)\n            {\n                _5600 = _5574 < 1.0;\n            }\n            else\n            {\n                _5600 = _5594;\n            }\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5578 >= 0.0;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5578 < 1.0;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            if (_5612)\n            {\n                int2 _5628 = clamp(int2(float2(_5574, _5578) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1));\n                float4 _5635 = fa_screen_tex.read(uint2(_5628), 0);\n                bool _5638 = _5635.w > 0.5;\n                bool _5654;\n                if (_5638)\n                {\n                    _5654 = abs(_5536 - _5635.x) <= (((0.00200000009499490261077880859375 * _5536) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5654 = _5638;\n                }\n                if (_5654)\n                {\n                    rt_hit = true;\n                    rt_vis = _5635.y;\n                    if (_1277.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5674 = fa_screen_tex.read(uint2((_5628 + int2(int(_1277.fa_ct_a.z), 0))), 0);\n                        float _5675 = _5674.x;\n                        if (_5675 < 16777214.0)\n                        {\n                            float param = _5675;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5688 = _1277.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5688)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5701 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n        sun = _5701;\n    }\n    if (rt_hit)\n    {\n        float _5706;\n        if (_5688)\n        {\n            _5706 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5706 = rt_vis;\n        }\n        return _5706;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5724 = clamp(p, int2(0), size - int2(1));\n    float4 _5731 = fa_screen_tex.read(uint2(_5724), 0);\n    bool _5734 = _5731.w > 0.5;\n    bool _5744;\n    if (_5734)\n    {\n        _5744 = abs(d - _5731.x) <= tol;\n    }\n    else\n    {\n        _5744 = _5734;\n    }\n    if (_5744)\n    {\n        best = fast::min(best, mod(floor(_5731.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5724;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3921 = int(face.y + 0.5);\n    int _3932 = 32 >> _3921;\n    int _3935 = 32 >> ((want < _3921) ? _3921 : want);\n    int n = _3935;\n    float2 _3947 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3959 = int2(fast::clamp(floor(_3947 * float(_3935)), float2(0.0), float2(float(_3935 - 1))));\n    int2 page = _3959;\n    int _3977 = (((((_3932 * _3932) - (_3935 * _3935)) * 4) / 3) + (_3959.y * _3935)) + _3959.x;\n    int param = int(face.x + 0.5) + (_3977 >> 2);\n    float4 _3987 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _3990 = _3977 & 3;\n    float _3994;\n    if (_3990 == 0)\n    {\n        _3994 = _3987.x;\n    }\n    else\n    {\n        float _4002;\n        if (_3990 == 1)\n        {\n            _4002 = _3987.y;\n        }\n        else\n        {\n            float _4010;\n            if (_3990 == 2)\n            {\n                _4010 = _3987.z;\n            }\n            else\n            {\n                _4010 = _3987.w;\n            }\n            _4002 = _4010;\n        }\n        _3994 = _4002;\n    }\n    if (_3994 < 0.5)\n    {\n        return -1;\n    }\n    int _4029 = int(_3994 + 0.5);\n    int _4033 = (_4029 >> 14) & 15;\n    int _4035 = 32 >> _4033;\n    n = _4035;\n    float _4038 = float(_4035);\n    page = int2(fast::clamp(floor(_3947 * _4038), float2(0.0), float2(float(_4035 - 1))));\n    int _4050 = (_4029 & 16383) - 1;\n    int _4055 = int(_3088.fa_vsm_az.w + 0.5);\n    float _4066 = ((2.0 * face.z) * q.z) / (_4038 * 128.0);\n    float _4071;\n    if (biases.y > 0.0)\n    {\n        _4071 = biases.y;\n    }\n    else\n    {\n        _4071 = 1.5 * _4066;\n    }\n    float3 _4085 = q + (dq * _4071);\n    float _4093 = _4085.z;\n    int _4113 = _4050 / _4055;\n    float2 _4123 = float2(float(_4050 - (_4113 * _4055)), float(_4113)) * 136.0;\n    uv = ((_4123 + float2(4.0)) + fast::clamp(((((_4085.xy / float2((2.0 * face.z) * fast::max(_4093, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _3088.fa_vsm_atlas.xy;\n    rect = float4((_4123 + float2(0.5)) / _3088.fa_vsm_atlas.xy, (_4123 + float2(135.5)) / _3088.fa_vsm_atlas.xy);\n    float _4153;\n    if (biases.x > 0.0)\n    {\n        _4153 = biases.x;\n    }\n    else\n    {\n        _4153 = 1.5 * _4066;\n    }\n    z = float4(_4093 - (_4153 * (1.0 + (0.5 * biases.z))), _4066, (_4066 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_4029 >> 18);\n    return _4033;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    bool _4187 = _1277.fa_pbr.z < 0.5;\n    bool _4194;\n    if (!_4187)\n    {\n        _4194 = _3088.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _4194 = _4187;\n    }\n    if (_4194)\n    {\n        return 1.0;\n    }\n    int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _4207 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _4208 = _4207.x;\n    if (_4208 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4217 = int(_4208 + 0.5);\n    int param_1 = _4217;\n    float4 _4221 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _4217 + 1;\n    float4 _4226 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _4229 = _4221.y;\n    if (_4229 > 0.0)\n    {\n        float _4246 = 1.0 - smoothstep(0.75 * _4229, _4229, length(world - _3088.fa_shadow_eye.xyz));\n        fade = _4246;\n        if (_4246 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4254 = _4221.x;\n    bool _4255 = _4254 > 2.5;\n    int face = 0;\n    bool _4259 = _4254 > 3.5;\n    bool _4271;\n    if (!_4259)\n    {\n        bool _4264 = !_4255;\n        bool _4270;\n        if (_4264)\n        {\n            _4270 = _4254 > 1.5;\n        }\n        else\n        {\n            _4270 = _4264;\n        }\n        _4271 = _4270;\n    }\n    else\n    {\n        _4271 = _4259;\n    }\n    if (_4271)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4285 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4291 = sqrt(1.0 - (_4285 * _4285));\n    int _4296 = int(_4221.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4255)\n    {\n        int param_4 = _4217 + 2;\n        float4 _4315 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_4217 + 3) + face;\n        float4 _4322 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4322.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4333 = world - lpos;\n        float3 axis;\n        if (_4259)\n        {\n            int param_6 = face;\n            float3 param_7 = _4333;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4291;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4217 + 4;\n            float3 _4363 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _4217 + 5;\n            float3 _4369 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _4217 + 6;\n            float3 _4375 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4333, _4363), dot(_4333, _4369), dot(_4333, _4375));\n            float3 _4395 = float3(dot(n, _4363), dot(n, _4369), dot(n, _4375));\n            axis = _4395;\n            dq = _4395 * _4291;\n        }\n        planes = _4315.xy;\n        bool _4405 = q.z < _4315.x;\n        bool _4414;\n        if (!_4405)\n        {\n            _4414 = q.z > planes.y;\n        }\n        else\n        {\n            _4414 = _4405;\n        }\n        bool _4427;\n        if (!_4414)\n        {\n            _4427 = abs(q.x) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4427 = _4414;\n        }\n        bool _4440;\n        if (!_4427)\n        {\n            _4440 = abs(q.y) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4440 = _4427;\n        }\n        if (_4440)\n        {\n            return 1.0;\n        }\n        float _4447 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_4226.xy, fast::min(sqrt(1.0 - (_4447 * _4447)) / fast::max(abs(dot(n, _4333)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4322.xy, _4315.w, 0.0);\n        int _4520 = clamp(int(floor(log2(fast::max(fast::max((_3088.fa_vsm_sel.x * dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz)) + _3088.fa_vsm_sel.y, 0.0) / fast::max(_4315.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4226.z)), int(_4322.z + 0.5), 5);\n        own = _4520;\n        bool _4525 = (_4296 == 2) && (_4520 < 5);\n        wide = _4525;\n        tries = _4525 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4534 = (_4217 + 2) + (face * 6);\n        int param_15 = _4534;\n        int param_16 = _4534 + 1;\n        int param_17 = _4534 + 3;\n        float4 _4548 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4534 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4534 + 5;\n        float4 _4557 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4569 = _4557.x * fast::max(dot(_4548, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4586 = fast::clamp(dot(n, _4548.xyz), -1.0, 1.0);\n        float _4605 = fast::min(sqrt(1.0 - (_4586 * _4586)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4548, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4608 = _4226.y;\n        float _4610;\n        if (_4608 > 0.0)\n        {\n            _4610 = _4608;\n        }\n        else\n        {\n            _4610 = 1.5 * _4569;\n        }\n        float4 _4630 = float4(world + (n * (_4610 * _4291)), 1.0);\n        float _4634 = dot(_4548, _4630);\n        if (_4634 < _4557.y)\n        {\n            return 1.0;\n        }\n        float2 _4651 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4630), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4630)) / float2(_4634);\n        uv = _4651;\n        bool _4656 = _4651.x < rect.x;\n        bool _4665;\n        if (!_4656)\n        {\n            _4665 = uv.x > rect.z;\n        }\n        else\n        {\n            _4665 = _4656;\n        }\n        bool _4674;\n        if (!_4665)\n        {\n            _4674 = uv.y < rect.y;\n        }\n        else\n        {\n            _4674 = _4665;\n        }\n        bool _4683;\n        if (!_4674)\n        {\n            _4683 = uv.y > rect.w;\n        }\n        else\n        {\n            _4683 = _4674;\n        }\n        if (_4683)\n        {\n            return 1.0;\n        }\n        float _4689 = _4226.x;\n        float _4691;\n        if (_4689 > 0.0)\n        {\n            _4691 = _4689;\n        }\n        else\n        {\n            _4691 = 1.5 * _4569;\n        }\n        z = float4(_4634 - (_4691 * (1.0 + (0.5 * _4605))), _4569, (_4569 * fast::min(_4605, 3.0)) * 0.5, 0.0);\n        planes = _4557.yz;\n    }\n    float s = -1.0;\n    int _4731;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4763;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4255)\n        {\n            if (wide)\n            {\n                _4731 = min((own + 2), 5);\n            }\n            else\n            {\n                _4731 = own;\n            }\n            int param_20 = _4731;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4752 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _3088);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4752;\n            if (_4752 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4763 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4763 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4296;\n        float param_37 = _4221.w;\n        float param_38 = _4763;\n        float _4806 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1277, gl_FragCoord, _3088, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4806 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4806;\n        if (_4255)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4826;\n    if (s < 0.0)\n    {\n        _4826 = 1.0;\n    }\n    else\n    {\n        _4826 = mix(1.0, s, fade);\n    }\n    return _4826;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _6107 = _1277.fa_ct_b.w > 0.5;\n    bool _6113;\n    if (_6107)\n    {\n        _6113 = _1277.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _6113 = _6107;\n    }\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = _3088.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    if (_6119)\n    {\n        int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _6131 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _6132 = _6131.z;\n        if (_6132 > 0.5)\n        {\n            traced = true;\n            float _6145 = dot(_1277.fa_ct_fwd.xyz, world) + _1277.fa_ct_fwd.w;\n            float _6151 = ((0.00200000009499490261077880859375 * _6145) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _6157 = float4(world, 1.0);\n            float _6162 = dot(_1277.fa_ct_vpw, _6157);\n            if (_6162 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _6179 = float2(dot(_1277.fa_ct_vpx, _6157), dot(_1277.fa_ct_vpy, _6157)) / float2(_6162);\n                float _6184 = (_6179.x * 0.5) + 0.5;\n                float _6188;\n                if (_1277.fa_ct_a.y > 0.5)\n                {\n                    _6188 = (_6179.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _6188 = 0.5 - (_6179.y * 0.5);\n                }\n                bool _6204 = _6184 >= 0.0;\n                bool _6210;\n                if (_6204)\n                {\n                    _6210 = _6184 < 1.0;\n                }\n                else\n                {\n                    _6210 = _6204;\n                }\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6188 >= 0.0;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6188 < 1.0;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                if (_6222)\n                {\n                    int2 _6229 = int2(_1277.fa_ct_a.zw);\n                    int2 _6240 = clamp(int2(float2(_6184, _6188) * _1277.fa_ct_a.zw), int2(0), _6229 - int2(1));\n                    bool _6243 = _6132 < 1.5;\n                    float _6244;\n                    if (_6243)\n                    {\n                        _6244 = 1.0;\n                    }\n                    else\n                    {\n                        _6244 = (_6132 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _6258 = fa_screen_tex.read(uint2(_6240), 0);\n                    bool _6261 = _6258.w > 0.5;\n                    bool _6271;\n                    if (_6261)\n                    {\n                        _6271 = abs(_6145 - _6258.x) <= _6151;\n                    }\n                    else\n                    {\n                        _6271 = _6261;\n                    }\n                    if (_6271)\n                    {\n                        best = mod(floor(_6258.z / _6244), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _6240;\n                    }\n                    else\n                    {\n                        int2 param_1 = _6240 + int2(-1);\n                        int2 param_2 = _6229;\n                        float param_3 = _6145;\n                        float param_4 = _6151;\n                        float param_5 = _6244;\n                        float param_6 = best;\n                        float _6296 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6296;\n                        int2 param_7 = _6240 + int2(0, -1);\n                        int2 param_8 = _6229;\n                        float param_9 = _6145;\n                        float param_10 = _6151;\n                        float param_11 = _6244;\n                        float param_12 = _6296;\n                        float _6310 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6310;\n                        int2 param_13 = _6240 + int2(1, -1);\n                        int2 param_14 = _6229;\n                        float param_15 = _6145;\n                        float param_16 = _6151;\n                        float param_17 = _6244;\n                        float param_18 = _6310;\n                        float _6324 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6324;\n                        int2 param_19 = _6240 + int2(-1, 0);\n                        int2 param_20 = _6229;\n                        float param_21 = _6145;\n                        float param_22 = _6151;\n                        float param_23 = _6244;\n                        float param_24 = _6324;\n                        float _6338 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6338;\n                        int2 param_25 = _6240 + int2(1, 0);\n                        int2 param_26 = _6229;\n                        float param_27 = _6145;\n                        float param_28 = _6151;\n                        float param_29 = _6244;\n                        float param_30 = _6338;\n                        float _6352 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6352;\n                        int2 param_31 = _6240 + int2(-1, 1);\n                        int2 param_32 = _6229;\n                        float param_33 = _6145;\n                        float param_34 = _6151;\n                        float param_35 = _6244;\n                        float param_36 = _6352;\n                        float _6366 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6366;\n                        int2 param_37 = _6240 + int2(0, 1);\n                        int2 param_38 = _6229;\n                        float param_39 = _6145;\n                        float param_40 = _6151;\n                        float param_41 = _6244;\n                        float param_42 = _6366;\n                        float _6380 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6380;\n                        int2 param_43 = _6240 + int2(1);\n                        int2 param_44 = _6229;\n                        float param_45 = _6145;\n                        float param_46 = _6151;\n                        float param_47 = _6244;\n                        float param_48 = _6380;\n                        float _6394 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6394;\n                    }\n                    if ((_1277.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _6413 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_6229.x, 0))), 0);\n                        float _6417;\n                        if (_6243)\n                        {\n                            _6417 = _6413.y;\n                        }\n                        else\n                        {\n                            float _6425;\n                            if (_6132 < 2.5)\n                            {\n                                _6425 = _6413.z;\n                            }\n                            else\n                            {\n                                _6425 = _6413.w;\n                            }\n                            _6417 = _6425;\n                        }\n                        if (_6417 < 16777214.0)\n                        {\n                            float param_49 = _6417;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6444 = !traced;\n    bool _6451;\n    if (!_6444)\n    {\n        _6451 = _1277.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _6451 = _6444;\n    }\n    if (_6451)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6464 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n        m = _6464;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088)\n{\n    bool _8595 = _1277.fa_ct_a.x < 0.5;\n    bool _8602;\n    if (!_8595)\n    {\n        _8602 = _3088.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8602 = _8595;\n    }\n    if (_8602)\n    {\n        return 1.0;\n    }\n    int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8615 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _8616 = _8615.y;\n    float len = _8616;\n    if (_8616 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8626 = _1277.fa_stereo_px.x > 0.0;\n    bool _8634;\n    if (_8626)\n    {\n        _8634 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _8634 = _8626;\n    }\n    float4 _8635;\n    if (_8634)\n    {\n        _8635 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _8635 = _1277.fa_camera_pos;\n    }\n    float _8646 = length(world - _8635.xyz);\n    float _8655 = 1.0 - smoothstep(0.5 * _1277.fa_ct_b.x, _1277.fa_ct_b.x, _8646);\n    if (_8655 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8661 = len;\n    float _8664 = fast::min(_8661, 0.89999997615814208984375 * dist);\n    len = _8664;\n    float _8669 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8646);\n    float _8674 = _8669 + (0.5 * _8664);\n    float3 _8680 = world + (gn * _8669);\n    float _8682 = fa_shadow_noise(_1277, gl_FragCoord);\n    float occ = 0.0;\n    float _8743;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8697 = (float(k) + _8682) * 0.083333335816860198974609375;\n        float3 _8705 = _8680 + (l * (_8697 * len));\n        float4 _8711 = float4(_8705, 1.0);\n        float _8716 = dot(_1277.fa_ct_vpw, _8711);\n        if (_8716 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8734 = float2(dot(_1277.fa_ct_vpx, _8711), dot(_1277.fa_ct_vpy, _8711)) / float2(_8716);\n        float _8738 = _8734.x * 0.5;\n        float _8739 = _8738 + 0.5;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _8743 = (_8734.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8743 = 0.5 - (_8734.y * 0.5);\n        }\n        bool _8759 = _8739 < 0.0;\n        bool _8766;\n        if (!_8759)\n        {\n            _8766 = _8739 >= 1.0;\n        }\n        else\n        {\n            _8766 = _8759;\n        }\n        bool _8773;\n        if (!_8766)\n        {\n            _8773 = _8743 < 0.0;\n        }\n        else\n        {\n            _8773 = _8766;\n        }\n        bool _8780;\n        if (!_8773)\n        {\n            _8780 = _8743 >= 1.0;\n        }\n        else\n        {\n            _8780 = _8773;\n        }\n        if (_8780)\n        {\n            break;\n        }\n        float4 _8804 = fa_screen_tex.read(uint2(clamp(int2(float2(_8739, _8743) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1))), 0);\n        if (_8804.w < 0.5)\n        {\n            continue;\n        }\n        float _8822 = (dot(_1277.fa_ct_fwd.xyz, _8705) + _1277.fa_ct_fwd.w) - _8804.x;\n        if ((_8822 > _8669) && (_8822 < _8674))\n        {\n            occ = fast::max(occ, (1.0 - (_8697 * _8697)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8739, 0.5 - _8738), fast::min(_8743, 1.0 - _8743))));\n        }\n    }\n    return 1.0 - (occ * _8655);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm)\n{\n    int param = li;\n    float _9520 = fa_baked_keep(param, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_lm);\n    if (_9520 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, fa_shadow_smp, _1277, fa_light_tex) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9546 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _17123 = _9546.color;\n    float _17124 = _9546.attenuation;\n    float _17125 = _9546.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9550 = shadow_always || fa_light_is_area;\n    bool _9557;\n    if (!_9550)\n    {\n        _9557 = _3088.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9557 = _9550;\n    }\n    bool _9566;\n    if (!_9557)\n    {\n        _9566 = dot(seen, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9566 = _9557;\n    }\n    bool _9575;\n    if (!_9566)\n    {\n        _9575 = dot(coat, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9575 = _9566;\n    }\n    bool _9582;\n    if (_9575)\n    {\n        _9582 = _9546.type == 0;\n    }\n    else\n    {\n        _9582 = _9575;\n    }\n    if (_9582 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9546.direction;\n        float _9593 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex, fa_world_pos);\n        _17125 = _9593;\n        _17123 = (_17123 * _9593) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9610;\n        if (_9575)\n        {\n            _9610 = _9546.type != 0;\n        }\n        else\n        {\n            _9610 = _9575;\n        }\n        bool _9616;\n        if (_9610)\n        {\n            _9616 = _17124 > 0.0;\n        }\n        else\n        {\n            _9616 = _9610;\n        }\n        if (_9616)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _1277);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9546.direction;\n            float _9635 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n            _17125 = _9635;\n            _17123 = (_17123 * _9635) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9654;\n    if (_9575)\n    {\n        _9654 = _1277.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9654 = _9575;\n    }\n    bool _9660;\n    if (_9654)\n    {\n        _9660 = _17124 > 0.0;\n    }\n    else\n    {\n        _9660 = _9654;\n    }\n    if (_9660)\n    {\n        float _9667;\n        if (_9546.type == 0)\n        {\n            _9667 = 1000000000.0;\n        }\n        else\n        {\n            _9667 = _9546._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9546.direction;\n        float param_18 = _9667;\n        float _9685 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088);\n        _17125 *= _9685;\n        _17123 *= _9685;\n    }\n    float _9698 = _17124;\n    float _9699 = _9698 * _9520;\n    _17124 = _9699;\n    float3 _9703 = _17123;\n    float3 _9704 = _9703 * _9520;\n    _17123 = _9704;\n    return LightSample{ _9546.direction, _9704, _9699, _17125, _9546._distance, _9546.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9775 = v - (n * dot(v, n));\n    float3 t = _9775;\n    float _9779 = dot(_9775, _9775);\n    float l2 = _9779;\n    if (_9779 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9789;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9789 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9789 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9789;\n        l2 = dot(_9789, _9789);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _10176;\n    if ((j == 0) || (j == 7))\n    {\n        _10176 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10186;\n        if ((j == 3) || (j == 4))\n        {\n            _10186 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10186 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10176 = _10186;\n    }\n    float _10207;\n    if ((j == 1) || (j == 2))\n    {\n        _10207 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10216;\n        if ((j == 5) || (j == 6))\n        {\n            _10216 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10216 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10207 = _10216;\n    }\n    return (pc + (ex * _10176)) + (ey * _10207);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9824 = dot(a, a);\n    float _9828 = dot(b, b);\n    if ((_9824 < 1.0000000195414813782625560981111e-24) || (_9828 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9842 = a * rsqrt(_9824);\n    float3 _9847 = b * rsqrt(_9828);\n    float _9851 = dot(_9842, _9847);\n    float _9854 = abs(_9851);\n    float g = (((((((((((0.0416471660137176513671875 * _9854) - 0.1924748718738555908203125) * _9854) + 0.4179156124591827392578125) * _9854) - 0.616057217121124267578125) * _9854) + 0.777722418308258056640625) * _9854) - 0.999542415142059326171875) * _9854) + 1.570791721343994140625;\n    if (_9851 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9851 * _9851), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9842, _9847) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9911 = a.z > 0.0;\n    bool _9915 = b.z > 0.0;\n    if (_9911 && _9915)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9911 != _9915)\n        {\n            float3 _9950 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9950.z = 0.0;\n            if (_9911)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9950;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9950;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9950;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9950;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9999 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _10025 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _10051 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _10077 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9999;\n    float3 param_1 = _10025;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _10025;\n    float3 param_7 = _10051;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _10051;\n    float3 param_13 = _10077;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _10077;\n    float3 param_19 = _9999;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _10245 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _10263;\n    for (int k = 0; k < (2 * _10245); k++)\n    {\n        bool _10260 = k >= _10245;\n        if (_10260)\n        {\n            _10263 = k - _10245;\n        }\n        else\n        {\n            _10263 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_10245 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10309 = 2 * _10263;\n            int param_4 = _10309 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10309 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10309 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_10260));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _10357 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10260)\n        {\n            float2 _17478 = sum;\n            _17478.y = _17478.y + _10357;\n            sum = _17478;\n        }\n        else\n        {\n            float2 _17481 = sum;\n            _17481.x = _17481.x + _10357;\n            sum = _17481;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _10381 = fa_light_base(param, _1277);\n    int param_1 = _10381;\n    int param_2 = _10381 + 1;\n    int param_3 = _10381 + 2;\n    int param_4 = _10381 + 4;\n    float4 _10403 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _10381 + 5;\n    float4 _10408 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    int param_6 = _10381 + 6;\n    float4 _10413 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n    float _10414 = _10413.w;\n    float3 _10419 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz - world_pos;\n    bool _10421 = _10414 < 1.5;\n    bool _10428;\n    if (_10421)\n    {\n        _10428 = dot(fast::normalize(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex).xyz), _10419) >= 0.0;\n    }\n    else\n    {\n        _10428 = _10421;\n    }\n    if (_10428)\n    {\n        return float3(0.0);\n    }\n    bool _10437 = (_10414 > 0.5) && _10421;\n    float _10441 = _10437 ? 1.0539000034332275390625 : 1.0;\n    float3 _10444 = _10403.xyz;\n    float _10446 = _10403.w;\n    float3 _10452 = _10408.xyz;\n    float _10454 = _10408.w;\n    float3 up = _10452 * (_10454 * _10441);\n    float _10460;\n    if (_10437)\n    {\n        _10460 = (3.1415927410125732421875 * _10446) * _10446;\n    }\n    else\n    {\n        _10460 = (4.0 * _10446) * _10454;\n    }\n    if (_10414 > 1.5)\n    {\n        float3 _10486 = cross(_10444, -_10419);\n        float3 perp = _10486;\n        float _10490 = dot(_10486, _10486);\n        float3 _10493;\n        if (_10490 > 1.0000000133514319600180897396058e-10)\n        {\n            _10493 = perp * rsqrt(_10490);\n        }\n        else\n        {\n            _10493 = _10452;\n        }\n        perp = _10493;\n        up = _10493 * _10454;\n    }\n    float _10514 = fast::max(_10460, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10524 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10524;\n    float3 param_10 = n;\n    float3 param_11 = _10419;\n    float3 param_12 = _10524;\n    float3 param_13 = n;\n    float3 param_14 = _10444 * (_10446 * _10441);\n    float3 param_15 = _10524;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10555 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10555;\n    float2 param_21 = _10555 + float2(64.0, 0.0);\n    float4 _10565 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _10414;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10577 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10577.x) + (((f0 * _10565.x) + ((float3(f90) - f0) * _10565.y)) * _10577.y)) * fa_light_texel(param_2, fa_shadow_smp, fa_light_tex).xyz) * ((((3.1415927410125732421875 * dot(_10419, _10419)) + _10514) / _10514) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _8206 = 1.0 / alpha;\n    return ((2.0 + _8206) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _8206)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _8241 = fast::max(dot(L.nc, l), 0.0);\n    float _8247 = fast::max(dot(L.nc, h), 0.0);\n    float _8256 = ((_8247 * _8247) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _8256) * _8256)) * (0.5 / fast::max(mix((2.0 * _8241) * L.coat_ndv, _8241 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _8241)) * _8241;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    float _10614;\n    if (bool(L.sheen_on))\n    {\n        _10614 = L.sheen_scale;\n    }\n    else\n    {\n        _10614 = 1.0;\n    }\n    float3 result = base * (L.keep * _10614);\n    float3 _10627 = fast::normalize(l + v);\n    int param = li;\n    float3 _10638 = fa_light_rgb(param, fa_shadow_smp, _1277, fa_light_tex) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10647 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10627), 0.0);\n        float param_3 = _10647;\n        float param_4 = ndv;\n        result += ((L.sheen * _10638) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10647)) * _10647) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10627;\n        float param_8 = fast::max(dot(v, _10627), 0.0);\n        result += (_10638 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _8109 = tdh / at;\n    float _8113 = bdh / ab;\n    float _8125 = ((_8109 * _8109) + (_8113 * _8113)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _8125) * _8125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _8309 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _8313 = fast::max(_8309 * 0.25, 1.0);\n    float _8335 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _8339 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _8335) * powr(sqrt(fast::max(1.0 - (_8335 * _8335), 0.0)), _8309)) * (_8309 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _8339) * powr(sqrt(fast::max(1.0 - (_8339 * _8339), 0.0)), _8313)) * (_8313 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _8386 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _8399 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8465 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8465) * _8465);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _8399;\n        float param_17 = a2;\n        base = diffuse_color + mix((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _8386));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5765 = clamp(p, int2(0), size - int2(1));\n    float4 _5772 = fa_screen_tex.read(uint2(_5765), 0);\n    float _5778 = abs(d - _5772.x);\n    if ((_5772.w > 0.5) && (_5778 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5778;\n        fa_rt_many_px = _5765;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    float4 _5795 = float4(world, 1.0);\n    float2 _5814 = float2(dot(_1277.fa_ct_vpx, _5795), dot(_1277.fa_ct_vpy, _5795)) / float2(fast::max(dot(_1277.fa_ct_vpw, _5795), 9.9999997473787516355514526367188e-05));\n    float _5823;\n    if (_1277.fa_ct_a.y > 0.5)\n    {\n        _5823 = (_5814.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5823 = 0.5 - (_5814.y * 0.5);\n    }\n    int2 _5841 = int2(_1277.fa_ct_a.zw);\n    int2 _5852 = clamp(int2(float2((_5814.x * 0.5) + 0.5, _5823) * _1277.fa_ct_a.zw), int2(0), _5841 - int2(1));\n    float _5861 = dot(_1277.fa_ct_fwd.xyz, world) + _1277.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5852;\n    int2 param_1 = _5841;\n    float param_2 = _5861;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5861)))\n    {\n        int2 param_3 = _5852 + int2(-1, 0);\n        int2 param_4 = _5841;\n        float param_5 = _5861;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_6 = _5852 + int2(1, 0);\n        int2 param_7 = _5841;\n        float param_8 = _5861;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_9 = _5852 + int2(0, -1);\n        int2 param_10 = _5841;\n        float param_11 = _5861;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_12 = _5852 + int2(0, 1);\n        int2 param_13 = _5841;\n        float param_14 = _5861;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_15 = _5852 + int2(-1);\n        int2 param_16 = _5841;\n        float param_17 = _5861;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_18 = _5852 + int2(1, -1);\n        int2 param_19 = _5841;\n        float param_20 = _5861;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_21 = _5852 + int2(-1, 1);\n        int2 param_22 = _5841;\n        float param_23 = _5861;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_24 = _5852 + int2(1);\n        int2 param_25 = _5841;\n        float param_26 = _5861;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5852 + int2(-2, 0);\n        int2 param_28 = _5841;\n        float param_29 = _5861;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_30 = _5852 + int2(2, 0);\n        int2 param_31 = _5841;\n        float param_32 = _5861;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_33 = _5852 + int2(0, -2);\n        int2 param_34 = _5841;\n        float param_35 = _5861;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_36 = _5852 + int2(0, 2);\n        int2 param_37 = _5841;\n        float param_38 = _5861;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_39 = _5852 + int2(-2);\n        int2 param_40 = _5841;\n        float param_41 = _5861;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_42 = _5852 + int2(2, -2);\n        int2 param_43 = _5841;\n        float param_44 = _5861;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_45 = _5852 + int2(-2, 2);\n        int2 param_46 = _5841;\n        float param_47 = _5861;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_48 = _5852 + int2(2);\n        int2 param_49 = _5841;\n        float param_50 = _5861;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_51 = _5852 + int2(-3, 0);\n        int2 param_52 = _5841;\n        float param_53 = _5861;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_54 = _5852 + int2(3, 0);\n        int2 param_55 = _5841;\n        float param_56 = _5861;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_57 = _5852 + int2(0, -3);\n        int2 param_58 = _5841;\n        float param_59 = _5861;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_60 = _5852 + int2(0, 3);\n        int2 param_61 = _5841;\n        float param_62 = _5861;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _6075 = _5841.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _6075, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_6075, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _7374 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _7377 = _7374.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_7377 * _7377, exp2((-9.27999973297119140625) * ndv)) * _7377) + _7374.y)) + _7374.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6809 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6816 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6823 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6829 = dot(bx.xyz, d);\n    float _6833 = dot(by.xyz, d);\n    float _6837 = dot(bz.xyz, d);\n    float _6843;\n    if (_6829 > 9.9999999747524270787835121154785e-07)\n    {\n        _6843 = (1.0 - _6809) / _6829;\n    }\n    else\n    {\n        float _6857;\n        if (_6829 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6857 = ((-1.0) - _6809) / _6829;\n        }\n        else\n        {\n            _6857 = 1000000015047466219876688855040.0;\n        }\n        _6843 = _6857;\n    }\n    float tx = _6843;\n    float _6874;\n    if (_6833 > 9.9999999747524270787835121154785e-07)\n    {\n        _6874 = (1.0 - _6816) / _6833;\n    }\n    else\n    {\n        float _6887;\n        if (_6833 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6887 = ((-1.0) - _6816) / _6833;\n        }\n        else\n        {\n            _6887 = 1000000015047466219876688855040.0;\n        }\n        _6874 = _6887;\n    }\n    float ty = _6874;\n    float _6903;\n    if (_6837 > 9.9999999747524270787835121154785e-07)\n    {\n        _6903 = (1.0 - _6823) / _6837;\n    }\n    else\n    {\n        float _6916;\n        if (_6837 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6916 = ((-1.0) - _6823) / _6837;\n        }\n        else\n        {\n            _6916 = 1000000015047466219876688855040.0;\n        }\n        _6903 = _6916;\n    }\n    float _6928 = tx;\n    float _6931 = (_6928 > 0.0) ? _6928 : 1000000015047466219876688855040.0;\n    tx = _6931;\n    float _6932 = ty;\n    float _6935 = (_6932 > 0.0) ? _6932 : 1000000015047466219876688855040.0;\n    ty = _6935;\n    float _6945 = fast::min(_6931, fast::min(_6935, (_6903 > 0.0) ? _6903 : 1000000015047466219876688855040.0));\n    if (_6945 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6961 = (fa_world_pos + (d * _6945)) - posw.xyz;\n    float3 _6966;\n    if (dot(_6961, _6961) > 1.0000000133514319600180897396058e-10)\n    {\n        _6966 = fast::normalize(_6961);\n    }\n    else\n    {\n        _6966 = d;\n    }\n    return _6966;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6642;\n    if (lv == 0)\n    {\n        _6642 = 0.0;\n    }\n    else\n    {\n        _6642 = res + 2.0;\n    }\n    float _6652;\n    if (lv == 0)\n    {\n        _6652 = 0.0;\n    }\n    else\n    {\n        _6652 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6642, _6652)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6698;\n    if (res > 64.5)\n    {\n        _6698 = 5.0;\n    }\n    else\n    {\n        _6698 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6713 = fast::clamp(rough, 0.0, 1.0) * (_6698 - 1.0);\n    int _6720 = int(fast::min(floor(_6713), _6698 - 2.0));\n    float _6725 = _6713 - float(_6720);\n    float3 param = d;\n    float2 _6729 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6720;\n    float2 param_4 = _6729;\n    float3 _6739 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6725 < 0.00200000009499490261077880859375)\n    {\n        return _6739;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6720 + 1;\n    float2 param_8 = _6729;\n    return mix(_6739, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6725));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6992 = (1.0 - _1277.fa_rpa_tile.w) - _1277.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6996 = _6992 > 0.0005000000237487256526947021484375;\n    bool _7002;\n    if (_6996)\n    {\n        _7002 = _1277.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _7002 = _6996;\n    }\n    if (_7002)\n    {\n        float _7008 = rough * rough;\n        float _7037 = 0.60000002384185791015625 * _7008;\n        outc = mix(mix(_1277.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_1277.fa_env_horizon.xyz, _1277.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _7008)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _7037, 0.0500000007450580596923828125 + _7037, d.y))), ((_1277.fa_env_sky.xyz + _1277.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_7008 * 0.60000002384185791015625)) * _6992;\n    }\n    float4 _7101;\n    float4 _7122;\n    float4 _7136;\n    float4 _7150;\n    float4 _7164;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1277.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6992;\n        bool _7091;\n        if (_6996)\n        {\n            _7091 = _1277.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _7091 = _6996;\n        }\n        bool run = _7091;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7101 = _1277.fa_rpa_tile;\n            }\n            else\n            {\n                _7101 = _1277.fa_rpb_tile;\n            }\n            origin = _7101.xy;\n            res = _7101.z;\n            wgt = _7101.w;\n            run = _7101.w > 0.0;\n            if (t == 1)\n            {\n                _7122 = _1277.fa_rpa_pos;\n            }\n            else\n            {\n                _7122 = _1277.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _7136 = _1277.fa_rpa_bx;\n            }\n            else\n            {\n                _7136 = _1277.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _7150 = _1277.fa_rpa_by;\n            }\n            else\n            {\n                _7150 = _1277.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _7164 = _1277.fa_rpa_bz;\n            }\n            else\n            {\n                _7164 = _1277.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _7122;\n                float4 param_2 = _7136;\n                float4 param_3 = _7150;\n                float4 param_4 = _7164;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7929 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7929, _7929) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7929), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7957;\n            if (L.aniso >= 0.0)\n            {\n                _7957 = L.b;\n            }\n            else\n            {\n                _7957 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7957, v), _7957), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7988 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7988.x) + (float3(L.f90) * _7988.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _8058 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _8058.x) + _8058.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _1277, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14577 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14577 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _1277, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14577);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _1277)\n{\n    return fast::max(floor(_1277.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _1277)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _1277).y;\n    }\n    return float2(_1277.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    int param = k;\n    float2 _8925 = fa_xm_size(param, _1277);\n    int param_1 = k;\n    float2 _8929 = fa_xm_origin(param_1, _1277);\n    float2 _8935 = (uv * _8925) - float2(0.5);\n    float2 _8938 = fract(_8935);\n    float2 _8941 = floor(_8935);\n    float2 param_2 = _8925;\n    float2 param_3 = _8929;\n    float2 param_4 = _8941;\n    float2 param_5 = _8925;\n    float2 param_6 = _8929;\n    float2 param_7 = _8941 + float2(1.0, 0.0);\n    float2 param_8 = _8925;\n    float2 param_9 = _8929;\n    float2 param_10 = _8941 + float2(0.0, 1.0);\n    float2 param_11 = _8925;\n    float2 param_12 = _8929;\n    float2 param_13 = _8941 + float2(1.0);\n    float3 _8983 = float3(_8938.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp), _8983), mix(fa_xm_texel(param_8, param_9, param_10, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_11, param_12, param_13, fa_screen_tex, fa_shadow_smp), _8983), float3(_8938.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    float _9002 = fast::max(_1277.fa_tr_b.w - 1.0, 0.0);\n    float _9006 = fast::clamp(lod, 0.0, _9002);\n    int _9010 = int(floor(_9006));\n    int param = _9010;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, fa_screen_tex, fa_shadow_smp, _1277);\n    float _9020 = float(_9010);\n    float _9021 = _9006 - _9020;\n    bool _9023 = _9021 > 0.001000000047497451305389404296875;\n    bool _9030;\n    if (_9023)\n    {\n        _9030 = _9020 < _9002;\n    }\n    else\n    {\n        _9030 = _9023;\n    }\n    if (_9030)\n    {\n        int param_2 = _9010 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, fa_screen_tex, fa_shadow_smp, _1277), float3(_9021));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, thread float3& fa_world_pos)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _9056 = fa_env_brdf(param, param_1);\n    float3 _9080 = ((float3(1.0) - fast::clamp((f0 * _9056.x) + (float3(f90) * _9056.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _9080;\n    float _9086 = fast::max(s.thickness, 0.0);\n    bool _9091 = _9086 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _9091)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _9086);\n    }\n    bool _9116 = _1277.fa_tr_a.w > 1.5;\n    bool _9122;\n    if (_9116)\n    {\n        _9122 = _1277.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _9122 = _9116;\n    }\n    bool _9129;\n    if (!_9122)\n    {\n        _9129 = _1277.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _9129 = _9122;\n    }\n    if (_9129)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _9144 = float4(fa_world_pos, 1.0);\n    float _9149 = dot(_1277.fa_ct_vpw, _9144);\n    float2 uv0 = float2(0.5);\n    if (_9149 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _9167 = float2(dot(_1277.fa_ct_vpx, _9144), dot(_1277.fa_ct_vpy, _9144)) / float2(_9149);\n        float _9175;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _9175 = (_9167.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9175 = 0.5 - (_9167.y * 0.5);\n        }\n        uv0 = float2((_9167.x * 0.5) + 0.5, _9175);\n    }\n    if (_1277.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _9196 = fa_xm_size(param_2, _1277);\n        float2 _9204 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _9196);\n        if (fa_screen_tex.read(uint2(int2(_9204)), 0).w > 0.5)\n        {\n            int _9224 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9246 = abs(dx) > _9224;\n                    bool _9254;\n                    if (!_9246)\n                    {\n                        _9254 = abs(dy) > _9224;\n                    }\n                    else\n                    {\n                        _9254 = _9246;\n                    }\n                    if (_9254)\n                    {\n                        continue;\n                    }\n                    float4 _9275 = fa_screen_tex.read(uint2(int2(fast::clamp(_9204 + float2(float(dx), float(dy)), float2(0.0), _9196 - float2(1.0)))), 0);\n                    if (_9275.w > 0.5)\n                    {\n                        acc += _9275.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _9080 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_9091)\n    {\n        float4 _9323 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _9086), 1.0);\n        float _9328 = dot(_1277.fa_ct_vpw, _9323);\n        uv = float2(0.5);\n        if (_9328 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _9345 = float2(dot(_1277.fa_ct_vpx, _9323), dot(_1277.fa_ct_vpy, _9323)) / float2(_9328);\n            float _9353;\n            if (_1277.fa_ct_a.y > 0.5)\n            {\n                _9353 = (_9345.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _9353 = 0.5 - (_9345.y * 0.5);\n            }\n            uv = float2((_9345.x * 0.5) + 0.5, _9353);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_1277.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, fa_screen_tex, fa_shadow_smp, _1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _3088)\n{\n    if (_3088.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_3088.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5370 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5373;\n            if (_5370 == 0)\n            {\n                _5373 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5381;\n                if (_5370 == 1)\n                {\n                    _5381 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5389;\n                    if (_5370 == 2)\n                    {\n                        _5389 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5397;\n                        if (_5370 == 3)\n                        {\n                            _5397 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5397 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5370 == 4));\n                        }\n                        _5389 = _5397;\n                    }\n                    _5381 = _5389;\n                }\n                _5373 = _5381;\n            }\n            paint = mix(_5373, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5429 = int(_3088.fa_shadow_cfg.x + 0.5);\n    float _5439 = dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5442 = _5429 > 0;\n    bool _5451;\n    if (_5442)\n    {\n        int param = _5429 - 1;\n        _5451 = _5439 <= fa_shadow_split_at(param, _3088);\n    }\n    else\n    {\n        _5451 = _5442;\n    }\n    if (_5451)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5455 = _5429 > 1;\n        bool _5462;\n        if (_5455)\n        {\n            _5462 = _5439 > _3088.fa_shadow_split.x;\n        }\n        else\n        {\n            _5462 = _5455;\n        }\n        if (_5462)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5466 = _5429 > 2;\n        bool _5473;\n        if (_5466)\n        {\n            _5473 = _5439 > _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            _5473 = _5466;\n        }\n        if (_5473)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5477 = _5429 > 3;\n        bool _5484;\n        if (_5477)\n        {\n            _5484 = _5439 > _3088.fa_shadow_split.z;\n        }\n        else\n        {\n            _5484 = _5477;\n        }\n        if (_5484)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _1277)\n{\n    if (_1277.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14629 = int(fa_pv_info.x + 0.5);\n    float3 _14633;\n    if (_14629 == 0)\n    {\n        _14633 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14640;\n        if (_14629 == 1)\n        {\n            _14640 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14640 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14629 == 2));\n        }\n        _14633 = _14640;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14633 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _800 = int(g0.w);\n    float2 _814 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _817 = int2(_814);\n    int2 _828 = min((_817 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _833 = _814 - float2(_817);\n    int2 _859 = int2((k - ((k / _800) * _800)) * int(g0.x), ((k / _800) * int(g0.y)) + int(g1.w));\n    float4 _890 = float4(_833.x);\n    return mix(mix(fa_screen_tex.read(uint2((_859 + _817)), 0), fa_screen_tex.read(uint2((_859 + int2(_828.x, _817.y))), 0), _890), mix(fa_screen_tex.read(uint2((_859 + int2(_817.x, _828.y))), 0), fa_screen_tex.read(uint2((_859 + _828)), 0), _890), float4(_833.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _936 = fast::clamp(r, 0.0, g1.y);\n    float _941;\n    if (_936 < g1.x)\n    {\n        _941 = _936 / g1.x;\n    }\n    else\n    {\n        _941 = 1.0 + (((g0.z - 1.0) * log(_936 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _966 = g0.z - 1.0;\n    int _968 = int(fast::clamp(floor(_941), 0.0, _966));\n    float _972;\n    if (_968 == 0)\n    {\n        _972 = 0.0;\n    }\n    else\n    {\n        _972 = g1.x * exp((g1.z * float(_968 - 1)) / _966);\n    }\n    float _1010 = fast::clamp((_936 - _972) / fast::max((g1.x * exp((g1.z * float(_968)) / _966)) - _972, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_968 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _968 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _968;\n    float2 param_7 = s;\n    float4 _1036 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _1039 = _1036.w;\n    float _1043 = fast::max(_1039 - lo.w, 0.0);\n    float _1047;\n    if (_1043 > 9.9999997473787516355514526367188e-05)\n    {\n        float _1051 = -_1043;\n        _1047 = (1.0 - exp(_1051 * _1010)) / (1.0 - exp(_1051));\n    }\n    else\n    {\n        _1047 = _1010;\n    }\n    return float4(mix(lo.xyz, _1036.xyz, float3(_1047)), exp(-mix(lo.w, _1039, _1010)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _11170 = int2(frag) & int2(3);\n    int _11173 = _11170.x;\n    int _11176 = _11170.y;\n    int _11177 = _11176 & 1;\n    int _11190 = _11176 >> 1;\n    return (float((4 * ((2 * ((_11173 & 1) ^ _11177)) + _11177)) + ((2 * ((_11173 >> 1) ^ _11190)) + _11190)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _11213 = _1277.fa_retro.z > 0.5;\n    if (_11213)\n    {\n        float3 param = c;\n        float3 _11218 = fa_linear_to_srgb(param);\n        c = _11218;\n    }\n    float _11223 = exp2(_1277.fa_retro.x) - 1.0;\n    float _11228;\n    if (_1277.fa_retro.y > 0.5)\n    {\n        float _11238;\n        if (gl_FragCoord.x >= _1277.fa_stereo_px.x)\n        {\n            _11238 = _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _11238 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_11238, 0.0);\n        _11228 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11228 = 0.5;\n    }\n    c = floor((c * _11223) + float3(_11228)) / float3(_11223);\n    if (_11213)\n    {\n        float3 param_2 = c;\n        float3 _11268 = fa_srgb_to_linear(param_2);\n        c = _11268;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _1277 [[buffer(1)]], constant fa_shadows& _3088 [[buffer(7)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _16591 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _16591 = -_16591;\n    }\n    float2 param = in.fa_uv;\n    float2 _15536 = fa_retro_uv(param, _1277, gl_FragCoord);\n    bool _15543 = _1277.fa_stereo_px.x > 0.0;\n    bool _15551;\n    if (_15543)\n    {\n        _15551 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _15551 = _15543;\n    }\n    float4 _15552;\n    if (_15551)\n    {\n        _15552 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _15552 = _1277.fa_camera_pos;\n    }\n    float3 _15564 = fast::normalize(_15552.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _1277, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _16591, in.fa_world_tangent, _15536, in.fa_vertex_color, _15564, short(gl_FrontFacing) };\n    Surface _15572 = fa_standard_surface(param_2, fa_shadow_smp, _1277, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _16622 = _15572.albedo;\n    float _16623 = _15572.alpha;\n    float3 _16624 = _15572.normal;\n    float _16625 = _15572.metallic;\n    float _16626 = _15572.roughness;\n    float _16627 = _15572.occlusion;\n    float3 _16628 = _15572.emission;\n    float _16629 = _15572.clearcoat;\n    float _16630 = _15572.clearcoat_roughness;\n    float3 _16631 = _15572.sheen_color;\n    float _16632 = _15572.sheen_roughness;\n    float _16633 = _15572.anisotropy;\n    float _16634 = _15572.anisotropy_rotation;\n    float _16635 = _15572.specular;\n    float _16636 = _15572.ior;\n    float3 _16637 = _15572.specular_color;\n    float _16638 = _15572.transmission;\n    float _16639 = _15572.thickness;\n    float3 _16640 = _15572.attenuation_color;\n    float _16641 = _15572.attenuation_distance;\n    float _16642 = _15572.hair;\n    float _16643 = _15572.hair_shift;\n    float _16644 = _15572.hair_secondary_shift;\n    float3 _16645 = _15572.hair_secondary_color;\n    float _16646 = _15572.hair_wrap;\n    float2 _16647 = _15572.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _16591, in.fa_world_tangent, _15536, in.fa_vertex_color, _15564, short(gl_FrontFacing) };\n    Surface param_4 = _15572;\n    surface(param_3, param_4, points);\n    _16622 = param_4.albedo;\n    _16623 = param_4.alpha;\n    _16624 = param_4.normal;\n    _16625 = param_4.metallic;\n    _16626 = param_4.roughness;\n    _16627 = param_4.occlusion;\n    _16628 = param_4.emission;\n    _16629 = param_4.clearcoat;\n    _16630 = param_4.clearcoat_roughness;\n    _16631 = param_4.sheen_color;\n    _16632 = param_4.sheen_roughness;\n    _16633 = param_4.anisotropy;\n    _16634 = param_4.anisotropy_rotation;\n    _16635 = param_4.specular;\n    _16636 = param_4.ior;\n    _16637 = param_4.specular_color;\n    _16638 = param_4.transmission;\n    _16639 = param_4.thickness;\n    _16640 = param_4.attenuation_color;\n    _16641 = param_4.attenuation_distance;\n    _16642 = param_4.hair;\n    _16643 = param_4.hair_shift;\n    _16644 = param_4.hair_secondary_shift;\n    _16645 = param_4.hair_secondary_color;\n    _16646 = param_4.hair_wrap;\n    _16647 = param_4.hair_flow;\n    if (_1277.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _1277, fa_light_tex, fa_smp, fa_emissive_tex);\n        _16622 = param_6.albedo;\n        _16623 = param_6.alpha;\n        _16624 = param_6.normal;\n        _16625 = param_6.metallic;\n        _16626 = param_6.roughness;\n        _16627 = param_6.occlusion;\n        _16628 = param_6.emission;\n        _16629 = param_6.clearcoat;\n        _16630 = param_6.clearcoat_roughness;\n        _16631 = param_6.sheen_color;\n        _16632 = param_6.sheen_roughness;\n        _16633 = param_6.anisotropy;\n        _16634 = param_6.anisotropy_rotation;\n        _16635 = param_6.specular;\n        _16636 = param_6.ior;\n        _16637 = param_6.specular_color;\n        _16638 = param_6.transmission;\n        _16639 = param_6.thickness;\n        _16640 = param_6.attenuation_color;\n        _16641 = param_6.attenuation_distance;\n        _16642 = param_6.hair;\n        _16643 = param_6.hair_shift;\n        _16644 = param_6.hair_secondary_shift;\n        _16645 = param_6.hair_secondary_color;\n        _16646 = param_6.hair_wrap;\n        _16647 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _16591;\n    float3 param_9 = _16622;\n    float3 param_10 = _16624;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _16622 = param_9;\n    _16624 = param_10;\n    if (_1277.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647 };\n        float3 param_12 = _16591;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _1277, fa_light_tex, in.fa_world_pos);\n        _16622 = param_11.albedo;\n        _16623 = param_11.alpha;\n        _16624 = param_11.normal;\n        _16625 = param_11.metallic;\n        _16626 = param_11.roughness;\n        _16627 = param_11.occlusion;\n        _16628 = param_11.emission;\n        _16629 = param_11.clearcoat;\n        _16630 = param_11.clearcoat_roughness;\n        _16631 = param_11.sheen_color;\n        _16632 = param_11.sheen_roughness;\n        _16633 = param_11.anisotropy;\n        _16634 = param_11.anisotropy_rotation;\n        _16635 = param_11.specular;\n        _16636 = param_11.ior;\n        _16637 = param_11.specular_color;\n        _16638 = param_11.transmission;\n        _16639 = param_11.thickness;\n        _16640 = param_11.attenuation_color;\n        _16641 = param_11.attenuation_distance;\n        _16642 = param_11.hair;\n        _16643 = param_11.hair_shift;\n        _16644 = param_11.hair_secondary_shift;\n        _16645 = param_11.hair_secondary_color;\n        _16646 = param_11.hair_wrap;\n        _16647 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_1277.fa_emissive.w > 0.5)\n    {\n        result = _16622;\n    }\n    else\n    {\n        float3 _15636 = fast::normalize(_16624);\n        bool _15642 = _1277.fa_pv.y > 0.5;\n        bool _15648;\n        if (_15642)\n        {\n            _15648 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15648 = _15642;\n        }\n        if (_15648)\n        {\n            float3 param_13 = _15636;\n            float3 param_14 = _15564;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _15659 = fast::clamp(_16625, 0.0, 1.0);\n        float _15663 = fast::clamp(_16626, 0.0500000007450580596923828125, 1.0);\n        float _15667 = _15663 * _15663;\n        float _15671 = _15667 * _15667;\n        float _15676 = fast::max(dot(_15636, _15564), 9.9999997473787516355514526367188e-05);\n        float _15682 = 1.0 - _15659;\n        float _15683 = fast::clamp(_16638, 0.0, 1.0) * _15682;\n        float3 _15692 = (_16622 * _15682) * (1.0 - _15683);\n        float3 _15699 = mix(float3(0.039999999105930328369140625), _16622, float3(_15659));\n        float3 f0 = _15699;\n        SurfaceInput param_15 = SurfaceInput{ in.fa_world_pos, _16591, in.fa_world_tangent, _15536, in.fa_vertex_color, _15564, short(gl_FrontFacing) };\n        Surface param_16 = Surface{ _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647 };\n        float3 param_17 = _15636;\n        float3 param_18 = _15564;\n        float param_19 = _15659;\n        float param_20 = _15663;\n        float3 param_21 = _15699;\n        FaLayers _15715 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15636;\n        float3 lit = (fa_indirect_diffuse(param_22, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _15692) * _16627;\n        if (_15715.on)\n        {\n            lit *= _15715.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_1277.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15813;\n        float _15884;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15756 = fa_cl_light(param_23, fa_shadow_smp, _1277, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n            int param_24 = _15756;\n            if (fa_baked_keep(param_24, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _15770 = (_1277.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15777;\n            if (_15770)\n            {\n                int param_25 = _15756;\n                _15777 = !fa_light_looped(param_25, fa_shadow_smp, _1277, fa_light_tex);\n            }\n            else\n            {\n                _15777 = _15770;\n            }\n            if (_15777)\n            {\n                continue;\n            }\n            float3 sgn = _16591;\n            bool _15786 = _1277.fa_leaf_a.x > 0.0;\n            bool _15793;\n            if (_15786)\n            {\n                int param_26 = _15756;\n                _15793 = fa_light_type(param_26, fa_shadow_smp, _1277, fa_light_tex) < 2.5;\n            }\n            else\n            {\n                _15793 = _15786;\n            }\n            if (_15793)\n            {\n                int param_27 = _15756;\n                float3 param_28 = in.fa_world_pos;\n                float3 param_29 = _16591;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29, fa_shadow_smp, _1277, fa_light_tex);\n            }\n            bool _15812;\n            if (_15715.on)\n            {\n                _15812 = _15715.coat > 0.0;\n            }\n            else\n            {\n                _15812 = _15715.on;\n            }\n            if (_15812)\n            {\n                _15813 = _15715.nc;\n            }\n            else\n            {\n                _15813 = _15636;\n            }\n            bool _15833;\n            if (!_15786)\n            {\n                _15833 = _15715.on && _15715.hair_on;\n            }\n            else\n            {\n                _15833 = _15786;\n            }\n            int param_30 = _15756;\n            float3 param_31 = in.fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15636;\n            float3 param_34 = _15813;\n            bool param_35 = _15833;\n            LightSample _15848 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _3088, fa_shadow_tex, in.fa_world_pos, in.fa_lm);\n            float _15855 = dot(_15636, _15848.direction);\n            float _15856 = fast::max(_15855, 0.0);\n            float _15862 = _15848.attenuation * _15848.shadow;\n            float3 _15867 = fast::normalize(_15848.direction + _15564);\n            float _15872 = fast::max(dot(_15636, _15867), 0.0);\n            float _15877 = fast::max(dot(_15564, _15867), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15715.on)\n                {\n                    _15884 = _15715.f90;\n                }\n                else\n                {\n                    _15884 = 1.0;\n                }\n                int param_36 = _15756;\n                float3 param_37 = in.fa_world_pos;\n                float3 param_38 = _15636;\n                float3 param_39 = _15564;\n                float3 param_40 = _15692;\n                float3 param_41 = f0;\n                float param_42 = _15884;\n                float param_43 = _15663;\n                float param_44 = _15676;\n                float param_45 = _15862;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp);\n                if (_15715.on)\n                {\n                    FaLayers param_46 = _15715;\n                    float3 param_47 = area;\n                    int param_48 = _15756;\n                    float3 param_49 = _15636;\n                    float3 param_50 = _15564;\n                    float3 param_51 = _15848.direction;\n                    float param_52 = _15676;\n                    float param_53 = _15862;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, fa_shadow_smp, _1277, fa_light_tex);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15715.on)\n                {\n                    FaLayers param_54 = _15715;\n                    float3 param_55 = _15692;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15636;\n                    float3 param_58 = _15564;\n                    float3 param_59 = _15848.direction;\n                    float3 param_60 = _15867;\n                    float param_61 = _15856;\n                    float param_62 = _15676;\n                    float param_63 = _15872;\n                    float param_64 = _15877;\n                    float param_65 = _15667;\n                    float param_66 = _15671;\n                    int param_67 = _15756;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint) * _15862));\n                }\n                else\n                {\n                    float _15988 = ((_15872 * _15872) * (_15671 - 1.0)) + 1.0;\n                    int param_68 = _15756;\n                    lit += (((_15692 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _15877, 5.0))) * (((_15671 / ((3.1415927410125732421875 * _15988) * _15988)) * (0.5 / fast::max(mix((2.0 * _15856) * _15676, _15856 + _15676, _15667), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15856))) * (fa_light_rgb(param_68, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint)) * (_15856 * _15862));\n                }\n            }\n            if (_15786 && (!fa_light_is_area))\n            {\n                float _16056 = fast::clamp(-_15855, 0.0, 1.0);\n                if (_16056 > 0.0)\n                {\n                    int param_69 = _15756;\n                    lit += (((_15692 * _1277.fa_leaf_b.xyz) * (fa_light_rgb(param_69, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint)) * (((_15862 * _16056) * powr(fast::clamp(dot(_15564, -_15848.direction), 9.9999997473787516355514526367188e-05, 1.0), _1277.fa_leaf_a.y)) * _1277.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_1277.fa_gi_px.z > 0.5)\n        {\n            float3 param_70 = in.fa_world_pos;\n            float3 param_71 = _15692;\n            float3 param_72 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _16107 = fa_rt_many(param_70, param_71, param_72, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp, _1277);\n            lit += _16107;\n        }\n        FaLayers param_73 = _15715;\n        float3 param_74 = _15636;\n        float3 param_75 = _15564;\n        float3 param_76 = f0;\n        float param_77 = _15663;\n        float param_78 = _16627;\n        float3 param_79 = _15636;\n        float param_80 = _15663;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78, _1277, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_79, param_80, fa_pv_light, fa_pv_cover, _1277, fa_env_smp, fa_probe_atlas));\n        if (_15683 > 0.0)\n        {\n            float _16139;\n            if (_15715.on)\n            {\n                _16139 = _15715.f90;\n            }\n            else\n            {\n                _16139 = 1.0;\n            }\n            float _16147;\n            if (_15715.on)\n            {\n                _16147 = _15715.base_scale;\n            }\n            else\n            {\n                _16147 = 1.0;\n            }\n            Surface param_81 = Surface{ _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647 };\n            float3 param_82 = _15636;\n            float3 param_83 = _15564;\n            float param_84 = _15663;\n            float3 param_85 = f0;\n            float param_86 = _16139;\n            float param_87 = _16147;\n            float param_88 = _15683;\n            float param_89 = fa_tr_blend;\n            float3 _16171 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, fa_screen_tex, fa_shadow_smp, _1277, in.fa_world_pos);\n            fa_tr_blend = param_89;\n            lit += _16171;\n            fa_fog_behind += _16171;\n            fa_fog_behind_k = _15683 * dot(fast::clamp(_16622, float3(0.0), float3(1.0)), float3(0.3333333432674407958984375));\n        }\n        result = lit;\n    }\n    float3 _16188 = result;\n    float3 _16189 = _16188 + _16628;\n    result = _16189;\n    float3 param_90 = _16189;\n    float3 param_91 = in.fa_world_pos;\n    float3 _16195 = fa_shadow_debug(param_90, param_91, fa_vsm_level, fa_vsm_fresh, _3088);\n    result = _16195;\n    float3 param_92 = _16195;\n    result = fa_pv_debug(param_92, fa_pv_cover, fa_pv_info, _1277);\n    bool _16201 = _1277.fa_fog.w > 0.0;\n    bool _16208;\n    if (!_16201)\n    {\n        _16208 = _1277.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _16208 = _16201;\n    }\n    if (_16208)\n    {\n        bool _16224;\n        if (_15543)\n        {\n            _16224 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _16224 = _15543;\n        }\n        float4 _16225;\n        if (_16224)\n        {\n            _16225 = _1277.fa_camera_pos_r;\n        }\n        else\n        {\n            _16225 = _1277.fa_camera_pos;\n        }\n        float3 _16235 = in.fa_world_pos - _16225.xyz;\n        float _16241 = dot(_16235, _1277.fa_fog_c.xyz);\n        bool _16245 = _1277.fa_fog_c.w > 0.5;\n        float _16246;\n        if (_16245)\n        {\n            _16246 = _16241;\n        }\n        else\n        {\n            _16246 = length(_16235);\n        }\n        float _16258 = _16246 - _1277.fa_fog_b.x;\n        if (_16258 > 0.0)\n        {\n            float _16267 = _1277.fa_fog.w * _16258;\n            float tau = _16267 * _16267;\n            if (_1277.fa_fog_b.y > 0.0)\n            {\n                float _16283;\n                if (_16245)\n                {\n                    _16283 = in.fa_world_pos.y - (_1277.fa_fog_c.y * _16241);\n                }\n                else\n                {\n                    bool _16303;\n                    if (_15543)\n                    {\n                        _16303 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _16303 = _15543;\n                    }\n                    float4 _16304;\n                    if (_16303)\n                    {\n                        _16304 = _1277.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _16304 = _1277.fa_camera_pos;\n                    }\n                    _16283 = _16304.y;\n                }\n                float _16323 = mix(_16283, in.fa_world_pos.y, fast::clamp(_1277.fa_fog_b.x / _16246, 0.0, 1.0));\n                float _16327 = in.fa_world_pos.y - _16323;\n                float _16332 = _16323 - _1277.fa_fog_b.z;\n                float _16337 = in.fa_world_pos.y - _1277.fa_fog_b.z;\n                bool _16340 = _16332 <= 0.0;\n                bool _16341 = !_16340;\n                bool _16347;\n                if (_16341)\n                {\n                    _16347 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16347 = _16340;\n                }\n                float _16348;\n                if (_16347)\n                {\n                    _16348 = _1277.fa_fog_b.y;\n                }\n                else\n                {\n                    _16348 = _1277.fa_fog_b.y * exp(-fast::min(_1277.fa_fog_b.w * _16332, 80.0));\n                }\n                bool _16375;\n                if (_16341)\n                {\n                    _16375 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16375 = _16340;\n                }\n                float _16376;\n                if (_16375)\n                {\n                    _16376 = _1277.fa_fog_b.y * _16332;\n                }\n                else\n                {\n                    _16376 = (_1277.fa_fog_b.y * (1.0 - exp(-fast::min(_1277.fa_fog_b.w * _16332, 80.0)))) / _1277.fa_fog_b.w;\n                }\n                bool _16401 = _16337 <= 0.0;\n                bool _16408;\n                if (!_16401)\n                {\n                    _16408 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16408 = _16401;\n                }\n                float _16409;\n                if (_16408)\n                {\n                    _16409 = _1277.fa_fog_b.y * _16337;\n                }\n                else\n                {\n                    _16409 = (_1277.fa_fog_b.y * (1.0 - exp(-fast::min(_1277.fa_fog_b.w * _16337, 80.0)))) / _1277.fa_fog_b.w;\n                }\n                float _16436;\n                if (abs(_16327) < 0.001000000047497451305389404296875)\n                {\n                    _16436 = _16348;\n                }\n                else\n                {\n                    _16436 = (_16409 - _16376) / _16327;\n                }\n                tau += (_16258 * fast::max(_16436, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_1277.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_16246 - _1277.fa_retro_b.x) / fast::max(_1277.fa_retro_b.y - _1277.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _1277.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16489 = 1.0 - fa_tr_blend;\n        result /= float3(_16489);\n        _16623 *= _16489;\n    }\n    if (_1277.fa_fg0.x > 0.0)\n    {\n        bool _16530;\n        if (_15543)\n        {\n            _16530 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _16530 = _15543;\n        }\n        float4 _16531;\n        if (_16530)\n        {\n            _16531 = _1277.fa_camera_pos_r;\n        }\n        else\n        {\n            _16531 = _1277.fa_camera_pos;\n        }\n        float4 param_93 = _1277.fa_fg0;\n        float4 param_94 = _1277.fa_fg1;\n        float2 param_95 = (gl_FragCoord.xy - _1277.fa_fg_rect.xy) * _1277.fa_fg_rect.zw;\n        float param_96 = length(in.fa_world_pos - _16531.xyz);\n        float4 _16551 = fa_fog_read(param_93, param_94, param_95, param_96, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _16551.w) + (_16551.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_1277.fa_retro.x > 0.0)\n    {\n        float3 param_97 = result;\n        float3 _16574 = fa_retro_depth(param_97, _1277, gl_FragCoord);\n        result = _16574;\n    }\n    out.fa_frag_color = float4(result, _16623);\n    return out;\n}\n\n",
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
            "inst_name": "_373",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _415;\n    if (h <= (-3))\n    {\n        _415 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _415 = h;\n    }\n    return _415;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _429)\n{\n    int param = int(_429.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _429, thread uint& gl_VertexIndex)\n{\n    int _438 = fa_morph_header(fa_anim_header, _429);\n    if (_438 < 0)\n    {\n        return;\n    }\n    int param = _438;\n    float4 _447 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _453 = min(int(_447.x), 64);\n    int _457 = int(_447.y);\n    int _462 = max(int(_447.z), 1);\n    int _466 = int(_447.w);\n    int _469 = _466 & 1;\n    int _470 = 1 + _469;\n    int _474 = _470 + ((_466 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _457)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _513;\n    for (int i = 0; i < _453; i++)\n    {\n        int param_1 = (_438 + 1) + (i >> 1);\n        float4 _508 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _513 = _508.xy;\n        }\n        else\n        {\n            _513 = _508.zw;\n        }\n        int _531 = ((int(_513.x) * _457) + int(gl_VertexIndex)) * _474;\n        int param_2 = _531;\n        int param_3 = _462;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _513.y);\n        if (shading)\n        {\n            if (_469 != 0)\n            {\n                int param_4 = _531 + 1;\n                int param_5 = _462;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _513.y);\n            }\n            if ((_466 & 2) != 0)\n            {\n                int param_6 = _531 + _470;\n                int param_7 = _462;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _513.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _590 = tangent;\n    float3 _592 = _590.xyz + dt;\n    tangent.x = _592.x;\n    tangent.y = _592.y;\n    tangent.z = _592.z;\n    bool _606;\n    if (shading)\n    {\n        _606 = int(_429.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _606 = shading;\n    }\n    if (_606)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_466 & 2) != 0)\n        {\n            float4 _622 = tangent;\n            float4 _624 = tangent;\n            float4 _629 = tangent;\n            float3 _631 = _629.xyz * rsqrt(fast::max(dot(_622.xyz, _624.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _631.x;\n            tangent.y = _631.y;\n            tangent.z = _631.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _429, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _429, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97)\n{\n    float3 _296 = cross(model[1].xyz, model[2].xyz);\n    float _299 = (dot(model[0].xyz, _296) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_296 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _299, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _299), texcoord0 * _97.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _203 = _97.fa_stereo.x > 0.5;\n    int _204;\n    if (_203)\n    {\n        _204 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _204 = int(gl_InstanceIndex);\n    }\n    bool _217 = fa_vs_points.data[_204].pos.w < 0.5;\n    bool _241;\n    if (!_217)\n    {\n        int _229;\n        if (_203)\n        {\n            _229 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _229 = int(gl_InstanceIndex);\n        }\n        _241 = ((device float*)&fa_vs_extra.data[_229].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _241 = _217;\n    }\n    if (_241)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_204].pos.xyz;\n    int _258;\n    if (_203)\n    {\n        _258 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _258 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_258].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex)\n{\n    bool _105 = _97.fa_stereo.x > 0.5;\n    bool _115;\n    if (_105)\n    {\n        _115 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97.fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97.fa_view_proj;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _97)\n{\n    bool _134 = _97.fa_retro.x > 0.0;\n    bool _142;\n    if (_134)\n    {\n        _142 = p.w > 0.0;\n    }\n    else\n    {\n        _142 = _134;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_97.fa_retro.x * _97.fa_retro.y, _97.fa_retro.x) * 0.5;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / float2(_159)) * _155) + float2(0.5)) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _97)\n{\n    float2 _183;\n    if (_97.fa_retro.z > 0.5)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _663 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _97);\n    float2 _807 = _663.uv;\n    VertexData param_6 = _663;\n    vertex0(param_6, _97, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _807 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _692 = fa_view_proj_eye(_97, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _692;\n    float4 param_7 = _692;\n    float4 _695 = fa_retro_snap(param_7, _97);\n    clip = _695;\n    float2 param_8 = _807;\n    float4 param_9 = _695;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _97);\n    float inside = 1.0;\n    if (_97.fa_stereo.x > 0.5)\n    {\n        float _714 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _838 = clip;\n        inside = _838.w + (_714 * _838.x);\n        _838.x = (0.5 * _838.x) + ((0.5 * _714) * _838.w);\n        clip = _838;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _97 [[buffer(0)]], constant fa_skin& _429 [[buffer(3)]], constant fa_inst_base& _768 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(_429.fa_skin_info.w);\n    fa_inst_begin(fa_inst_tint);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _429, gl_VertexIndex);\n    float4x4 param_3 = _768.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _97, gl_InstanceIndex, fa_vs_points, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_93",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_403",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_713",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _382 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _382) & 65535u);\n    return float((weights[i >> 1] >> _382) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _416)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_416.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _429 = int(_416.fa_skin_layout.x);\n    if (_429 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _446 = as_type<float>(weights[i]);\n            int _459 = base + ((int(joints[i]) + ((_446 < 0.0) ? 256 : 0)) * 3);\n            float _462 = abs(_446);\n            int param = _459;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _462);\n            int param_1 = _459 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _462);\n            int param_2 = _459 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _462);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _429)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _514 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_514 == 0.0)\n            {\n                break;\n            }\n            int _525 = base + (param_6 * 3);\n            total += _514;\n            int param_7 = _525;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _514);\n            int param_8 = _525 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _514);\n            int param_9 = _525 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _514);\n        }\n        if ((_429 < 8) && (total > 0.0))\n        {\n            float4 _563 = float4(total);\n            r0 /= _563;\n            r1 /= _563;\n            r2 /= _563;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _285 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _285, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _285), texcoord0 * _84.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _189 = _84.fa_stereo.x > 0.5;\n    int _190;\n    if (_189)\n    {\n        _190 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _190 = int(gl_InstanceIndex);\n    }\n    bool _203 = fa_vs_points.data[_190].pos.w < 0.5;\n    bool _227;\n    if (!_203)\n    {\n        int _215;\n        if (_189)\n        {\n            _215 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _215 = int(gl_InstanceIndex);\n        }\n        _227 = ((device float*)&fa_vs_extra.data[_215].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _227 = _203;\n    }\n    if (_227)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_190].pos.xyz;\n    int _244;\n    if (_189)\n    {\n        _244 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _244 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_244].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex)\n{\n    bool _91 = _84.fa_stereo.x > 0.5;\n    bool _101;\n    if (_91)\n    {\n        _101 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84.fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84.fa_view_proj;\n    }\n    return _103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _84)\n{\n    bool _120 = _84.fa_retro.x > 0.0;\n    bool _128;\n    if (_120)\n    {\n        _128 = p.w > 0.0;\n    }\n    else\n    {\n        _128 = _120;\n    }\n    if (_128)\n    {\n        float2 _141 = float2(_84.fa_retro.x * _84.fa_retro.y, _84.fa_retro.x) * 0.5;\n        float4 _142 = p;\n        float _145 = p.w;\n        float _156 = p.w;\n        float2 _157 = (floor(((_142.xy / float2(_145)) * _141) + float2(0.5)) / _141) * _156;\n        p.x = _157.x;\n        p.y = _157.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _84)\n{\n    float2 _169;\n    if (_84.fa_retro.z > 0.5)\n    {\n        _169 = uv * p.w;\n    }\n    else\n    {\n        _169 = uv;\n    }\n    return _169;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _637 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _84);\n    float2 _776 = _637.uv;\n    VertexData param_6 = _637;\n    vertex0(param_6, _84, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _776 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _666 = fa_view_proj_eye(_84, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _666;\n    float4 param_7 = _666;\n    float4 _669 = fa_retro_snap(param_7, _84);\n    clip = _669;\n    float2 param_8 = _776;\n    float4 param_9 = _669;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _84);\n    float inside = 1.0;\n    if (_84.fa_stereo.x > 0.5)\n    {\n        float _688 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _811 = clip;\n        inside = _811.w + (_688 * _811.x);\n        _811.x = (0.5 * _811.x) + ((0.5 * _688) * _811.w);\n        clip = _811;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _84 [[buffer(0)]], constant fa_skin& _416 [[buffer(3)]], constant fa_inst_base& _718 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(_416.fa_skin_info.w);\n    float4x4 _732 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _416);\n    float4x4 param_3 = _718.fa_base_model * _732;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _84, gl_InstanceIndex, fa_vs_points, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_389",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_662",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _678;\n    if (h <= (-3))\n    {\n        _678 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _678 = h;\n    }\n    return _678;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _445)\n{\n    int param = int(_445.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _445, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _698 = fa_morph_header(fa_anim_header, _445);\n    if (_698 < 0)\n    {\n        return;\n    }\n    int param = _698;\n    float4 _707 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _713 = min(int(_707.x), 64);\n    int _717 = int(_707.y);\n    int _722 = max(int(_707.z), 1);\n    int _726 = int(_707.w);\n    int _729 = _726 & 1;\n    int _730 = 1 + _729;\n    int _734 = _730 + ((_726 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _717)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _773;\n    for (int i = 0; i < _713; i++)\n    {\n        int param_1 = (_698 + 1) + (i >> 1);\n        float4 _768 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _773 = _768.xy;\n        }\n        else\n        {\n            _773 = _768.zw;\n        }\n        int _791 = ((int(_773.x) * _717) + int(gl_VertexIndex)) * _734;\n        int param_2 = _791;\n        int param_3 = _722;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _773.y);\n        if (shading)\n        {\n            if (_729 != 0)\n            {\n                int param_4 = _791 + 1;\n                int param_5 = _722;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _773.y);\n            }\n            if ((_726 & 2) != 0)\n            {\n                int param_6 = _791 + _730;\n                int param_7 = _722;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _773.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _850 = tangent;\n    float3 _852 = _850.xyz + dt;\n    tangent.x = _852.x;\n    tangent.y = _852.y;\n    tangent.z = _852.z;\n    bool _866;\n    if (shading)\n    {\n        _866 = int(_445.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _866 = shading;\n    }\n    if (_866)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_726 & 2) != 0)\n        {\n            float4 _882 = tangent;\n            float4 _884 = tangent;\n            float4 _889 = tangent;\n            float3 _891 = _889.xyz * rsqrt(fast::max(dot(_882.xyz, _884.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _891.x;\n            tangent.y = _891.y;\n            tangent.z = _891.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _445, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _445, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _411 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _411) & 65535u);\n    return float((weights[i >> 1] >> _411) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _445)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_445.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _458 = int(_445.fa_skin_layout.x);\n    if (_458 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _475 = as_type<float>(weights[i]);\n            int _488 = base + ((int(joints[i]) + ((_475 < 0.0) ? 256 : 0)) * 3);\n            float _491 = abs(_475);\n            int param = _488;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _491);\n            int param_1 = _488 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _491);\n            int param_2 = _488 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _491);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _458)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _543 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_543 == 0.0)\n            {\n                break;\n            }\n            int _554 = base + (param_6 * 3);\n            total += _543;\n            int param_7 = _554;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _543);\n            int param_8 = _554 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _543);\n            int param_9 = _554 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _543);\n        }\n        if ((_458 < 8) && (total > 0.0))\n        {\n            float4 _592 = float4(total);\n            r0 /= _592;\n            r1 /= _592;\n            r2 /= _592;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _311 = cross(model[1].xyz, model[2].xyz);\n    float _314 = (dot(model[0].xyz, _311) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_311 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _314, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _314), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _218 = _113.fa_stereo.x > 0.5;\n    int _219;\n    if (_218)\n    {\n        _219 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _219 = int(gl_InstanceIndex);\n    }\n    bool _232 = fa_vs_points.data[_219].pos.w < 0.5;\n    bool _256;\n    if (!_232)\n    {\n        int _244;\n        if (_218)\n        {\n            _244 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _244 = int(gl_InstanceIndex);\n        }\n        _256 = ((device float*)&fa_vs_extra.data[_244].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _256 = _232;\n    }\n    if (_256)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_219].pos.xyz;\n    int _273;\n    if (_218)\n    {\n        _273 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _273 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_273].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _149 = _113.fa_retro.x > 0.0;\n    bool _157;\n    if (_149)\n    {\n        _157 = p.w > 0.0;\n    }\n    else\n    {\n        _157 = _149;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / float2(_174)) * _170) + float2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _198;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _923 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float2 _1080 = _923.uv;\n    VertexData param_6 = _923;\n    vertex0(param_6, _113, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _1080 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _952 = fa_view_proj_eye(_113, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _952;\n    float4 param_7 = _952;\n    float4 _955 = fa_retro_snap(param_7, _113);\n    clip = _955;\n    float2 param_8 = _1080;\n    float4 param_9 = _955;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _113);\n    float inside = 1.0;\n    if (_113.fa_stereo.x > 0.5)\n    {\n        float _974 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1123 = clip;\n        inside = _1123.w + (_974 * _1123.x);\n        _1123.x = (0.5 * _1123.x) + ((0.5 * _974) * _1123.w);\n        clip = _1123;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_skin& _445 [[buffer(3)]], constant fa_inst_base& _1028 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1003 = int(_445.fa_skin_info.w);\n    fa_anim_header = _1003;\n    fa_inst_begin(fa_inst_tint);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _445, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1003;\n    float4x4 _1042 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _445);\n    float4x4 param_6 = _1028.fa_base_model * _1042;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _113, gl_InstanceIndex, fa_vs_points, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_109",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_419",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_973",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _72)\n{\n    return _72.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _72)\n{\n    float3 _277 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _277) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_277 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _72.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _184 = _72.fa_stereo.x > 0.5;\n    int _186;\n    if (_184)\n    {\n        _186 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _186 = int(gl_InstanceIndex);\n    }\n    bool _198 = fa_vs_points.data[_186].pos.w < 0.5;\n    bool _222;\n    if (!_198)\n    {\n        int _210;\n        if (_184)\n        {\n            _210 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _210 = int(gl_InstanceIndex);\n        }\n        _222 = ((device float*)&fa_vs_extra.data[_210].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _222 = _198;\n    }\n    if (_222)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_186].pos.xyz;\n    int _239;\n    if (_184)\n    {\n        _239 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _239 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_239].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex)\n{\n    bool _81 = _72.fa_stereo.x > 0.5;\n    bool _91;\n    if (_81)\n    {\n        _91 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72.fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72.fa_view_proj;\n    }\n    return _93;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _72)\n{\n    bool _109 = _72.fa_retro.x > 0.0;\n    bool _117;\n    if (_109)\n    {\n        _117 = p.w > 0.0;\n    }\n    else\n    {\n        _117 = _109;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72.fa_retro.x * _72.fa_retro.y, _72.fa_retro.x) * 0.5;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / float2(_134)) * _130) + float2(0.5)) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _72)\n{\n    float2 _158;\n    if (_72.fa_retro.z > 0.5)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _355, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _359;\n    if (has_prev)\n    {\n        _359 = _355.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _359 = has_prev;\n    }\n    fa_vtime = fa_time_now(_72);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _374 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _72);\n    float3 _576 = _374.world_pos;\n    float2 _579 = _374.uv;\n    VertexData param_6 = _374;\n    vertex0(param_6, _72, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _576 = param_6.world_pos;\n    _579 = param_6.uv;\n    float4 _388 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _406 = fa_view_proj_eye(_72, gl_InstanceIndex) * _388;\n    float4 clip = _406;\n    float4 param_7 = _406;\n    float4 _412 = fa_retro_snap(param_7, _72);\n    clip = _412;\n    float2 param_8 = _579;\n    float4 param_9 = _412;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _72);\n    fa_pre_depth = -(_72.fa_light_vp * float4(_576, 1.0)).z;\n    fa_pre_r0 = float3(_72.fa_light_vp[0].x, _72.fa_light_vp[1].x, _72.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_72.fa_light_vp[0].y, _72.fa_light_vp[1].y, _72.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_72.fa_light_vp[0].z, _72.fa_light_vp[1].z, _72.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_359)\n    {\n        fa_vtime.x = _355.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _72);\n        vertex0(param_16, _72, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n        fa_vel_cur = float3((_355.fa_vel_vp * _388).xyw);\n        fa_vel_prev = float3((_355.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _72 [[buffer(0)]], constant fa_vel_params& _355 [[buffer(2)]], constant fa_inst_base& _534 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _534.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _72, gl_InstanceIndex, fa_vs_points, fa_vs_extra, _355, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _672, thread float4& gl_FragCoord)\n{\n    float2 _677;\n    if (_672.fa_retro_b.z > 0.5)\n    {\n        _677 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _677 = uv;\n    }\n    return _677;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _219;\n    if (info.x < 0.0)\n    {\n        _219 = (-1.0) - info.x;\n    }\n    else\n    {\n        _219 = info.x;\n    }\n    int _231 = int(_219);\n    int param = _231 + (level0 >> 1);\n    float4 _238 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _243;\n    if ((level0 & 1) == 0)\n    {\n        _243 = _238.xy;\n    }\n    else\n    {\n        _243 = _238.zw;\n    }\n    float2 _262 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _265 = fract(uv);\n    float2 _280 = fast::min(floor((_265 * _262) * float2(0.0078125)), ceil(_262 * float2(0.0078125)) - float2(1.0));\n    int _296 = (int(_243.x) + (int(_280.y) * int(_243.y))) + int(_280.x);\n    int param_1 = (_231 + 8) + (_296 >> 2);\n    float4 _305 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _309 = _296 & 3;\n    float _313;\n    if (_309 == 0)\n    {\n        _313 = _305.x;\n    }\n    else\n    {\n        float _321;\n        if (_309 == 1)\n        {\n            _321 = _305.y;\n        }\n        else\n        {\n            float _329;\n            if (_309 == 2)\n            {\n                _329 = _305.z;\n            }\n            else\n            {\n                _329 = _305.w;\n            }\n            _321 = _329;\n        }\n        _313 = _321;\n    }\n    float _343 = fast::max(_313 - 1.0, 0.0);\n    float _348 = floor(_343 * 0.000244140625);\n    float _353 = _343 - (_348 * 4096.0);\n    float _358 = floor(_353 * 0.015625);\n    float2 _374 = fast::max(floor(info.yz * exp2(-_348)), float2(1.0));\n    return float4((((float2(_353 - (_358 * 64.0), _358) * 136.0) + float2(4.0)) + fast::clamp((_265 * _374) - (fast::min(floor(_280 * exp2(float(level0) - _348)), ceil(_374 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _374 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _431 = dx * info.yz;\n    float2 _436 = dy * info.yz;\n    float _440 = dot(_431, _431);\n    float _444 = dot(_436, _436);\n    float _466 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _477 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_440, _444), fast::max(_440, _444) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _466);\n    float _480 = floor(_477);\n    weight = _477 - _480;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_480);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_480 + 1.0, _466));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _507 = dx * tap.zw;\n    float2 _512 = dy * tap.zw;\n    float _520 = fast::max(length(_507), length(_512)) * side;\n    float _524;\n    if (_520 > 4.0)\n    {\n        _524 = 4.0 / _520;\n    }\n    else\n    {\n        _524 = 1.0;\n    }\n    return float4(_507 * _524, _512 * _524);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _566 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _572 = fast::min(_566, float2(128.0) - _566);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_572.x, _572.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _654 = fa_linear_to_srgb(param);\n        c = _654;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _662 = fa_srgb_to_linear(param_1);\n            c = _662;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _110;\n    if (bool(i.front_facing))\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = fast::normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = fast::normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (bool(i.front_facing))\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _672, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _704 = dfdx(i.uv);\n    float2 _708 = dfdy(i.uv);\n    float4 base_t;\n    if (_672.fa_vt[0].z > 0.5)\n    {\n        float4 param = _672.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _704;\n        float2 param_3 = _708;\n        float param_4 = _672.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _704;\n        float2 param_9 = _708;\n        float4 param_10 = param_5;\n        float param_11 = _672.fa_vt[0].w;\n        float4 _750 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _704;\n        float2 param_13 = _708;\n        float4 param_14 = param_6;\n        float param_15 = _672.fa_vt[0].w;\n        float4 _761 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_750.xy, _750.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_761.xy, _761.zw)), float4(param_7));\n        if (_672.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _672.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_672.fa_env_horizon.w));\n    }\n    float param_19 = _672.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _820 = fa_tex_fix(param_21, param_22);\n    float4 _1932 = base_t;\n    _1932.x = _820.x;\n    _1932.y = _820.y;\n    _1932.z = _820.z;\n    base_t = _1932;\n    float4 _834 = (_1932 * _672.fa_base_color) * i.vertex_color;\n    float3 _1864 = i.world_normal;\n    float2 _1887 = float2(0.0);\n    if (_672.fa_maps.z > 0.5)\n    {\n        float2 _856 = dfdx(i.uv);\n        float2 _860 = dfdy(i.uv);\n        float4 normal_t;\n        if (_672.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _672.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _856;\n            float2 param_26 = _860;\n            float param_27 = _672.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _856;\n            float2 param_32 = _860;\n            float4 param_33 = param_28;\n            float param_34 = _672.fa_vt[1].w;\n            float4 _899 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _856;\n            float2 param_36 = _860;\n            float4 param_37 = param_29;\n            float param_38 = _672.fa_vt[1].w;\n            float4 _910 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_899.xy, _899.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_910.xy, _910.zw)), float4(param_30));\n            if (_672.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _672.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_672.fa_env_horizon.w));\n        }\n        float param_42 = _672.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _969 = fa_tex_fix(param_44, param_45);\n        float3 m = (_969 * 2.0) - float3(1.0);\n        bool _976 = _672.fa_layers_f.w > 0.5;\n        bool _983;\n        if (_976)\n        {\n            _983 = _672.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _983 = _976;\n        }\n        if (_983)\n        {\n            _1887 = m.xy;\n        }\n        else\n        {\n            float3 _992 = m;\n            float2 _994 = _992.xy * _672.fa_maps.x;\n            float3 _1941 = _992;\n            _1941.x = _994.x;\n            _1941.y = _994.y;\n            m = _1941;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1941;\n            _1864 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1008 = dfdx(i.uv);\n    float2 _1012 = dfdy(i.uv);\n    float4 mrt;\n    if (_672.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _672.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1008;\n        float2 param_51 = _1012;\n        float param_52 = _672.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1008;\n        float2 param_57 = _1012;\n        float4 param_58 = param_53;\n        float param_59 = _672.fa_vt[2].w;\n        float4 _1051 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1008;\n        float2 param_61 = _1012;\n        float4 param_62 = param_54;\n        float param_63 = _672.fa_vt[2].w;\n        float4 _1062 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1051.xy, _1051.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1062.xy, _1062.zw)), float4(param_55));\n        if (_672.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _672.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_672.fa_env_horizon.w));\n    }\n    float param_67 = _672.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1120 = fa_tex_fix(param_69, param_70);\n    float4 _1945 = mrt;\n    _1945.x = _1120.x;\n    _1945.y = _1120.y;\n    _1945.z = _1120.z;\n    mrt = _1945;\n    float2 _1146 = dfdx(i.uv);\n    float2 _1150 = dfdy(i.uv);\n    float4 occ_t;\n    if (_672.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _672.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1146;\n        float2 param_74 = _1150;\n        float param_75 = _672.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1146;\n        float2 param_80 = _1150;\n        float4 param_81 = param_76;\n        float param_82 = _672.fa_vt[3].w;\n        float4 _1189 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1146;\n        float2 param_84 = _1150;\n        float4 param_85 = param_77;\n        float param_86 = _672.fa_vt[3].w;\n        float4 _1200 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1189.xy, _1189.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1200.xy, _1200.zw)), float4(param_78));\n        if (_672.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _672.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_672.fa_env_horizon.w));\n    }\n    float param_90 = _672.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1260 = fa_tex_fix(param_92, param_93);\n    float2 _1272 = dfdx(i.uv);\n    float2 _1276 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_672.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _672.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1272;\n        float2 param_97 = _1276;\n        float param_98 = _672.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1272;\n        float2 param_103 = _1276;\n        float4 param_104 = param_99;\n        float param_105 = _672.fa_vt[4].w;\n        float4 _1315 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1272;\n        float2 param_107 = _1276;\n        float4 param_108 = param_100;\n        float param_109 = _672.fa_vt[4].w;\n        float4 _1326 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1315.xy, _1315.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1326.xy, _1326.zw)), float4(param_101));\n        if (_672.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _672.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_672.fa_env_horizon.w));\n    }\n    if (_672.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _672.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1396 = fa_tex_fix(param_115, param_116);\n    float _1869 = _672.fa_layers_a.x;\n    float _1870 = _672.fa_layers_a.y;\n    float _1873 = _672.fa_layers_a.z;\n    float _1872 = _672.fa_layers_b.w;\n    float _1875 = _672.fa_layers_c.x;\n    if (_672.fa_layers_c.z > 0.5)\n    {\n        if (mod(_672.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1869 *= _1260.y;\n            _1870 *= _1260.z;\n            _1872 *= occ_t.w;\n        }\n        if (_672.fa_layers_c.z > 1.5)\n        {\n            _1873 *= mrt.x;\n            _1875 *= mrt.w;\n        }\n    }\n    return Surface{ _834.xyz, _834.w, _1864, fast::clamp(_672.fa_pbr.x * _1120.z, 0.0, 1.0), fast::clamp(_672.fa_pbr.y * _1120.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_672.fa_maps.y * (_1260.x - 1.0)), _672.fa_emissive.xyz + (_672.fa_model_emissive.xyz * _1396), _1869, _1870, _672.fa_layers_b.xyz, _1872, _1873, _672.fa_layers_a.w, _1875, _672.fa_layers_c.y, _672.fa_layers_d.xyz, _672.fa_tr_a.x, _672.fa_tr_a.y, _672.fa_tr_b.xyz, _672.fa_tr_a.z, _672.fa_layers_e.x, _672.fa_layers_e.y, _672.fa_layers_e.z, _672.fa_layers_f.xyz, _672.fa_layers_e.w, _1887 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _672 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1735 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1735 = -_1735;\n    }\n    float2 param = in.fa_uv;\n    float2 _1564 = fa_retro_uv(param, _672, gl_FragCoord);\n    bool _1572 = _672.fa_stereo_px.x > 0.0;\n    bool _1580;\n    if (_1572)\n    {\n        _1580 = gl_FragCoord.x >= _672.fa_stereo_px.x;\n    }\n    else\n    {\n        _1580 = _1572;\n    }\n    float4 _1581;\n    if (_1580)\n    {\n        _1581 = _672.fa_camera_pos_r;\n    }\n    else\n    {\n        _1581 = _672.fa_camera_pos;\n    }\n    float3 _1594 = fast::normalize(_1581.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1735, in.fa_world_tangent, _1564, in.fa_vertex_color, _1594, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1735, in.fa_world_tangent, _1564, in.fa_vertex_color, _1594, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _672, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, points);\n    float3 _1609 = fast::normalize(param_3.normal);\n    float3 _1624 = fast::normalize(float3(dot(in.fa_pre_r0, _1609), dot(in.fa_pre_r1, _1609), dot(in.fa_pre_r2, _1609)));\n    float _1636 = _1624.z;\n    float2 e = _1624.xy / float2((abs(_1624.x) + abs(_1624.y)) + abs(_1636));\n    if (_1636 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1679 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1686;\n    if (_1679)\n    {\n        _1686 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1686 = _1679;\n    }\n    if (_1686)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_329",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_510",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_672",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 5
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _428;\n    if (h <= (-3))\n    {\n        _428 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _428 = h;\n    }\n    return _428;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _442)\n{\n    int param = int(_442.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _442, thread uint& gl_VertexIndex)\n{\n    int _451 = fa_morph_header(fa_anim_header, _442);\n    if (_451 < 0)\n    {\n        return;\n    }\n    int param = _451;\n    float4 _460 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _466 = min(int(_460.x), 64);\n    int _470 = int(_460.y);\n    int _475 = max(int(_460.z), 1);\n    int _479 = int(_460.w);\n    int _482 = _479 & 1;\n    int _483 = 1 + _482;\n    int _487 = _483 + ((_479 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _470)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _526;\n    for (int i = 0; i < _466; i++)\n    {\n        int param_1 = (_451 + 1) + (i >> 1);\n        float4 _521 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _526 = _521.xy;\n        }\n        else\n        {\n            _526 = _521.zw;\n        }\n        int _544 = ((int(_526.x) * _470) + int(gl_VertexIndex)) * _487;\n        int param_2 = _544;\n        int param_3 = _475;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _526.y);\n        if (shading)\n        {\n            if (_482 != 0)\n            {\n                int param_4 = _544 + 1;\n                int param_5 = _475;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _526.y);\n            }\n            if ((_479 & 2) != 0)\n            {\n                int param_6 = _544 + _483;\n                int param_7 = _475;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _526.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _603 = tangent;\n    float3 _605 = _603.xyz + dt;\n    tangent.x = _605.x;\n    tangent.y = _605.y;\n    tangent.z = _605.z;\n    bool _619;\n    if (shading)\n    {\n        _619 = int(_442.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _619 = shading;\n    }\n    if (_619)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_479 & 2) != 0)\n        {\n            float4 _635 = tangent;\n            float4 _637 = tangent;\n            float4 _642 = tangent;\n            float3 _644 = _642.xyz * rsqrt(fast::max(dot(_635.xyz, _637.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _644.x;\n            tangent.y = _644.y;\n            tangent.z = _644.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _442, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _442, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _107)\n{\n    return _107.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _107)\n{\n    float3 _310 = cross(model[1].xyz, model[2].xyz);\n    float _313 = (dot(model[0].xyz, _310) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_310 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _313, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _313), texcoord0 * _107.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _107, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _218 = _107.fa_stereo.x > 0.5;\n    int _219;\n    if (_218)\n    {\n        _219 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _219 = int(gl_InstanceIndex);\n    }\n    bool _231 = fa_vs_points.data[_219].pos.w < 0.5;\n    bool _255;\n    if (!_231)\n    {\n        int _243;\n        if (_218)\n        {\n            _243 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _243 = int(gl_InstanceIndex);\n        }\n        _255 = ((device float*)&fa_vs_extra.data[_243].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _255 = _231;\n    }\n    if (_255)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_219].pos.xyz;\n    int _272;\n    if (_218)\n    {\n        _272 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _272 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_272].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _107, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _107.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _107.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _107.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _107)\n{\n    bool _143 = _107.fa_retro.x > 0.0;\n    bool _151;\n    if (_143)\n    {\n        _151 = p.w > 0.0;\n    }\n    else\n    {\n        _151 = _143;\n    }\n    if (_151)\n    {\n        float2 _164 = float2(_107.fa_retro.x * _107.fa_retro.y, _107.fa_retro.x) * 0.5;\n        float4 _165 = p;\n        float _168 = p.w;\n        float _179 = p.w;\n        float2 _180 = (floor(((_165.xy / float2(_168)) * _164) + float2(0.5)) / _164) * _179;\n        p.x = _180.x;\n        p.y = _180.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _107)\n{\n    float2 _192;\n    if (_107.fa_retro.z > 0.5)\n    {\n        _192 = uv * p.w;\n    }\n    else\n    {\n        _192 = uv;\n    }\n    return _192;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _107, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _669, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _673;\n    if (has_prev)\n    {\n        _673 = _669.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _673 = has_prev;\n    }\n    fa_vtime = fa_time_now(_107);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _688 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _107);\n    float3 _908 = _688.world_pos;\n    float2 _911 = _688.uv;\n    VertexData param_6 = _688;\n    vertex0(param_6, _107, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _908 = param_6.world_pos;\n    _911 = param_6.uv;\n    float4 _702 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _720 = fa_view_proj_eye(_107, gl_InstanceIndex) * _702;\n    float4 clip = _720;\n    float4 param_7 = _720;\n    float4 _726 = fa_retro_snap(param_7, _107);\n    clip = _726;\n    float2 param_8 = _911;\n    float4 param_9 = _726;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _107);\n    fa_pre_depth = -(_107.fa_light_vp * float4(_908, 1.0)).z;\n    fa_pre_r0 = float3(_107.fa_light_vp[0].x, _107.fa_light_vp[1].x, _107.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_107.fa_light_vp[0].y, _107.fa_light_vp[1].y, _107.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_107.fa_light_vp[0].z, _107.fa_light_vp[1].z, _107.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_673)\n    {\n        fa_vtime.x = _669.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _107);\n        vertex0(param_16, _107, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n        fa_vel_cur = float3((_669.fa_vel_vp * _702).xyw);\n        fa_vel_prev = float3((_669.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _107 [[buffer(0)]], constant fa_vel_params& _669 [[buffer(2)]], constant fa_skin& _442 [[buffer(3)]], constant fa_inst_base& _871 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(_442.fa_skin_info.w);\n    fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _442, gl_VertexIndex);\n    float4x4 param_3 = _871.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _107, gl_InstanceIndex, fa_vs_points, fa_vs_extra, _669, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "inst_name": "_104",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_417",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_644",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_848",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_672",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 5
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _429)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_429.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _441 = int(_429.fa_skin_layout.x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = as_type<float>(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _526 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_526 == 0.0)\n            {\n                break;\n            }\n            int _537 = base + (param_6 * 3);\n            total += _526;\n            int param_7 = _537;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _526);\n            int param_8 = _537 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _526);\n            int param_9 = _537 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _526);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            float4 _575 = float4(total);\n            r0 /= _575;\n            r1 /= _575;\n            r2 /= _575;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _94)\n{\n    return _94.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _94)\n{\n    float3 _296 = cross(model[1].xyz, model[2].xyz);\n    float _299 = (dot(model[0].xyz, _296) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_296 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _299, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _299), texcoord0 * _94.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _204 = _94.fa_stereo.x > 0.5;\n    int _205;\n    if (_204)\n    {\n        _205 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _205 = int(gl_InstanceIndex);\n    }\n    bool _217 = fa_vs_points.data[_205].pos.w < 0.5;\n    bool _241;\n    if (!_217)\n    {\n        int _229;\n        if (_204)\n        {\n            _229 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _229 = int(gl_InstanceIndex);\n        }\n        _241 = ((device float*)&fa_vs_extra.data[_229].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _241 = _217;\n    }\n    if (_241)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_205].pos.xyz;\n    int _258;\n    if (_204)\n    {\n        _258 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _258 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_258].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _94.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _94.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _94.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _94)\n{\n    bool _129 = _94.fa_retro.x > 0.0;\n    bool _137;\n    if (_129)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _129;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_94.fa_retro.x * _94.fa_retro.y, _94.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _94)\n{\n    float2 _178;\n    if (_94.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _642, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _646;\n    if (has_prev)\n    {\n        _646 = _642.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _646 = has_prev;\n    }\n    fa_vtime = fa_time_now(_94);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _661 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _94);\n    float3 _872 = _661.world_pos;\n    float2 _875 = _661.uv;\n    VertexData param_6 = _661;\n    vertex0(param_6, _94, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _872 = param_6.world_pos;\n    _875 = param_6.uv;\n    float4 _675 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _693 = fa_view_proj_eye(_94, gl_InstanceIndex) * _675;\n    float4 clip = _693;\n    float4 param_7 = _693;\n    float4 _699 = fa_retro_snap(param_7, _94);\n    clip = _699;\n    float2 param_8 = _875;\n    float4 param_9 = _699;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _94);\n    fa_pre_depth = -(_94.fa_light_vp * float4(_872, 1.0)).z;\n    fa_pre_r0 = float3(_94.fa_light_vp[0].x, _94.fa_light_vp[1].x, _94.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_94.fa_light_vp[0].y, _94.fa_light_vp[1].y, _94.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_94.fa_light_vp[0].z, _94.fa_light_vp[1].z, _94.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_646)\n    {\n        fa_vtime.x = _642.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _94);\n        vertex0(param_16, _94, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n        fa_vel_cur = float3((_642.fa_vel_vp * _675).xyw);\n        fa_vel_prev = float3((_642.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _94 [[buffer(0)]], constant fa_vel_params& _642 [[buffer(2)]], constant fa_skin& _429 [[buffer(3)]], constant fa_inst_base& _816 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(_429.fa_skin_info.w);\n    float4x4 _830 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _429);\n    float4x4 param_3 = _816.fa_base_model * _830;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _94, gl_InstanceIndex, fa_vs_points, fa_vs_extra, _642, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "inst_name": "_404",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_617",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_793",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_672",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 5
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _690;\n    if (h <= (-3))\n    {\n        _690 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _690 = h;\n    }\n    return _690;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _458)\n{\n    int param = int(_458.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _458, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _710 = fa_morph_header(fa_anim_header, _458);\n    if (_710 < 0)\n    {\n        return;\n    }\n    int param = _710;\n    float4 _719 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _725 = min(int(_719.x), 64);\n    int _729 = int(_719.y);\n    int _734 = max(int(_719.z), 1);\n    int _738 = int(_719.w);\n    int _741 = _738 & 1;\n    int _742 = 1 + _741;\n    int _746 = _742 + ((_738 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _729)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _785;\n    for (int i = 0; i < _725; i++)\n    {\n        int param_1 = (_710 + 1) + (i >> 1);\n        float4 _780 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _785 = _780.xy;\n        }\n        else\n        {\n            _785 = _780.zw;\n        }\n        int _803 = ((int(_785.x) * _729) + int(gl_VertexIndex)) * _746;\n        int param_2 = _803;\n        int param_3 = _734;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _785.y);\n        if (shading)\n        {\n            if (_741 != 0)\n            {\n                int param_4 = _803 + 1;\n                int param_5 = _734;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _785.y);\n            }\n            if ((_738 & 2) != 0)\n            {\n                int param_6 = _803 + _742;\n                int param_7 = _734;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _785.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _862 = tangent;\n    float3 _864 = _862.xyz + dt;\n    tangent.x = _864.x;\n    tangent.y = _864.y;\n    tangent.z = _864.z;\n    bool _878;\n    if (shading)\n    {\n        _878 = int(_458.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _878 = shading;\n    }\n    if (_878)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_738 & 2) != 0)\n        {\n            float4 _894 = tangent;\n            float4 _896 = tangent;\n            float4 _901 = tangent;\n            float3 _903 = _901.xyz * rsqrt(fast::max(dot(_894.xyz, _896.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _903.x;\n            tangent.y = _903.y;\n            tangent.z = _903.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _458, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _458, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _424 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _424) & 65535u);\n    return float((weights[i >> 1] >> _424) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _458)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_458.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _470 = int(_458.fa_skin_layout.x);\n    if (_470 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _487 = as_type<float>(weights[i]);\n            int _500 = base + ((int(joints[i]) + ((_487 < 0.0) ? 256 : 0)) * 3);\n            float _503 = abs(_487);\n            int param = _500;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _503);\n            int param_1 = _500 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _503);\n            int param_2 = _500 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _503);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _470)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _555 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_555 == 0.0)\n            {\n                break;\n            }\n            int _566 = base + (param_6 * 3);\n            total += _555;\n            int param_7 = _566;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _555);\n            int param_8 = _566 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _555);\n            int param_9 = _566 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _555);\n        }\n        if ((_470 < 8) && (total > 0.0))\n        {\n            float4 _604 = float4(total);\n            r0 /= _604;\n            r1 /= _604;\n            r2 /= _604;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _123)\n{\n    return _123.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _123)\n{\n    float3 _325 = cross(model[1].xyz, model[2].xyz);\n    float _328 = (dot(model[0].xyz, _325) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_325 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _328, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _328), texcoord0 * _123.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _123, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _233 = _123.fa_stereo.x > 0.5;\n    int _234;\n    if (_233)\n    {\n        _234 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _234 = int(gl_InstanceIndex);\n    }\n    bool _246 = fa_vs_points.data[_234].pos.w < 0.5;\n    bool _270;\n    if (!_246)\n    {\n        int _258;\n        if (_233)\n        {\n            _258 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _258 = int(gl_InstanceIndex);\n        }\n        _270 = ((device float*)&fa_vs_extra.data[_258].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _270 = _246;\n    }\n    if (_270)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_234].pos.xyz;\n    int _287;\n    if (_233)\n    {\n        _287 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _287 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_287].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _123, thread uint& gl_InstanceIndex)\n{\n    bool _130 = _123.fa_stereo.x > 0.5;\n    bool _140;\n    if (_130)\n    {\n        _140 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _140 = _130;\n    }\n    float4x4 _142;\n    if (_140)\n    {\n        _142 = _123.fa_view_proj_r;\n    }\n    else\n    {\n        _142 = _123.fa_view_proj;\n    }\n    return _142;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _123)\n{\n    bool _158 = _123.fa_retro.x > 0.0;\n    bool _166;\n    if (_158)\n    {\n        _166 = p.w > 0.0;\n    }\n    else\n    {\n        _166 = _158;\n    }\n    if (_166)\n    {\n        float2 _179 = float2(_123.fa_retro.x * _123.fa_retro.y, _123.fa_retro.x) * 0.5;\n        float4 _180 = p;\n        float _183 = p.w;\n        float _194 = p.w;\n        float2 _195 = (floor(((_180.xy / float2(_183)) * _179) + float2(0.5)) / _179) * _194;\n        p.x = _195.x;\n        p.y = _195.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _123)\n{\n    float2 _207;\n    if (_123.fa_retro.z > 0.5)\n    {\n        _207 = uv * p.w;\n    }\n    else\n    {\n        _207 = uv;\n    }\n    return _207;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _123, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _928, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _932;\n    if (has_prev)\n    {\n        _932 = _928.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _932 = has_prev;\n    }\n    fa_vtime = fa_time_now(_123);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _947 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _123);\n    float3 _1176 = _947.world_pos;\n    float2 _1179 = _947.uv;\n    VertexData param_6 = _947;\n    vertex0(param_6, _123, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _1176 = param_6.world_pos;\n    _1179 = param_6.uv;\n    float4 _961 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _979 = fa_view_proj_eye(_123, gl_InstanceIndex) * _961;\n    float4 clip = _979;\n    float4 param_7 = _979;\n    float4 _985 = fa_retro_snap(param_7, _123);\n    clip = _985;\n    float2 param_8 = _1179;\n    float4 param_9 = _985;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _123);\n    fa_pre_depth = -(_123.fa_light_vp * float4(_1176, 1.0)).z;\n    fa_pre_r0 = float3(_123.fa_light_vp[0].x, _123.fa_light_vp[1].x, _123.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_123.fa_light_vp[0].y, _123.fa_light_vp[1].y, _123.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_123.fa_light_vp[0].z, _123.fa_light_vp[1].z, _123.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_932)\n    {\n        fa_vtime.x = _928.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _123);\n        vertex0(param_16, _123, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n        fa_vel_cur = float3((_928.fa_vel_vp * _961).xyw);\n        fa_vel_prev = float3((_928.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _123 [[buffer(0)]], constant fa_vel_params& _928 [[buffer(2)]], constant fa_skin& _458 [[buffer(3)]], constant fa_inst_base& _1125 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1100 = int(_458.fa_skin_info.w);\n    fa_anim_header = _1100;\n    fa_inst_begin(fa_inst_tint);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _458, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1100;\n    float4x4 _1139 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _458);\n    float4x4 param_6 = _1125.fa_base_model * _1139;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _123, gl_InstanceIndex, fa_vs_points, fa_vs_extra, _928, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "inst_name": "_120",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_433",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_903",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_1102",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_672",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 5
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _46)\n{\n    float3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * _46.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _46, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _55 = _46.fa_stereo.x > 0.5;\n    int _57;\n    if (_55)\n    {\n        _57 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _57 = int(gl_InstanceIndex);\n    }\n    bool _75 = fa_vs_points.data[_57].pos.w < 0.5;\n    bool _99;\n    if (!_75)\n    {\n        int _87;\n        if (_55)\n        {\n            _87 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _87 = int(gl_InstanceIndex);\n        }\n        _99 = ((device float*)&fa_vs_extra.data[_87].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _99 = _75;\n    }\n    if (_99)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_57].pos.xyz;\n    int _116;\n    if (_55)\n    {\n        _116 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _116 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_116].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _46 [[buffer(0)]], constant fa_inst_base& _234 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _234.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _46);\n    vertex0(param_6, fa_vs_points, _46, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _46.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_234",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _312;\n    if (h <= (-3))\n    {\n        _312 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _312 = h;\n    }\n    return _312;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _326)\n{\n    int param = int(_326.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _326, thread uint& gl_VertexIndex)\n{\n    int _335 = fa_morph_header(fa_anim_header, _326);\n    if (_335 < 0)\n    {\n        return;\n    }\n    int param = _335;\n    float4 _344 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _350 = min(int(_344.x), 64);\n    int _354 = int(_344.y);\n    int _359 = max(int(_344.z), 1);\n    int _363 = int(_344.w);\n    int _366 = _363 & 1;\n    int _367 = 1 + _366;\n    int _371 = _367 + ((_363 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _354)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _410;\n    for (int i = 0; i < _350; i++)\n    {\n        int param_1 = (_335 + 1) + (i >> 1);\n        float4 _405 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _410 = _405.xy;\n        }\n        else\n        {\n            _410 = _405.zw;\n        }\n        int _428 = ((int(_410.x) * _354) + int(gl_VertexIndex)) * _371;\n        int param_2 = _428;\n        int param_3 = _359;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _410.y);\n        if (shading)\n        {\n            if (_366 != 0)\n            {\n                int param_4 = _428 + 1;\n                int param_5 = _359;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _410.y);\n            }\n            if ((_363 & 2) != 0)\n            {\n                int param_6 = _428 + _367;\n                int param_7 = _359;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _410.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _487 = tangent;\n    float3 _489 = _487.xyz + dt;\n    tangent.x = _489.x;\n    tangent.y = _489.y;\n    tangent.z = _489.z;\n    bool _503;\n    if (shading)\n    {\n        _503 = int(_326.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _503 = shading;\n    }\n    if (_503)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_363 & 2) != 0)\n        {\n            float4 _519 = tangent;\n            float4 _521 = tangent;\n            float4 _526 = tangent;\n            float3 _528 = _526.xyz * rsqrt(fast::max(dot(_519.xyz, _521.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _528.x;\n            tangent.y = _528.y;\n            tangent.z = _528.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _326, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _326, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _82)\n{\n    float3 _188 = cross(model[1].xyz, model[2].xyz);\n    float _192 = (dot(model[0].xyz, _188) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_188 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _192, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _192), texcoord0 * _82.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _82, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _90 = _82.fa_stereo.x > 0.5;\n    int _91;\n    if (_90)\n    {\n        _91 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _91 = int(gl_InstanceIndex);\n    }\n    bool _109 = fa_vs_points.data[_91].pos.w < 0.5;\n    bool _133;\n    if (!_109)\n    {\n        int _121;\n        if (_90)\n        {\n            _121 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _121 = int(gl_InstanceIndex);\n        }\n        _133 = ((device float*)&fa_vs_extra.data[_121].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _133 = _109;\n    }\n    if (_133)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_91].pos.xyz;\n    int _150;\n    if (_90)\n    {\n        _150 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _150 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_150].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _82 [[buffer(0)]], constant fa_skin& _326 [[buffer(3)]], constant fa_inst_base& _553 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(_326.fa_skin_info.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _326, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = _553.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _82);\n    vertex0(param_9, fa_vs_points, _82, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _82.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_82",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_326",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_553",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _278 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _278) & 65535u);\n    return float((weights[i >> 1] >> _278) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _312)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_312.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _325 = int(_312.fa_skin_layout.x);\n    if (_325 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _342 = as_type<float>(weights[i]);\n            int _355 = base + ((int(joints[i]) + ((_342 < 0.0) ? 256 : 0)) * 3);\n            float _358 = abs(_342);\n            int param = _355;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _358);\n            int param_1 = _355 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _358);\n            int param_2 = _355 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _358);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _325)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _410 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_410 == 0.0)\n            {\n                break;\n            }\n            int _421 = base + (param_6 * 3);\n            total += _410;\n            int param_7 = _421;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _410);\n            int param_8 = _421 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _410);\n            int param_9 = _421 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _410);\n        }\n        if ((_325 < 8) && (total > 0.0))\n        {\n            float4 _459 = float4(total);\n            r0 /= _459;\n            r1 /= _459;\n            r2 /= _459;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67)\n{\n    float3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * _67.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _75 = _67.fa_stereo.x > 0.5;\n    int _76;\n    if (_75)\n    {\n        _76 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _76 = int(gl_InstanceIndex);\n    }\n    bool _94 = fa_vs_points.data[_76].pos.w < 0.5;\n    bool _118;\n    if (!_94)\n    {\n        int _106;\n        if (_75)\n        {\n            _106 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _106 = int(gl_InstanceIndex);\n        }\n        _118 = ((device float*)&fa_vs_extra.data[_106].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _118 = _94;\n    }\n    if (_118)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_76].pos.xyz;\n    int _135;\n    if (_75)\n    {\n        _135 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _135 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_135].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _67 [[buffer(0)]], constant fa_skin& _312 [[buffer(3)]], constant fa_inst_base& _523 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(_312.fa_skin_info.w);\n    float4x4 _538 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _312);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param_3 = _523.fa_base_model * _538;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _67);\n    vertex0(param_9, fa_vs_points, _67, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _67.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_312",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_523",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _308 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _308) & 65535u);\n    return float((weights[i >> 1] >> _308) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _342)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_342.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _355 = int(_342.fa_skin_layout.x);\n    if (_355 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _372 = as_type<float>(weights[i]);\n            int _385 = base + ((int(joints[i]) + ((_372 < 0.0) ? 256 : 0)) * 3);\n            float _388 = abs(_372);\n            int param = _385;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _388);\n            int param_1 = _385 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _388);\n            int param_2 = _385 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _388);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _355)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _440 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_440 == 0.0)\n            {\n                break;\n            }\n            int _451 = base + (param_6 * 3);\n            total += _440;\n            int param_7 = _451;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _440);\n            int param_8 = _451 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _440);\n            int param_9 = _451 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _440);\n        }\n        if ((_355 < 8) && (total > 0.0))\n        {\n            float4 _489 = float4(total);\n            r0 /= _489;\n            r1 /= _489;\n            r2 /= _489;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _575;\n    if (h <= (-3))\n    {\n        _575 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _575 = h;\n    }\n    return _575;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _342)\n{\n    int param = int(_342.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _342, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _595 = fa_morph_header(fa_anim_header, _342);\n    if (_595 < 0)\n    {\n        return;\n    }\n    int param = _595;\n    float4 _604 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _610 = min(int(_604.x), 64);\n    int _614 = int(_604.y);\n    int _619 = max(int(_604.z), 1);\n    int _623 = int(_604.w);\n    int _626 = _623 & 1;\n    int _627 = 1 + _626;\n    int _631 = _627 + ((_623 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _614)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _670;\n    for (int i = 0; i < _610; i++)\n    {\n        int param_1 = (_595 + 1) + (i >> 1);\n        float4 _665 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _670 = _665.xy;\n        }\n        else\n        {\n            _670 = _665.zw;\n        }\n        int _688 = ((int(_670.x) * _614) + int(gl_VertexIndex)) * _631;\n        int param_2 = _688;\n        int param_3 = _619;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _670.y);\n        if (shading)\n        {\n            if (_626 != 0)\n            {\n                int param_4 = _688 + 1;\n                int param_5 = _619;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _670.y);\n            }\n            if ((_623 & 2) != 0)\n            {\n                int param_6 = _688 + _627;\n                int param_7 = _619;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _670.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _747 = tangent;\n    float3 _749 = _747.xyz + dt;\n    tangent.x = _749.x;\n    tangent.y = _749.y;\n    tangent.z = _749.z;\n    bool _763;\n    if (shading)\n    {\n        _763 = int(_342.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _763 = shading;\n    }\n    if (_763)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_623 & 2) != 0)\n        {\n            float4 _779 = tangent;\n            float4 _781 = tangent;\n            float4 _786 = tangent;\n            float3 _788 = _786.xyz * rsqrt(fast::max(dot(_779.xyz, _781.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _788.x;\n            tangent.y = _788.y;\n            tangent.z = _788.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _342, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _342, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98)\n{\n    float3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * _98.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _105 = _98.fa_stereo.x > 0.5;\n    int _106;\n    if (_105)\n    {\n        _106 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _106 = int(gl_InstanceIndex);\n    }\n    bool _124 = fa_vs_points.data[_106].pos.w < 0.5;\n    bool _148;\n    if (!_124)\n    {\n        int _136;\n        if (_105)\n        {\n            _136 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _136 = int(gl_InstanceIndex);\n        }\n        _148 = ((device float*)&fa_vs_extra.data[_136].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _148 = _124;\n    }\n    if (_148)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_106].pos.xyz;\n    int _165;\n    if (_105)\n    {\n        _165 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _165 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_165].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _98 [[buffer(0)]], constant fa_skin& _342 [[buffer(3)]], constant fa_inst_base& _813 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _809 = int(_342.fa_skin_info.w);\n    fa_anim_header = _809;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = _809;\n    float4x4 _828 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _342);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _342, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = _813.fa_base_model * _828;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _98);\n    vertex0(param_12, fa_vs_points, _98, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _98.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_98",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_342",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_813",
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
