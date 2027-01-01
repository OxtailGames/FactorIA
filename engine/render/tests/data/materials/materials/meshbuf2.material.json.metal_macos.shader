{
  "format": "factoria.shader/1",
  "engine": "0.85.0",
  "template": "e7ab4f46ee1961c80b76735e18c54c746e01f917723be2f71980bbecd0f6cfa0",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nconstant spvUnsafeArray<float, 63> _5468 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _742, thread float4& gl_FragCoord)\n{\n    float2 _8697;\n    if (_742.fa_retro_b.z > 0.5)\n    {\n        _8697 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8697 = uv;\n    }\n    return _8697;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1700 = _742.fa_cl_info.x < 0.0;\n    bool _1707;\n    if (!_1700)\n    {\n        _1707 = _742.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1707 = _1700;\n    }\n    bool _1715;\n    if (!_1707)\n    {\n        _1715 = _742.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1715 = _1707;\n    }\n    bool _1722;\n    if (!_1715)\n    {\n        _1722 = _742.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1722 = _1715;\n    }\n    bool _1729;\n    if (!_1722)\n    {\n        _1729 = _742.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1729 = _1722;\n    }\n    if (_1729)\n    {\n        return float4(0.0);\n    }\n    float4 _1739 = float4(world_pos, 1.0);\n    float _1745 = dot(_742.fa_cl_vpw, _1739);\n    if (!(_1745 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1767 = float2(dot(_742.fa_cl_vpx, _1739), dot(_742.fa_cl_vpy, _1739)) / float2(_1745);\n    int _1771 = int(_742.fa_cl_grid.x);\n    int _1775 = int(_742.fa_cl_grid.y);\n    int param = (int(_742.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_742.fa_cl_fwd.xyz, world_pos) + _742.fa_cl_fwd.w, _742.fa_cl_grid.w) / _742.fa_cl_grid.w) * _742.fa_cl_grid.z)), 0, int(_742.fa_cl_info.y) - 1) * _1775) + clamp(int(floor(((_1767.y * 0.5) + 0.5) * _742.fa_cl_grid.y)), 0, _1775 - 1)) * _1771)) + clamp(int(floor(((_1767.x * 0.5) + 0.5) * _742.fa_cl_grid.x)), 0, _1771 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1851 = fa_cluster_texel(param, _742, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1851.x), int(_1851.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7435 = dot(_742.fa_ct_fwd.xyz, world_pos) + _742.fa_ct_fwd.w;\n    float _7438 = fwidth(_7435);\n    bool _7441 = _742.fa_ct_b.y > 0.5;\n    bool _7448;\n    if (!_7441)\n    {\n        _7448 = _742.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7448 = _7441;\n    }\n    if (_7448)\n    {\n        fa_rt_slope = fast::min(1.5 * _7438, 0.100000001490116119384765625 * _7435);\n    }\n    fa_cl_ndir = int(_742.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7463 = fa_cluster_lookup(param, _742, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7463.x;\n    fa_cl_local = _7463.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8681 = fa_linear_to_srgb(param);\n        c = _8681;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8689 = fa_srgb_to_linear(param_1);\n            c = _8689;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _626;\n    if (bool(i.front_facing))\n    {\n        _626 = i.world_normal;\n    }\n    else\n    {\n        _626 = -i.world_normal;\n    }\n    float3 _650 = fast::normalize(i.world_tangent.xyz - (_626 * dot(_626, i.world_tangent.xyz)));\n    float3 _677 = fast::normalize(((_650 * m.x) + ((cross(_626, _650) * i.world_tangent.w) * m.y)) + (_626 * m.z));\n    float3 _680;\n    if (bool(i.front_facing))\n    {\n        _680 = _677;\n    }\n    else\n    {\n        _680 = -_677;\n    }\n    return _680;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _742, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_742.fa_env_horizon.w));\n    float param = _742.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8843 = fa_tex_fix(param_2, param_3);\n    float4 _12321 = base_t;\n    _12321.x = _8843.x;\n    _12321.y = _8843.y;\n    _12321.z = _8843.z;\n    base_t = _12321;\n    float4 _8857 = (_12321 * _742.fa_base_color) * i.vertex_color;\n    float3 _12035 = i.world_normal;\n    float2 _12058 = float2(0.0);\n    if (_742.fa_maps.z > 0.5)\n    {\n        float param_4 = _742.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_742.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8892 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8892 * 2.0) - float3(1.0);\n        bool _8899 = _742.fa_layers_f.w > 0.5;\n        bool _8906;\n        if (_8899)\n        {\n            _8906 = _742.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8906 = _8899;\n        }\n        if (_8906)\n        {\n            _12058 = m.xy;\n        }\n        else\n        {\n            float3 _8915 = m;\n            float2 _8917 = _8915.xy * _742.fa_maps.x;\n            float3 _12329 = _8915;\n            _12329.x = _8917.x;\n            _12329.y = _8917.y;\n            m = _12329;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12329;\n            _12035 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_742.fa_env_horizon.w));\n    float param_10 = _742.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8947 = fa_tex_fix(param_12, param_13);\n    float4 _12332 = mrt;\n    _12332.x = _8947.x;\n    _12332.y = _8947.y;\n    _12332.z = _8947.z;\n    mrt = _12332;\n    float4 _8977 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_742.fa_env_horizon.w));\n    float param_14 = _742.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8977.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8988 = fa_tex_fix(param_16, param_17);\n    float param_18 = _742.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_742.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _9020 = fa_tex_fix(param_20, param_21);\n    float _12040 = _742.fa_layers_a.x;\n    float _12041 = _742.fa_layers_a.y;\n    float _12044 = _742.fa_layers_a.z;\n    float _12043 = _742.fa_layers_b.w;\n    float _12046 = _742.fa_layers_c.x;\n    if (_742.fa_layers_c.z > 0.5)\n    {\n        if (mod(_742.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _12040 *= _8988.y;\n            _12041 *= _8988.z;\n            _12043 *= _8977.w;\n        }\n        if (_742.fa_layers_c.z > 1.5)\n        {\n            _12044 *= mrt.x;\n            _12046 *= mrt.w;\n        }\n    }\n    return Surface{ _8857.xyz, _8857.w, _12035, fast::clamp(_742.fa_pbr.x * _8947.z, 0.0, 1.0), fast::clamp(_742.fa_pbr.y * _8947.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_742.fa_maps.y * (_8988.x - 1.0)), _742.fa_emissive.xyz + (_742.fa_model_emissive.xyz * _9020), _12040, _12041, _742.fa_layers_b.xyz, _12043, _12044, _742.fa_layers_a.w, _12046, _742.fa_layers_c.y, _742.fa_layers_d.xyz, _742.fa_tr_a.x, _742.fa_tr_a.y, _742.fa_tr_b.xyz, _742.fa_tr_a.z, _742.fa_layers_e.x, _742.fa_layers_e.y, _742.fa_layers_e.z, _742.fa_layers_f.xyz, _742.fa_layers_e.w, _12058 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1931 = rect.zw - rect.xy;\n    float2 _1935 = _1931 * atlas;\n    float2 _1939 = ddx * _1935;\n    float2 _1943 = ddy * _1935;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1931)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1939, _1939), dot(_1943, _1943)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1976 = _742.fa_counts.y < 0.5;\n    bool _1983;\n    if (!_1976)\n    {\n        _1983 = _742.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1983 = _1976;\n    }\n    if (_1983)\n    {\n        return;\n    }\n    float3 _1989 = dfdx(world_pos);\n    float3 _1992 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1996 = fa_cluster_texel(param, _742, fa_light_tex, fa_shadow_smp);\n    int _2000 = int(_1996.w);\n    if (_2000 < 1)\n    {\n        return;\n    }\n    int _2010 = int(_742.fa_counts.y + 0.5);\n    int param_1 = _2010;\n    float4 _2014 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2017 = _2014.yz;\n    int _2021 = int(_2014.w);\n    int param_2 = _2010 + 1;\n    float4 _2026 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2027 = _2026.x;\n    int _2033 = int(_742.fa_counts.w + 0.5) - 1;\n    int _2037 = int(_1996.z);\n    float3 _2302;\n    for (int k = 0; k < _2000; k++)\n    {\n        int _2050 = _2037 + k;\n        int param_3 = _2021 + (_2050 >> 2);\n        int _2067 = (_2010 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2050 & 3]) * 7);\n        int param_4 = _2067 + 6;\n        float4 _2072 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2072.w + 0.5) >> _2033) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2067;\n        float4 _2087 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2067 + 1;\n        float4 _2092 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2067 + 2;\n        float4 _2097 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2100 = _2087.xyz;\n        float _2105 = dot(_2100, world_pos) + _2087.w;\n        float3 _2107 = _2092.xyz;\n        float _2112 = dot(_2107, world_pos) + _2092.w;\n        float3 _2114 = _2097.xyz;\n        float _2119 = dot(_2114, world_pos) + _2097.w;\n        bool _2124 = abs(_2105) > 0.5;\n        bool _2132;\n        if (!_2124)\n        {\n            _2132 = abs(_2112) > 0.5;\n        }\n        else\n        {\n            _2132 = _2124;\n        }\n        bool _2140;\n        if (!_2132)\n        {\n            _2140 = abs(_2119) > 0.5;\n        }\n        else\n        {\n            _2140 = _2132;\n        }\n        if (_2140)\n        {\n            continue;\n        }\n        float _2155 = fast::clamp(dot(geo_normal, fast::normalize(_2114)) * _2072.z, 0.0, 1.0);\n        if (_2155 <= 0.0)\n        {\n            continue;\n        }\n        float _2175 = (fast::clamp((0.5 - abs(_2119)) * 10.0, 0.0, 1.0) * _2155) * _2072.x;\n        float2 _2183 = float2(_2105 + 0.5, 0.5 - _2112);\n        float2 _2193 = float2(dot(_2100, _1989), dot(_2107, _1989));\n        float2 _2203 = float2(dot(_2100, _1992), dot(_2107, _1992));\n        int param_8 = _2067 + 5;\n        float4 _2208 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2067 + 3;\n        float4 _2213 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2067 + 4;\n        float4 _2218 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2208.xyz;\n        bool _2228 = _2213.z > _2213.x;\n        if (_2228)\n        {\n            float4 param_11 = _2213;\n            float2 param_12 = _2183;\n            float2 param_13 = _2017;\n            float2 param_14 = _2193;\n            float2 param_15 = _2203;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2027 > 0.5) && (_2027 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2254 = fa_dc_to_linear(param_16);\n                float4 _12136 = tx;\n                _12136.x = _2254.x;\n                _12136.y = _2254.y;\n                _12136.z = _2254.z;\n                tx = _12136;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2175 * tex_a) * _2208.w, 0.0, 1.0)));\n        if (_2218.z > _2218.x)\n        {\n            float4 param_17 = _2218;\n            float2 param_18 = _2183;\n            float2 param_19 = _2017;\n            float2 param_20 = _2193;\n            float2 param_21 = _2203;\n            float4 _2298 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2027 > 1.5)\n            {\n                float3 param_22 = _2298.xyz;\n                float3 _2308 = fa_dc_to_srgb(param_22);\n                _2302 = _2308;\n            }\n            else\n            {\n                _2302 = _2298.xyz;\n            }\n            float3 _2317 = (_2302 * 2.0) - float3(1.0);\n            float2 _2322 = _2317.xy * _2072.y;\n            float3 _2344 = (fast::normalize(_2100) * _2322.x) + (fast::normalize(_2107) * _2322.y);\n            float3 _2347 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2347, fast::normalize((_2347 * fast::max(_2317.z, 0.0500000007450580596923828125)) + (_2344 - (_2347 * dot(_2347, _2344)))), float3(fast::clamp(_2175 * (_2228 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _9349 = ix < org.x;\n    bool _9358;\n    if (!_9349)\n    {\n        _9358 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9358 = _9349;\n    }\n    bool _9366;\n    if (!_9358)\n    {\n        _9366 = iz < org.y;\n    }\n    else\n    {\n        _9366 = _9358;\n    }\n    bool _9375;\n    if (!_9366)\n    {\n        _9375 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9375 = _9366;\n    }\n    if (_9375)\n    {\n        return 0.0;\n    }\n    int _9385 = ((ix & 31) * 32) + (iz & 31);\n    int _9390 = base + (_9385 >> 2);\n    float4 _9401 = fa_light_tex.read(uint2(int2(_9390 & 1023, _9390 >> 10)), 0);\n    int _9404 = _9385 & 3;\n    float _9408;\n    if (_9404 == 0)\n    {\n        _9408 = _9401.x;\n    }\n    else\n    {\n        float _9416;\n        if (_9404 == 1)\n        {\n            _9416 = _9401.y;\n        }\n        else\n        {\n            float _9424;\n            if (_9404 == 2)\n            {\n                _9424 = _9401.z;\n            }\n            else\n            {\n                _9424 = _9401.w;\n            }\n            _9416 = _9424;\n        }\n        _9408 = _9416;\n    }\n    return float(y < (_9408 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_742.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9454 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9459 = _9454.xz - float2(0.5);\n    float2 _9462 = floor(_9459);\n    float2 _9466 = _9459 - _9462;\n    int _9470 = int(_9462.x);\n    int _9474 = int(_9462.y);\n    int _9478 = int(_742.fa_weather3.x);\n    int2 _9486 = int2(int(_742.fa_weather3.y), int(_742.fa_weather3.z));\n    int param = _9470;\n    int param_1 = _9474;\n    float _9494 = _9454.y;\n    float param_2 = _9494;\n    int param_3 = _9478;\n    int2 param_4 = _9486;\n    int _9502 = _9470 + 1;\n    int param_5 = _9502;\n    int param_6 = _9474;\n    float param_7 = _9494;\n    int param_8 = _9478;\n    int2 param_9 = _9486;\n    int _9516 = _9474 + 1;\n    int param_10 = _9470;\n    int param_11 = _9516;\n    float param_12 = _9494;\n    int param_13 = _9478;\n    int2 param_14 = _9486;\n    int param_15 = _9502;\n    int param_16 = _9516;\n    float param_17 = _9494;\n    int param_18 = _9478;\n    int2 param_19 = _9486;\n    float _9546 = _9466.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9546), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9546), _9466.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _742)\n{\n    return _742.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _9136 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _9146 = _9136 + float3(dot(_9136, _9136.yzx + float3(33.3300018310546875)));\n    return fract((_9146.x + _9146.y) * _9146.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _9160 = floor(p);\n    float2 _9163 = fract(p);\n    float2 _9171 = (_9163 * _9163) * (float2(3.0) - (_9163 * 2.0));\n    float2 _9176 = mod(_9160, float2(period));\n    float2 _9183 = mod(_9160 + float2(1.0), float2(period));\n    float2 param = _9176;\n    float2 param_1 = float2(_9183.x, _9176.y);\n    float _9195 = _9171.x;\n    float2 param_2 = float2(_9176.x, _9183.y);\n    float2 param_3 = _9183;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9195), mix(fa_hash21(param_2), fa_hash21(param_3), _9195), _9171.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _742)\n{\n    float _9238 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9238 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _9246 = xz * 3.0;\n    float2 _9252 = mod(floor(_9246), float2(3840.0));\n    float2 param = _9252 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _9270 = fract(_9246) - float2(0.5);\n    float2 param_1 = _9252 + float2(3.0);\n    float2 param_2 = _9252 + float2(29.0);\n    float2 _9288 = _9270 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _9252 + float2(17.0);\n    float _9300 = fract((_742.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _9303 = length(_9288);\n    float _9308 = _9303 - (_9300 * 0.3499999940395355224609375);\n    return (_9288 / float2(fast::max(_9303, 9.9999997473787516355514526367188e-05))) * ((sin(_9308 * 70.0) * (((1.0 - _9300) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9308)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_9270.x), abs(_9270.y))))) * _9238);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9562 = fast::clamp(_742.fa_weather.x, 0.0, 1.0);\n    float wet = _9562;\n    float _9566 = fast::clamp(_742.fa_weather.y, 0.0, 1.0);\n    float snow = _9566;\n    float _9570 = fast::clamp(_742.fa_weather.w, 0.0, 1.0);\n    float pud = _9570;\n    if (((_9562 <= 0.0) && (_9566 <= 0.0)) && (_9570 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9588 = 1.0 - fa_shelter(param, _742, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9590 = wet;\n    float _9591 = _9590 * _9588;\n    wet = _9591;\n    float _9593 = snow;\n    float _9594 = _9593 * _9588;\n    snow = _9594;\n    float _9596 = pud;\n    float _9597 = _9596 * _9588;\n    pud = _9597;\n    if (((_9591 <= 0.0) && (_9594 <= 0.0)) && (_9597 <= 0.0))\n    {\n        return;\n    }\n    float3 _9612 = s.normal;\n    float _9616 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9612).y);\n    float _9619 = s.metallic;\n    float _9621 = 1.0 - fast::clamp(_9619, 0.0, 1.0);\n    float _9625 = 1.0 - _9616;\n    float _9626 = wet * _9625;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9626) * _9621));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9626);\n    float _9649 = (0.300000011920928955078125 * _9626) * _9621;\n    if (_9649 > s.clearcoat)\n    {\n        s.clearcoat = _9649;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9662;\n    if (pud > 0.0)\n    {\n        _9662 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9662 = 0.0;\n    }\n    if (_9662 > 0.0)\n    {\n        float2 _9680 = fa_world_pos.xz + fa_weather_origin(_742);\n        float2 param_1 = _9680 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9680 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9713 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9662) * _9625;\n        if (_9713 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9713));\n            float _9728 = fast::clamp(_742.fa_weather2.x, 0.0, 1.0);\n            if (_9728 > 0.0)\n            {\n                float2 param_5 = _9680;\n                float param_6 = _9728;\n                float param_7 = fa_footprint;\n                float2 _9740 = fa_ripples(param_5, param_6, param_7, _742);\n                n += (float3(_9740.x, 0.0, _9740.y) * _9713);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9713));\n            s.metallic *= (1.0 - _9713);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9713);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9713);\n            s.clearcoat = fast::max(s.clearcoat, _9713);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_742.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9616 * 0.949999988079071044921875));\n    s.metallic *= _9625;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9616);\n    s.clearcoat *= _9625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _5394 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5402 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5405 = int(_5394);\n    int _5408 = int(_5402);\n    float _5418 = _5402 - float(_5408);\n    int _5472 = (_5405 * 9) + _5408;\n    int _5492 = ((_5405 + 1) * 9) + _5408;\n    return mix(mix(_5468[_5472], _5468[_5472 + 1], _5418), mix(_5468[_5492], _5468[_5492 + 1], _5418), _5394 - float(_5405));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11944 = false;\n    float _11945 = 1.0;\n    float _11946 = 1.0;\n    float _11947 = 1.0;\n    float _11948 = 0.0;\n    float _11949 = 0.0;\n    float _11950 = 0.0;\n    float _11951 = 0.0;\n    float _11953 = 1.0;\n    bool _11954 = false;\n    float3 _11955 = float3(0.0);\n    float _11956 = 1.0;\n    float _11957 = 1.0;\n    float _11958 = 1.0;\n    float _11959 = 0.0;\n    float _11960 = 0.0;\n    float3 _11961 = float3(1.0, 0.0, 0.0);\n    float3 _11962 = float3(0.0, 0.0, 1.0);\n    float _11963 = 1.0;\n    float _11964 = 1.0;\n    bool _11965 = false;\n    float _11966 = 0.0;\n    float3 _11967 = float3(1.0, 0.0, 0.0);\n    float _11968 = 0.0;\n    float _11969 = 0.0;\n    float3 _11970 = float3(1.0);\n    float _11971 = 0.0;\n    float _5552 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5556 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5561 = (_5552 != 1.0) || (_5556 != 1.5);\n    bool _5570;\n    if (!_5561)\n    {\n        _5570 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5570 = _5561;\n    }\n    if (_5570)\n    {\n        float _5578 = (_5556 - 1.0) / (_5556 + 1.0);\n        f0 = mix(fast::min(float3(_5578 * _5578) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5552, s.albedo, float3(metallic));\n        _11945 = mix(_5552, 1.0, metallic);\n        _11944 = true;\n    }\n    float _5605 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5605 > 0.0)\n    {\n        float _5613 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11948 = _5605;\n        _11949 = _5613;\n        float _5620 = _5613 * _5613;\n        _11950 = _5620;\n        _11951 = _5620 * _5620;\n        float _5632 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11953 = _5632;\n        _11946 = 1.0 - (_5605 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5632, 0.0, 1.0), 5.0))));\n        _11944 = true;\n    }\n    float3 _5651 = fast::max(s.sheen_color, float3(0.0));\n    float _5660 = fast::max(_5651.x, fast::max(_5651.y, _5651.z));\n    if (_5660 > 0.0)\n    {\n        float _5668 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11954 = true;\n        _11955 = _5651;\n        _11956 = _5668;\n        _11957 = _5668 * _5668;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5668;\n        float _5685 = fa_sheen_albedo(param, param_1);\n        _11959 = _5685;\n        _11958 = 1.0 - fast::min(_5660 * _5685, 1.0);\n        _11944 = true;\n    }\n    _11947 = _11946 * _11958;\n    float _5704 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5704 != 0.0)\n    {\n        float3 _5719 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5719;\n        if (dot(_5719, _5719) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5735 = t;\n        float3 _5736 = fast::normalize(_5735);\n        t = _5736;\n        float3 _5761 = fast::normalize((_5736 * cos(s.anisotropy_rotation)) + ((cross(n, _5736) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11961 = _5761;\n        _11962 = cross(n, _5761);\n        float _5771 = roughness * roughness;\n        float _5777 = mix(_5771, 1.0, _5704 * _5704);\n        bool _5779 = _5704 > 0.0;\n        _11963 = _5779 ? _5777 : _5771;\n        _11964 = _5779 ? _5771 : _5777;\n        _11960 = _5704;\n        _11944 = true;\n    }\n    float _5796 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5796 > 0.0)\n    {\n        float3 _5811 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5811;\n        if (dot(_5811, _5811) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5826 = t_1;\n        float3 _5827 = fast::normalize(_5826);\n        t_1 = _5827;\n        float3 _5836 = cross(n, _5827) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11967 = fast::normalize((t_1 * s.hair_flow.x) + (_5836 * s.hair_flow.y));\n        }\n        else\n        {\n            _11967 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5836 * sin(s.anisotropy_rotation)));\n        }\n        _11965 = true;\n        _11966 = _5796;\n        _11968 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11969 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11970 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11971 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5796;\n        _11944 = true;\n    }\n    return FaLayers{ short(_11944), _11945, _11946, _11947, _11948, _11949, _11950, _11951, i.world_normal, _11953, short(_11954), _11955, _11956, _11957, _11958, _11959, _11960, _11961, _11962, _11963, _11964, short(_11965), _11966, _11967, _11968, _11969, _11970, _11971 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _742, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_742.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4549 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4549;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _742)\n{\n    return 1.0 + (3.0 * fast::clamp(_742.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _742, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5205 = (1.0 - _742.fa_rpa_tile.w) - _742.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5210 = _742.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5205 > 0.0005000000237487256526947021484375)\n    {\n        if (_5210)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _742.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _742, fa_env_smp, fa_probe_atlas) * _5205;\n            }\n        }\n        else\n        {\n            amb = _742.fa_ambient.xyz * _5205;\n        }\n    }\n    bool _5261 = _742.fa_rpa_tile.w > 0.0;\n    if (_5261)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _742.fa_rpa_tile.xy;\n            float param_4 = _742.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _742, fa_env_smp, fa_probe_atlas) * _742.fa_rpa_tile.w);\n        }\n    }\n    bool _5292 = _742.fa_rpb_tile.w > 0.0;\n    if (_5292)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _742.fa_rpb_tile.xy;\n            float param_7 = _742.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _742, fa_env_smp, fa_probe_atlas) * _742.fa_rpb_tile.w);\n        }\n    }\n    if ((_5210 || _5261) || _5292)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_742);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4569 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4572 = _4569.x;\n    float _4574 = _4569.z;\n    float2 e = float2(_4572, _4574);\n    if (_4569.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4574)) * ((_4572 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4572)) * ((_4574 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9829 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9834 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9839 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9844 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9847 = _9844.z < 0.5;\n    bool _9855;\n    if (!_9847)\n    {\n        _9855 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9855 = _9847;\n    }\n    if (_9855)\n    {\n        return float3(0.0);\n    }\n    float _9862 = fast::max(_9829.w, 9.9999997473787516355514526367188e-05);\n    float3 _9865 = _9834.xyz;\n    float3 _9869 = _9829.xyz;\n    float3 _9873 = (fa_world_pos - _9869) / float3(_9862);\n    float3 _9882 = fast::min(_9873 + float3(0.5), (_9865 - float3(0.5)) - _9873);\n    float _9891 = fast::min(_9882.x, fast::min(_9882.y, _9882.z));\n    if (!(_9891 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9906 = _9865 - float3(1.0);\n    float3 _9907 = fast::clamp(_9873, float3(0.0), _9906);\n    float3 _9915 = fast::min(floor(_9907), fast::max(_9865 - float3(2.0), float3(0.0)));\n    float3 _9919 = _9907 - _9915;\n    float3 _9930 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9862));\n    int _9935 = int(_9839.y + 0.5);\n    float _9940 = 0.3257350027561187744140625 * n.y;\n    float _9944 = 0.3257350027561187744140625 * n.z;\n    float _9948 = 0.3257350027561187744140625 * n.x;\n    float _9955 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9962 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9971 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9978 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9991 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9998 = 8 + int(_9844.w);\n    float _10025;\n    float _10038;\n    float _10052;\n    for (int k = 0; k < _9998; k++)\n    {\n        float _10011 = float(k & 1);\n        float _10015 = float((k >> 1) & 1);\n        float _10019 = float((k >> 2) & 1);\n        if (_10011 > 0.5)\n        {\n            _10025 = _9919.x;\n        }\n        else\n        {\n            _10025 = 1.0 - _9919.x;\n        }\n        if (_10015 > 0.5)\n        {\n            _10038 = _9919.y;\n        }\n        else\n        {\n            _10038 = 1.0 - _9919.y;\n        }\n        if (_10019 > 0.5)\n        {\n            _10052 = _9919.z;\n        }\n        else\n        {\n            _10052 = 1.0 - _9919.z;\n        }\n        float _10062 = (_10025 * _10038) * _10052;\n        if (!(_10062 > 0.0))\n        {\n            continue;\n        }\n        float3 _10075 = fast::min(_9915 + float3(_10011, _10015, _10019), _9906);\n        int _10095 = int(((_9839.x + _10075.x) + (_9834.x * (_10075.y + (_9834.y * _10075.z)))) + 0.5);\n        float2 _10110 = float2(float(_10095 % _9935) * 10.0, 1024.0 + (float(_10095 / _9935) * 11.0));\n        float2 param_4 = _10110 + float2(9.5, 10.5);\n        float4 _10118 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _10121 = _10118.y < 0.5;\n        bool _10130;\n        if (!_10121)\n        {\n            _10130 = _10118.x > _9844.y;\n        }\n        else\n        {\n            _10130 = _10121;\n        }\n        if (_10130)\n        {\n            continue;\n        }\n        float3 _10142 = _9930 - (_9869 + (_10075 * _9862));\n        float _10145 = length(_10142);\n        float3 _10151 = _10142 / float3(fast::max(_10145, 9.9999997473787516355514526367188e-05));\n        float _10161 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_10151, n) + 1.0) * 0.5);\n        float w = _10062 * (_10161 * _10161);\n        float3 param_5 = _10151;\n        float2 param_6 = (_10110 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _10180 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _10187 = _10145 / fast::max(_9839.z, 9.9999997473787516355514526367188e-05);\n        float _10190 = _10180.x;\n        if (_10187 > _10190)\n        {\n            float _10203 = fast::max(_10180.y - (_10190 * _10190), 0.0);\n            float _10208 = _10187 - _10190;\n            float _10217 = _10203 / fast::max(_10203 + (_10208 * _10208), 9.9999999600419720025001879548654e-13);\n            w *= ((_10217 * _10217) * _10217);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _10110 + float2(0.5, 10.5);\n        float2 param_8 = _10110 + float2(1.5, 10.5);\n        float2 param_9 = _10110 + float2(2.5, 10.5);\n        float2 param_10 = _10110 + float2(3.5, 10.5);\n        float2 param_11 = _10110 + float2(4.5, 10.5);\n        float2 param_12 = _10110 + float2(5.5, 10.5);\n        float2 param_13 = _10110 + float2(6.5, 10.5);\n        float2 param_14 = _10110 + float2(7.5, 10.5);\n        float2 param_15 = _10110 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9940)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9944)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9948)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9955)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9962)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9971)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9978)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9991)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9891 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10341;\n    if (_742.fa_gi.z > 0.5)\n    {\n        _10341 = _9844.x;\n    }\n    else\n    {\n        _10341 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9839.w * _10341);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _10362 = _742.fa_stereo_px.x > 0.0;\n    bool _10370;\n    if (_10362)\n    {\n        _10370 = gl_FragCoord.x >= _742.fa_stereo_px.x;\n    }\n    else\n    {\n        _10370 = _10362;\n    }\n    float4 _10371;\n    if (_10370)\n    {\n        _10371 = _742.fa_camera_pos_r;\n    }\n    else\n    {\n        _10371 = _742.fa_camera_pos;\n    }\n    float3 _10383 = fast::normalize(_10371.xyz - fa_world_pos);\n    int _10388 = int(_742.fa_gi.x + 0.5);\n    int _10393 = int(_742.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10393) && (k < 8); k++)\n    {\n        int param = _10388 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10383;\n        float3 _10418 = fa_gi_grid(param, param_1, param_2, param_3, _742, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _10423 = param_3 * left;\n        acc += (_10418 * _10423);\n        left -= _10423;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_742.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10452 = fa_gi_light(param, param_1, _742, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _10452;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _742, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_742.fa_gi_px.x > 0.5)\n    {\n        float4 _10494 = float4(fa_world_pos, 1.0);\n        float2 _10513 = float2(dot(_742.fa_ct_vpx, _10494), dot(_742.fa_ct_vpy, _10494)) / float2(fast::max(dot(_742.fa_ct_vpw, _10494), 9.9999997473787516355514526367188e-05));\n        float _10522;\n        if (_742.fa_ct_a.y > 0.5)\n        {\n            _10522 = (_10513.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10522 = 0.5 - (_10513.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_10513.x * 0.5) + 0.5, _10522) * _742.fa_ct_a.zw), int2(0), int2(_742.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_742.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _742.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _742, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_742.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _742, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_742.fa_cl_info.x) + int(_742.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _742, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _742)\n{\n    return li * ((_742.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _742) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _7405;\n    if (fa_lm.z > 0.5)\n    {\n        _7405 = 0.0;\n    }\n    else\n    {\n        _7405 = 1.0 - fast::clamp(_742.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _7416 = _7405 < 1.0;\n    bool _7422;\n    if (_7416)\n    {\n        int param = li;\n        _7422 = fa_light_baked(param, _742, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _7422 = _7416;\n    }\n    return _7422 ? _7405 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _742) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _742);\n    float3 _7643 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _7649;\n    if (fa_light_type(param_2, _742, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _7649 = fast::normalize(_7643);\n    }\n    else\n    {\n        _7649 = fast::normalize(_7643 - world_pos);\n    }\n    float3 _7664;\n    if (dot(gn, _7649) < 0.0)\n    {\n        _7664 = -gn;\n    }\n    else\n    {\n        _7664 = gn;\n    }\n    return _7664;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _928 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _941 = (c - (ru * hx)) - p;\n        float3 _947 = ru * (2.0 * hx);\n        float _953 = fast::max(dot(_947, _947), 9.9999999392252902907785028219223e-09);\n        float _957 = dot(_941, _947);\n        float t = fast::clamp((-_957) / _953, 0.0, 1.0);\n        if (_928)\n        {\n            float _972 = dot(r, _947);\n            float _978 = _953 - (_972 * _972);\n            if (abs(_978) > (9.9999997473787516355514526367188e-06 * _953))\n            {\n                t = fast::clamp(((dot(r, _941) * _972) - _957) / _978, 0.0, 1.0);\n            }\n        }\n        return (p + _941) + (_947 * t);\n    }\n    float3 q = p;\n    float _1010 = dot(r, axis);\n    bool _1018;\n    if (_928)\n    {\n        _1018 = abs(_1010) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1018 = _928;\n    }\n    if (_1018)\n    {\n        float _1028 = dot(c - p, axis) / _1010;\n        if (_1028 > 0.0)\n        {\n            q = p + (r * _1028);\n        }\n    }\n    float3 _1041 = q - c;\n    float2 xy = float2(dot(_1041, ru), dot(_1041, uu));\n    if (shape > 0.5)\n    {\n        float _1056 = length(xy);\n        if (_1056 > hx)\n        {\n            xy *= (hx / _1056);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _692 = abs(d);\n    float _694 = _692.x;\n    float _696 = _692.y;\n    bool _697 = _694 >= _696;\n    bool _705;\n    if (_697)\n    {\n        _705 = _694 >= _692.z;\n    }\n    else\n    {\n        _705 = _697;\n    }\n    int _706;\n    if (_705)\n    {\n        _706 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _719;\n        if (_696 >= _692.z)\n        {\n            _719 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _719 = (d.z > 0.0) ? 4 : 5;\n        }\n        _706 = _719;\n    }\n    return _706;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _848 = dot(d, right);\n    float _852 = dot(d, up);\n    float _863;\n    if (((_848 * _848) + (_852 * _852)) > 1.0000000133514319600180897396058e-10)\n    {\n        _863 = precise::atan2(_852, _848) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _863 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_863 - floor(_863)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1094 = fa_light_base(param, _742);\n    bool _1098 = _742.fa_ambient.w > 4.5;\n    int param_1 = _1094;\n    float4 _1102 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1094 + 1;\n    float4 _1107 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1110 = _1107.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1120 = _1098 && (_1110 > 2.5);\n    fa_light_is_area = _1120;\n    bool _1122 = _1110 < 0.5;\n    float3 l;\n    if (_1122)\n    {\n        l = fast::normalize(_1102.xyz);\n        if (_1098)\n        {\n            int param_3 = _1094 + 6;\n            float4 _1136 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1136.z > 0.5)\n            {\n                int param_4 = _1094 + 4;\n                float4 _1146 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1094 + 5;\n                float4 _1151 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1136.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1146.xyz) * _1146.w, (-dot(world_pos, _1151.xyz)) * _1151.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1181 = _1102.xyz;\n        float3 _1183 = _1181 - world_pos;\n        float3 to_light = _1183;\n        float _1186 = length(_1183);\n        float reach = _1186;\n        bool front = true;\n        if (_1120)\n        {\n            int param_8 = _1094 + 7;\n            reach = fast::max(_1186 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1094 + 4;\n            float4 _1210 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1094 + 5;\n            float4 _1215 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1094 + 6;\n            float4 _1220 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1221 = _1220.w;\n            int param_12 = _1094 + 2;\n            float3 _1228 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1230 = _1221 > 1.5;\n            bool _1238;\n            if (!_1230)\n            {\n                _1238 = dot(_1228, to_light) < 0.0;\n            }\n            else\n            {\n                _1238 = _1230;\n            }\n            front = _1238;\n            float3 r = float3(0.0);\n            bool _1245 = _742.fa_stereo_px.x > 0.0;\n            bool _1256;\n            if (_1245)\n            {\n                _1256 = gl_FragCoord.x >= _742.fa_stereo_px.x;\n            }\n            else\n            {\n                _1256 = _1245;\n            }\n            float4 _1257;\n            if (_1256)\n            {\n                _1257 = _742.fa_camera_pos_r;\n            }\n            else\n            {\n                _1257 = _742.fa_camera_pos;\n            }\n            float3 _1270 = _1257.xyz - world_pos;\n            bool _1274 = dot(n, n) > 0.5;\n            bool _1282;\n            if (_1274)\n            {\n                _1282 = dot(_1270, _1270) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1282 = _1274;\n            }\n            if (_1282)\n            {\n                r = reflect(-fast::normalize(_1270), fast::normalize(n));\n            }\n            float3 param_13 = _1181;\n            float3 param_14 = _1228;\n            float3 param_15 = _1210.xyz;\n            float3 param_16 = _1215.xyz;\n            float param_17 = _1210.w;\n            float param_18 = _1215.w;\n            float param_19 = _1221;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1318 = length(to_light);\n        dist = _1318;\n        l = to_light / float3(fast::max(_1318, 9.9999997473787516355514526367188e-05));\n        float _1332 = reach / fast::max(_1102.w, 0.001000000047497451305389404296875);\n        float _1338 = fast::clamp(1.0 - (_1332 * _1332), 0.0, 1.0);\n        float _1340;\n        if (front)\n        {\n            _1340 = _1338 * _1338;\n        }\n        else\n        {\n            _1340 = 0.0;\n        }\n        atten = _1340;\n        bool _1351 = _1110 < 2.5;\n        if ((_1110 > 1.5) && _1351)\n        {\n            int param_22 = _1094 + 2;\n            float4 _1359 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1369 = _1359.w;\n            int param_23 = _1094 + 3;\n            float4 _1374 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1375 = _1374.x;\n            float cos_inner = _1375;\n            if (_1375 > 1.5)\n            {\n                cos_inner = mix(_1369, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1369, cos_inner, dot(-l, fast::normalize(_1359.xyz)));\n        }\n        if (_1098 && (_1110 < 1.5))\n        {\n            int param_24 = _1094 + 6;\n            float4 _1399 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1399.z > 0.5)\n            {\n                float3 _1407 = -to_light;\n                int param_25 = _1094 + 4;\n                int param_26 = _1094 + 5;\n                float3 _1421 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1425 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1434 = float3(dot(_1407, _1421), dot(_1407, _1425), dot(_1407, cross(_1421, _1425)));\n                float3 param_27 = _1434;\n                int _1438 = fa_cube_face(param_27);\n                int param_28 = _1438;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1465 = float2(dot(_1434, cross(param_29, param_30)), dot(_1434, param_30)) / float2(fast::max(dot(_1434, param_29), 9.9999997473787516355514526367188e-05));\n                int _1469 = _1438 / 3;\n                float2 param_31 = _1399.xy + (float2(float(_1438 - (_1469 * 3)), float(_1469)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1465.x), 0.5 - (0.5 * _1465.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1094 + 7;\n            float4 _1499 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1499.z > 0.5)\n            {\n                int param_34 = _1094 + 2;\n                int param_35 = _1094 + 4;\n                int param_36 = _1094 + 5;\n                float2 param_37 = _1499.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1098 && _1351)\n            {\n                int param_42 = _1094 + 6;\n                float4 _1546 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1094 + 7;\n                float4 _1551 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1554 = _1546.z > 0.5;\n                bool _1561;\n                if (!_1554)\n                {\n                    _1561 = _1551.z > 0.5;\n                }\n                else\n                {\n                    _1561 = _1554;\n                }\n                if (_1561)\n                {\n                    int param_44 = _1094 + 2;\n                    float4 _1568 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1572 = fast::normalize(_1568.xyz);\n                    int param_45 = _1094 + 4;\n                    float4 _1577 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1094 + 5;\n                    float4 _1582 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1554)\n                    {\n                        float3 _1590 = -to_light;\n                        float _1597 = _1568.w;\n                        float _1613 = 0.5 / fast::max(dot(_1590, _1572) * (sqrt(fast::max(1.0 - (_1597 * _1597), 0.0)) / fast::max(_1597, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1546.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1590, _1577.xyz) * _1613), 0.5 - (dot(_1590, _1582.xyz) * _1613));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1551.z > 0.5)\n                    {\n                        float2 param_49 = _1551.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1572;\n                        float3 param_52 = _1577.xyz;\n                        float3 param_53 = _1582.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11932 = _1107.xyz * atten;\n    if (_1098)\n    {\n        _11932 *= fa_light_tint;\n    }\n    int _1682;\n    if (_1122)\n    {\n        _1682 = 0;\n    }\n    else\n    {\n        _1682 = ((_1110 > 1.5) && (_1110 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11932, atten, 1.0, dist, _1682 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2436)\n{\n    float _2426;\n    if (i == 0)\n    {\n        _2426 = _2436.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2442;\n        if (i == 1)\n        {\n            _2442 = _2436.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2450;\n            if (i == 2)\n            {\n                _2450 = _2436.fa_shadow_split.z;\n            }\n            else\n            {\n                _2450 = _2436.fa_shadow_split.w;\n            }\n            _2442 = _2450;\n        }\n        _2426 = _2442;\n    }\n    return _2426;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2483 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2487;\n    if (conv.x < 0.5)\n    {\n        _2487 = _2483;\n    }\n    else\n    {\n        _2487 = (conv.y * conv.z) / (conv.z - (_2483 * (conv.z - conv.y)));\n    }\n    return _2487;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _742, thread float4& gl_FragCoord)\n{\n    float _2387;\n    if (gl_FragCoord.x >= _742.fa_stereo_px.x)\n    {\n        _2387 = _742.fa_stereo_px.x;\n    }\n    else\n    {\n        _2387 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2387, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _742, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2436, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2533 = fa_shadow_noise(_742, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2539 = float2(cos(_2533), sin(_2533));\n    float2 dir = _2539;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2548;\n        if (k < 0.0)\n        {\n            _2548 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2548 = k;\n        }\n        float _2567 = fast::clamp((_2548 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2586 = sqrt((float(i) + 0.5) * 0.0625) * _2567;\n            float2 param_3 = uv + (dir * (_2436.fa_shadow_bias.zw * _2586));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2600 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2600 < (zr - (_2586 * plane)))\n            {\n                sum += _2600;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2628 = sum / cnt;\n        float _2638;\n        if (k < 0.0)\n        {\n            _2638 = (-k) / fast::max(_2628, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2638 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2628, 0.0) * unit) * _2638) / texel_m, 1.5, 16.0);\n        dir = _2539;\n    }\n    float lit = 0.0;\n    int _2664 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2664; i_1++)\n    {\n        float _2683 = sqrt((float(i_1) + 0.5) / float(_2664)) * radius;\n        float2 param_7 = uv + (dir * (_2436.fa_shadow_bias.zw * _2683));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2683 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2664);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _742, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2436, texture2d<float> fa_shadow_tex)\n{\n    float _2729 = fast::max(_2436.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2734 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2740 = sqrt(1.0 - (_2734 * _2734));\n    float _2748 = fast::min(_2740 / fast::max(_2734, 0.20000000298023223876953125), 4.0);\n    float _2753;\n    if (_2436.fa_shadow_bias.y > 0.0)\n    {\n        _2753 = _2436.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2753 = 1.5 * _2436.fa_shadow_info[ci].x;\n    }\n    float4 _2778 = _2436.fa_shadow_mat[ci] * float4(world + (n * (_2753 * _2740)), 1.0);\n    float _2785 = _2778.x;\n    bool _2788 = _2785 < _2436.fa_shadow_rect[ci].x;\n    bool _2797;\n    if (!_2788)\n    {\n        _2797 = _2785 > _2436.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2797 = _2788;\n    }\n    bool _2806;\n    if (!_2797)\n    {\n        _2806 = _2778.y < _2436.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2806 = _2797;\n    }\n    bool _2815;\n    if (!_2806)\n    {\n        _2815 = _2778.y > _2436.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2815 = _2806;\n    }\n    bool _2822;\n    if (!_2815)\n    {\n        _2822 = _2778.z > 1.0;\n    }\n    else\n    {\n        _2822 = _2815;\n    }\n    if (_2822)\n    {\n        return -1.0;\n    }\n    float _2830;\n    if (_2436.fa_shadow_bias.x > 0.0)\n    {\n        _2830 = _2436.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2830 = 1.5 * _2436.fa_shadow_info[ci].x;\n    }\n    float2 param = _2778.xy;\n    float4 param_1 = _2436.fa_shadow_rect[ci];\n    float param_2 = _2778.z - ((_2830 * (1.0 + (0.5 * _2748))) / _2729);\n    float param_3 = _2436.fa_shadow_info[ci].x;\n    float param_4 = _2729;\n    float param_5 = _2729 * 0.25;\n    float param_6 = ((_2436.fa_shadow_info[ci].x * fast::min(_2748, 3.0)) * 0.5) / _2729;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2436.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2436.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _742, fa_shadow_smp, gl_FragCoord, _2436, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _742, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2436, texture2d<float> fa_shadow_tex)\n{\n    if (_742.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3208 = int(_2436.fa_shadow_cfg.x + 0.5);\n    if (_3208 < 1)\n    {\n        return 1.0;\n    }\n    float _3223 = dot(world - _2436.fa_shadow_eye.xyz, _2436.fa_shadow_fwd.xyz);\n    int param = _3208 - 1;\n    if (_3223 > fa_shadow_split_at(param, _2436))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3235 = _3208 > 1;\n    bool _3242;\n    if (_3235)\n    {\n        _3242 = _3223 > _2436.fa_shadow_split.x;\n    }\n    else\n    {\n        _3242 = _3235;\n    }\n    if (_3242)\n    {\n        ci = 1;\n    }\n    bool _3246 = _3208 > 2;\n    bool _3253;\n    if (_3246)\n    {\n        _3253 = _3223 > _2436.fa_shadow_split.y;\n    }\n    else\n    {\n        _3253 = _3246;\n    }\n    if (_3253)\n    {\n        ci = 2;\n    }\n    bool _3257 = _3208 > 3;\n    bool _3264;\n    if (_3257)\n    {\n        _3264 = _3223 > _2436.fa_shadow_split.z;\n    }\n    else\n    {\n        _3264 = _3257;\n    }\n    if (_3264)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3275 = min(_3208, 4);\n    float _3316;\n    for (int c = ci; c < _3275; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3295 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _742, fa_shadow_smp, gl_FragCoord, _2436, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3295;\n            break;\n        }\n        if (_3295 < 0.0)\n        {\n            continue;\n        }\n        s = _3295;\n        ci = c;\n        if (_2436.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3316 = fa_shadow_split_at(param_5, _2436);\n            }\n            else\n            {\n                _3316 = _2436.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3335 = _2436.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2436) - _3316, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3223 - (fa_shadow_split_at(param_7, _2436) - _3335)) / _3335, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3367;\n        if ((ci + 1) < _3208)\n        {\n            _3367 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3367 = 1.0;\n        }\n        s = mix(s, _3367, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _742, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2436, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _3493 = _742.fa_ct_b.y > 0.5;\n    bool _3499;\n    if (_3493)\n    {\n        _3499 = _742.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3499 = _3493;\n    }\n    if (_3499)\n    {\n        float _3513 = dot(_742.fa_ct_fwd.xyz, fa_world_pos) + _742.fa_ct_fwd.w;\n        float4 _3521 = float4(fa_world_pos, 1.0);\n        float _3527 = dot(_742.fa_ct_vpw, _3521);\n        if (_3527 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3546 = float2(dot(_742.fa_ct_vpx, _3521), dot(_742.fa_ct_vpy, _3521)) / float2(_3527);\n            float _3551 = (_3546.x * 0.5) + 0.5;\n            float _3555;\n            if (_742.fa_ct_a.y > 0.5)\n            {\n                _3555 = (_3546.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3555 = 0.5 - (_3546.y * 0.5);\n            }\n            bool _3571 = _3551 >= 0.0;\n            bool _3577;\n            if (_3571)\n            {\n                _3577 = _3551 < 1.0;\n            }\n            else\n            {\n                _3577 = _3571;\n            }\n            bool _3583;\n            if (_3577)\n            {\n                _3583 = _3555 >= 0.0;\n            }\n            else\n            {\n                _3583 = _3577;\n            }\n            bool _3589;\n            if (_3583)\n            {\n                _3589 = _3555 < 1.0;\n            }\n            else\n            {\n                _3589 = _3583;\n            }\n            if (_3589)\n            {\n                int2 _3605 = clamp(int2(float2(_3551, _3555) * _742.fa_ct_a.zw), int2(0), int2(_742.fa_ct_a.zw) - int2(1));\n                float4 _3613 = fa_screen_tex.read(uint2(_3605), 0);\n                bool _3616 = _3613.w > 0.5;\n                bool _3632;\n                if (_3616)\n                {\n                    _3632 = abs(_3513 - _3613.x) <= (((0.00200000009499490261077880859375 * _3513) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3632 = _3616;\n                }\n                if (_3632)\n                {\n                    rt_hit = true;\n                    rt_vis = _3613.y;\n                    if (_742.fa_ct_b.y > 1.5)\n                    {\n                        float4 _3652 = fa_screen_tex.read(uint2((_3605 + int2(int(_742.fa_ct_a.z), 0))), 0);\n                        float _3653 = _3652.x;\n                        if (_3653 < 16777214.0)\n                        {\n                            float param = _3653;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3666 = _742.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _3666)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3, _742, fa_shadow_smp, gl_FragCoord, _2436, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3684;\n        if (_3666)\n        {\n            _3684 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3684 = rt_vis;\n        }\n        return _3684;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _3702 = clamp(p, int2(0), size - int2(1));\n    float4 _3709 = fa_screen_tex.read(uint2(_3702), 0);\n    bool _3712 = _3709.w > 0.5;\n    bool _3722;\n    if (_3712)\n    {\n        _3722 = abs(d - _3709.x) <= tol;\n    }\n    else\n    {\n        _3722 = _3712;\n    }\n    if (_3722)\n    {\n        best = fast::min(best, mod(floor(_3709.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3702;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2436, texture2d<float> fa_shadow_tex)\n{\n    bool _2888 = _742.fa_pbr.z < 0.5;\n    bool _2895;\n    if (!_2888)\n    {\n        _2895 = _2436.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2895 = _2888;\n    }\n    if (_2895)\n    {\n        return 1.0;\n    }\n    int param = (int(_2436.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2908 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2909 = _2908.x;\n    if (_2909 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2918 = int(_2909 + 0.5);\n    int param_1 = _2918;\n    float4 _2922 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2918 + 1;\n    float4 _2927 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2930 = _2922.y;\n    if (_2930 > 0.0)\n    {\n        float _2947 = 1.0 - smoothstep(0.75 * _2930, _2930, length(world - _2436.fa_shadow_eye.xyz));\n        fade = _2947;\n        if (_2947 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2922.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2971 = (_2918 + 2) + (face * 6);\n    int param_4 = _2971;\n    int param_5 = _2971 + 1;\n    int param_6 = _2971 + 3;\n    float4 _2985 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2971 + 4;\n    float4 _2990 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2971 + 5;\n    float4 _2995 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _3007 = _2995.x * fast::max(dot(_2985, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3012 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3035 = fast::clamp(dot(n, _2985.xyz), -1.0, 1.0);\n    float _3054 = fast::min(sqrt(1.0 - (_3035 * _3035)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2985, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3057 = _2927.y;\n    float _3059;\n    if (_3057 > 0.0)\n    {\n        _3059 = _3057;\n    }\n    else\n    {\n        _3059 = 1.5 * _3007;\n    }\n    float4 _3079 = float4(world + (n * (_3059 * sqrt(1.0 - (_3012 * _3012)))), 1.0);\n    float _3083 = dot(_2985, _3079);\n    float _3086 = _2995.y;\n    if (_3083 < _3086)\n    {\n        return 1.0;\n    }\n    float2 _3101 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3079), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3079)) / float2(_3083);\n    float _3103 = _3101.x;\n    bool _3106 = _3103 < _2990.x;\n    bool _3115;\n    if (!_3106)\n    {\n        _3115 = _3103 > _2990.z;\n    }\n    else\n    {\n        _3115 = _3106;\n    }\n    bool _3124;\n    if (!_3115)\n    {\n        _3124 = _3101.y < _2990.y;\n    }\n    else\n    {\n        _3124 = _3115;\n    }\n    bool _3133;\n    if (!_3124)\n    {\n        _3133 = _3101.y > _2990.w;\n    }\n    else\n    {\n        _3133 = _3124;\n    }\n    if (_3133)\n    {\n        return 1.0;\n    }\n    float _3139 = _2927.x;\n    float _3141;\n    if (_3139 > 0.0)\n    {\n        _3141 = _3139;\n    }\n    else\n    {\n        _3141 = 1.5 * _3007;\n    }\n    float2 param_9 = _3101;\n    float4 param_10 = _2990;\n    float param_11 = _3083 - (_3141 * (1.0 + (0.5 * _3054)));\n    float param_12 = _3007;\n    float param_13 = 1.0;\n    float param_14 = _2995.z * 0.25;\n    float param_15 = (_3007 * fast::min(_3054, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3086, _2995.z);\n    int param_17 = int(_2922.z + 0.5);\n    float param_18 = _2922.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _742, fa_shadow_smp, gl_FragCoord, _2436, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2436, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _4086 = _742.fa_ct_b.w > 0.5;\n    bool _4092;\n    if (_4086)\n    {\n        _4092 = _742.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4092 = _4086;\n    }\n    bool _4098;\n    if (_4092)\n    {\n        _4098 = _2436.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _4098 = _4092;\n    }\n    if (_4098)\n    {\n        int param = (int(_2436.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _4110 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _4111 = _4110.z;\n        if (_4111 > 0.5)\n        {\n            traced = true;\n            float _4124 = dot(_742.fa_ct_fwd.xyz, world) + _742.fa_ct_fwd.w;\n            float _4130 = ((0.00200000009499490261077880859375 * _4124) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _4136 = float4(world, 1.0);\n            float _4141 = dot(_742.fa_ct_vpw, _4136);\n            if (_4141 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _4158 = float2(dot(_742.fa_ct_vpx, _4136), dot(_742.fa_ct_vpy, _4136)) / float2(_4141);\n                float _4163 = (_4158.x * 0.5) + 0.5;\n                float _4167;\n                if (_742.fa_ct_a.y > 0.5)\n                {\n                    _4167 = (_4158.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4167 = 0.5 - (_4158.y * 0.5);\n                }\n                bool _4183 = _4163 >= 0.0;\n                bool _4189;\n                if (_4183)\n                {\n                    _4189 = _4163 < 1.0;\n                }\n                else\n                {\n                    _4189 = _4183;\n                }\n                bool _4195;\n                if (_4189)\n                {\n                    _4195 = _4167 >= 0.0;\n                }\n                else\n                {\n                    _4195 = _4189;\n                }\n                bool _4201;\n                if (_4195)\n                {\n                    _4201 = _4167 < 1.0;\n                }\n                else\n                {\n                    _4201 = _4195;\n                }\n                if (_4201)\n                {\n                    int2 _4208 = int2(_742.fa_ct_a.zw);\n                    int2 _4219 = clamp(int2(float2(_4163, _4167) * _742.fa_ct_a.zw), int2(0), _4208 - int2(1));\n                    bool _4222 = _4111 < 1.5;\n                    float _4223;\n                    if (_4222)\n                    {\n                        _4223 = 1.0;\n                    }\n                    else\n                    {\n                        _4223 = (_4111 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _4237 = fa_screen_tex.read(uint2(_4219), 0);\n                    bool _4240 = _4237.w > 0.5;\n                    bool _4250;\n                    if (_4240)\n                    {\n                        _4250 = abs(_4124 - _4237.x) <= _4130;\n                    }\n                    else\n                    {\n                        _4250 = _4240;\n                    }\n                    if (_4250)\n                    {\n                        best = mod(floor(_4237.z / _4223), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _4219;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4219 + int2(-1);\n                        int2 param_2 = _4208;\n                        float param_3 = _4124;\n                        float param_4 = _4130;\n                        float param_5 = _4223;\n                        float param_6 = best;\n                        float _4275 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4275;\n                        int2 param_7 = _4219 + int2(0, -1);\n                        int2 param_8 = _4208;\n                        float param_9 = _4124;\n                        float param_10 = _4130;\n                        float param_11 = _4223;\n                        float param_12 = _4275;\n                        float _4289 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4289;\n                        int2 param_13 = _4219 + int2(1, -1);\n                        int2 param_14 = _4208;\n                        float param_15 = _4124;\n                        float param_16 = _4130;\n                        float param_17 = _4223;\n                        float param_18 = _4289;\n                        float _4303 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4303;\n                        int2 param_19 = _4219 + int2(-1, 0);\n                        int2 param_20 = _4208;\n                        float param_21 = _4124;\n                        float param_22 = _4130;\n                        float param_23 = _4223;\n                        float param_24 = _4303;\n                        float _4317 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4317;\n                        int2 param_25 = _4219 + int2(1, 0);\n                        int2 param_26 = _4208;\n                        float param_27 = _4124;\n                        float param_28 = _4130;\n                        float param_29 = _4223;\n                        float param_30 = _4317;\n                        float _4331 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4331;\n                        int2 param_31 = _4219 + int2(-1, 1);\n                        int2 param_32 = _4208;\n                        float param_33 = _4124;\n                        float param_34 = _4130;\n                        float param_35 = _4223;\n                        float param_36 = _4331;\n                        float _4345 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4345;\n                        int2 param_37 = _4219 + int2(0, 1);\n                        int2 param_38 = _4208;\n                        float param_39 = _4124;\n                        float param_40 = _4130;\n                        float param_41 = _4223;\n                        float param_42 = _4345;\n                        float _4359 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4359;\n                        int2 param_43 = _4219 + int2(1);\n                        int2 param_44 = _4208;\n                        float param_45 = _4124;\n                        float param_46 = _4130;\n                        float param_47 = _4223;\n                        float param_48 = _4359;\n                        float _4373 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4373;\n                    }\n                    if ((_742.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _4392 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_4208.x, 0))), 0);\n                        float _4396;\n                        if (_4222)\n                        {\n                            _4396 = _4392.y;\n                        }\n                        else\n                        {\n                            float _4404;\n                            if (_4111 < 2.5)\n                            {\n                                _4404 = _4392.z;\n                            }\n                            else\n                            {\n                                _4404 = _4392.w;\n                            }\n                            _4396 = _4404;\n                        }\n                        if (_4396 < 16777214.0)\n                        {\n                            float param_49 = _4396;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4423 = !traced;\n    bool _4430;\n    if (!_4423)\n    {\n        _4430 = _742.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4430 = _4423;\n    }\n    if (_4430)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, _742, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2436, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2436, texture2d<float> fa_screen_tex)\n{\n    bool _6581 = _742.fa_ct_a.x < 0.5;\n    bool _6588;\n    if (!_6581)\n    {\n        _6588 = _2436.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6588 = _6581;\n    }\n    if (_6588)\n    {\n        return 1.0;\n    }\n    int param = (int(_2436.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6601 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6602 = _6601.y;\n    float len = _6602;\n    if (_6602 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6612 = _742.fa_stereo_px.x > 0.0;\n    bool _6620;\n    if (_6612)\n    {\n        _6620 = gl_FragCoord.x >= _742.fa_stereo_px.x;\n    }\n    else\n    {\n        _6620 = _6612;\n    }\n    float4 _6621;\n    if (_6620)\n    {\n        _6621 = _742.fa_camera_pos_r;\n    }\n    else\n    {\n        _6621 = _742.fa_camera_pos;\n    }\n    float _6632 = length(world - _6621.xyz);\n    float _6641 = 1.0 - smoothstep(0.5 * _742.fa_ct_b.x, _742.fa_ct_b.x, _6632);\n    if (_6641 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6647 = len;\n    float _6650 = fast::min(_6647, 0.89999997615814208984375 * dist);\n    len = _6650;\n    float _6655 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6632);\n    float _6660 = _6655 + (0.5 * _6650);\n    float3 _6666 = world + (gn * _6655);\n    float _6668 = fa_shadow_noise(_742, gl_FragCoord);\n    float occ = 0.0;\n    float _6729;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6683 = (float(k) + _6668) * 0.083333335816860198974609375;\n        float3 _6691 = _6666 + (l * (_6683 * len));\n        float4 _6697 = float4(_6691, 1.0);\n        float _6702 = dot(_742.fa_ct_vpw, _6697);\n        if (_6702 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6720 = float2(dot(_742.fa_ct_vpx, _6697), dot(_742.fa_ct_vpy, _6697)) / float2(_6702);\n        float _6724 = _6720.x * 0.5;\n        float _6725 = _6724 + 0.5;\n        if (_742.fa_ct_a.y > 0.5)\n        {\n            _6729 = (_6720.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6729 = 0.5 - (_6720.y * 0.5);\n        }\n        bool _6745 = _6725 < 0.0;\n        bool _6752;\n        if (!_6745)\n        {\n            _6752 = _6725 >= 1.0;\n        }\n        else\n        {\n            _6752 = _6745;\n        }\n        bool _6759;\n        if (!_6752)\n        {\n            _6759 = _6729 < 0.0;\n        }\n        else\n        {\n            _6759 = _6752;\n        }\n        bool _6766;\n        if (!_6759)\n        {\n            _6766 = _6729 >= 1.0;\n        }\n        else\n        {\n            _6766 = _6759;\n        }\n        if (_6766)\n        {\n            break;\n        }\n        float4 _6790 = fa_screen_tex.read(uint2(clamp(int2(float2(_6725, _6729) * _742.fa_ct_a.zw), int2(0), int2(_742.fa_ct_a.zw) - int2(1))), 0);\n        if (_6790.w < 0.5)\n        {\n            continue;\n        }\n        float _6808 = (dot(_742.fa_ct_fwd.xyz, _6691) + _742.fa_ct_fwd.w) - _6790.x;\n        if ((_6808 > _6655) && (_6808 < _6660))\n        {\n            occ = fast::max(occ, (1.0 - (_6683 * _6683)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6725, 0.5 - _6724), fast::min(_6729, 1.0 - _6729))));\n        }\n    }\n    return 1.0 - (occ * _6641);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2436, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7489 = fa_baked_keep(param, _742, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7489 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _742, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7515 = fa_light_sample_n(param_2, param_3, param_4, _742, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _12015 = _7515.color;\n    float _12016 = _7515.attenuation;\n    float _12017 = _7515.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _7518 = _7515.type == 0;\n    if (_7518 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7515.direction;\n        float _7529 = fa_shadow_factor(param_5, param_6, fa_rt_slope, fa_rt_tint, _742, fa_shadow_smp, gl_FragCoord, _2436, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _12017 = _7529;\n        _12015 = (_12015 * _7529) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7542 = _7515.type != 0;\n        bool _7548;\n        if (_7542)\n        {\n            _7548 = _12016 > 0.0;\n        }\n        else\n        {\n            _7548 = _7542;\n        }\n        if (_7548)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _742);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7515.direction;\n            float _7567 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _742, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2436, fa_shadow_tex, fa_screen_tex);\n            _12017 = _7567;\n            _12015 = (_12015 * _7567) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7582 = _742.fa_ct_a.x > 0.5;\n    bool _7588;\n    if (_7582)\n    {\n        _7588 = _12016 > 0.0;\n    }\n    else\n    {\n        _7588 = _7582;\n    }\n    if (_7588)\n    {\n        float _7595;\n        if (_7518)\n        {\n            _7595 = 1000000000.0;\n        }\n        else\n        {\n            _7595 = _7515._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7515.direction;\n        float param_18 = _7595;\n        float _7613 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _742, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2436, fa_screen_tex);\n        _12017 *= _7613;\n        _12015 *= _7613;\n    }\n    float _7626 = _12016;\n    float _7627 = _7626 * _7489;\n    _12016 = _7627;\n    float3 _7631 = _12015;\n    float3 _7632 = _7631 * _7489;\n    _12015 = _7632;\n    return LightSample{ _7515.direction, _7632, _7627, _12017, _7515._distance, _7515.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7703 = v - (n * dot(v, n));\n    float3 t = _7703;\n    float _7707 = dot(_7703, _7703);\n    float l2 = _7707;\n    if (_7707 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7717;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7717 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7717 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7717;\n        l2 = dot(_7717, _7717);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _8104;\n    if ((j == 0) || (j == 7))\n    {\n        _8104 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8114;\n        if ((j == 3) || (j == 4))\n        {\n            _8114 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8114 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8104 = _8114;\n    }\n    float _8135;\n    if ((j == 1) || (j == 2))\n    {\n        _8135 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8144;\n        if ((j == 5) || (j == 6))\n        {\n            _8144 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8144 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8135 = _8144;\n    }\n    return (pc + (ex * _8104)) + (ey * _8135);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7752 = dot(a, a);\n    float _7756 = dot(b, b);\n    if ((_7752 < 1.0000000195414813782625560981111e-24) || (_7756 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7770 = a * rsqrt(_7752);\n    float3 _7775 = b * rsqrt(_7756);\n    float _7779 = dot(_7770, _7775);\n    float _7782 = abs(_7779);\n    float g = (((((((((((0.0416471660137176513671875 * _7782) - 0.1924748718738555908203125) * _7782) + 0.4179156124591827392578125) * _7782) - 0.616057217121124267578125) * _7782) + 0.777722418308258056640625) * _7782) - 0.999542415142059326171875) * _7782) + 1.570791721343994140625;\n    if (_7779 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7779 * _7779), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7770, _7775) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7839 = a.z > 0.0;\n    bool _7843 = b.z > 0.0;\n    if (_7839 && _7843)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7839 != _7843)\n        {\n            float3 _7878 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7878.z = 0.0;\n            if (_7839)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7878;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7878;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7878;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7878;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7927 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7953 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7979 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _8005 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7927;\n    float3 param_1 = _7953;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7953;\n    float3 param_7 = _7979;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7979;\n    float3 param_13 = _8005;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _8005;\n    float3 param_19 = _7927;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _8173 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _8191;\n    for (int k = 0; k < (2 * _8173); k++)\n    {\n        bool _8188 = k >= _8173;\n        if (_8188)\n        {\n            _8191 = k - _8173;\n        }\n        else\n        {\n            _8191 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8173 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8237 = 2 * _8191;\n            int param_4 = _8237 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8237 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8237 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_8188));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8285 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8188)\n        {\n            float2 _12298 = sum;\n            _12298.y = _12298.y + _8285;\n            sum = _12298;\n        }\n        else\n        {\n            float2 _12301 = sum;\n            _12301.x = _12301.x + _8285;\n            sum = _12301;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _8309 = fa_light_base(param, _742);\n    int param_1 = _8309;\n    int param_2 = _8309 + 1;\n    int param_3 = _8309 + 2;\n    int param_4 = _8309 + 4;\n    float4 _8331 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _8309 + 5;\n    float4 _8336 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _8309 + 6;\n    float4 _8341 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _8342 = _8341.w;\n    float3 _8347 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _8349 = _8342 < 1.5;\n    bool _8356;\n    if (_8349)\n    {\n        _8356 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _8347) >= 0.0;\n    }\n    else\n    {\n        _8356 = _8349;\n    }\n    if (_8356)\n    {\n        return float3(0.0);\n    }\n    bool _8365 = (_8342 > 0.5) && _8349;\n    float _8369 = _8365 ? 1.0539000034332275390625 : 1.0;\n    float3 _8372 = _8331.xyz;\n    float _8374 = _8331.w;\n    float3 _8380 = _8336.xyz;\n    float _8382 = _8336.w;\n    float3 up = _8380 * (_8382 * _8369);\n    float _8388;\n    if (_8365)\n    {\n        _8388 = (3.1415927410125732421875 * _8374) * _8374;\n    }\n    else\n    {\n        _8388 = (4.0 * _8374) * _8382;\n    }\n    if (_8342 > 1.5)\n    {\n        float3 _8414 = cross(_8372, -_8347);\n        float3 perp = _8414;\n        float _8418 = dot(_8414, _8414);\n        float3 _8421;\n        if (_8418 > 1.0000000133514319600180897396058e-10)\n        {\n            _8421 = perp * rsqrt(_8418);\n        }\n        else\n        {\n            _8421 = _8380;\n        }\n        perp = _8421;\n        up = _8421 * _8382;\n    }\n    float _8442 = fast::max(_8388, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8452 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8452;\n    float3 param_10 = n;\n    float3 param_11 = _8347;\n    float3 param_12 = _8452;\n    float3 param_13 = n;\n    float3 param_14 = _8372 * (_8374 * _8369);\n    float3 param_15 = _8452;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8483 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _8483;\n    float2 param_21 = _8483 + float2(64.0, 0.0);\n    float4 _8493 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _8342;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8505 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8505.x) + (((f0 * _8493.x) + ((float3(f90) - f0) * _8493.y)) * _8505.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_8347, _8347)) + _8442) / _8442) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _742) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _6192 = 1.0 / alpha;\n    return ((2.0 + _6192) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6192)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _6227 = fast::max(dot(L.nc, l), 0.0);\n    float _6233 = fast::max(dot(L.nc, h), 0.0);\n    float _6242 = ((_6233 * _6233) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6242) * _6242)) * (0.5 / fast::max(mix((2.0 * _6227) * L.coat_ndv, _6227 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6227)) * _6227;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _742, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8542;\n    if (bool(L.sheen_on))\n    {\n        _8542 = L.sheen_scale;\n    }\n    else\n    {\n        _8542 = 1.0;\n    }\n    float3 result = base * (L.keep * _8542);\n    float3 _8555 = fast::normalize(l + v);\n    int param = li;\n    float3 _8566 = fa_light_rgb(param, _742, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8575 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8555), 0.0);\n        float param_3 = _8575;\n        float param_4 = ndv;\n        result += ((L.sheen * _8566) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8575)) * _8575) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8555;\n        float param_8 = fast::max(dot(v, _8555), 0.0);\n        result += (_8566 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _6095 = tdh / at;\n    float _6099 = bdh / ab;\n    float _6111 = ((_6095 * _6095) + (_6099 * _6099)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6111) * _6111);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _6295 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6299 = fast::max(_6295 * 0.25, 1.0);\n    float _6321 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _6325 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6321) * powr(sqrt(fast::max(1.0 - (_6321 * _6321), 0.0)), _6295)) * (_6295 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6325) * powr(sqrt(fast::max(1.0 - (_6325 * _6325), 0.0)), _6299)) * (_6299 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _6372 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _6385 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6451 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6451) * _6451);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_6385 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6372);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6385;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6385 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6372, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6372));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _3743 = clamp(p, int2(0), size - int2(1));\n    float4 _3750 = fa_screen_tex.read(uint2(_3743), 0);\n    float _3756 = abs(d - _3750.x);\n    if ((_3750.w > 0.5) && (_3756 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3756;\n        fa_rt_many_px = _3743;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, constant fa_mesh_fs_params& _742, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3773 = float4(world, 1.0);\n    float2 _3792 = float2(dot(_742.fa_ct_vpx, _3773), dot(_742.fa_ct_vpy, _3773)) / float2(fast::max(dot(_742.fa_ct_vpw, _3773), 9.9999997473787516355514526367188e-05));\n    float _3801;\n    if (_742.fa_ct_a.y > 0.5)\n    {\n        _3801 = (_3792.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _3801 = 0.5 - (_3792.y * 0.5);\n    }\n    int2 _3819 = int2(_742.fa_ct_a.zw);\n    int2 _3830 = clamp(int2(float2((_3792.x * 0.5) + 0.5, _3801) * _742.fa_ct_a.zw), int2(0), _3819 - int2(1));\n    float _3839 = dot(_742.fa_ct_fwd.xyz, world) + _742.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _3830;\n    int2 param_1 = _3819;\n    float param_2 = _3839;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _3839)))\n    {\n        int2 param_3 = _3830 + int2(-1, 0);\n        int2 param_4 = _3819;\n        float param_5 = _3839;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_6 = _3830 + int2(1, 0);\n        int2 param_7 = _3819;\n        float param_8 = _3839;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_9 = _3830 + int2(0, -1);\n        int2 param_10 = _3819;\n        float param_11 = _3839;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_12 = _3830 + int2(0, 1);\n        int2 param_13 = _3819;\n        float param_14 = _3839;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_15 = _3830 + int2(-1);\n        int2 param_16 = _3819;\n        float param_17 = _3839;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_18 = _3830 + int2(1, -1);\n        int2 param_19 = _3819;\n        float param_20 = _3839;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_21 = _3830 + int2(-1, 1);\n        int2 param_22 = _3819;\n        float param_23 = _3839;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_24 = _3830 + int2(1);\n        int2 param_25 = _3819;\n        float param_26 = _3839;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _3830 + int2(-2, 0);\n        int2 param_28 = _3819;\n        float param_29 = _3839;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_30 = _3830 + int2(2, 0);\n        int2 param_31 = _3819;\n        float param_32 = _3839;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_33 = _3830 + int2(0, -2);\n        int2 param_34 = _3819;\n        float param_35 = _3839;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_36 = _3830 + int2(0, 2);\n        int2 param_37 = _3819;\n        float param_38 = _3839;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_39 = _3830 + int2(-2);\n        int2 param_40 = _3819;\n        float param_41 = _3839;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_42 = _3830 + int2(2, -2);\n        int2 param_43 = _3819;\n        float param_44 = _3839;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_45 = _3830 + int2(-2, 2);\n        int2 param_46 = _3819;\n        float param_47 = _3839;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_48 = _3830 + int2(2);\n        int2 param_49 = _3819;\n        float param_50 = _3839;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_51 = _3830 + int2(-3, 0);\n        int2 param_52 = _3819;\n        float param_53 = _3839;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_54 = _3830 + int2(3, 0);\n        int2 param_55 = _3819;\n        float param_56 = _3839;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_57 = _3830 + int2(0, -3);\n        int2 param_58 = _3819;\n        float param_59 = _3839;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_60 = _3830 + int2(0, 3);\n        int2 param_61 = _3819;\n        float param_62 = _3839;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _4054 = _3819.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _4054, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_4054, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _5358 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5361 = _5358.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_5361 * _5361, exp2((-9.27999973297119140625) * ndv)) * _5361) + _5358.y)) + _5358.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4789 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4796 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4803 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4809 = dot(bx.xyz, d);\n    float _4813 = dot(by.xyz, d);\n    float _4817 = dot(bz.xyz, d);\n    float _4823;\n    if (_4809 > 9.9999999747524270787835121154785e-07)\n    {\n        _4823 = (1.0 - _4789) / _4809;\n    }\n    else\n    {\n        float _4837;\n        if (_4809 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4837 = ((-1.0) - _4789) / _4809;\n        }\n        else\n        {\n            _4837 = 1000000015047466219876688855040.0;\n        }\n        _4823 = _4837;\n    }\n    float tx = _4823;\n    float _4854;\n    if (_4813 > 9.9999999747524270787835121154785e-07)\n    {\n        _4854 = (1.0 - _4796) / _4813;\n    }\n    else\n    {\n        float _4867;\n        if (_4813 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4867 = ((-1.0) - _4796) / _4813;\n        }\n        else\n        {\n            _4867 = 1000000015047466219876688855040.0;\n        }\n        _4854 = _4867;\n    }\n    float ty = _4854;\n    float _4883;\n    if (_4817 > 9.9999999747524270787835121154785e-07)\n    {\n        _4883 = (1.0 - _4803) / _4817;\n    }\n    else\n    {\n        float _4896;\n        if (_4817 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4896 = ((-1.0) - _4803) / _4817;\n        }\n        else\n        {\n            _4896 = 1000000015047466219876688855040.0;\n        }\n        _4883 = _4896;\n    }\n    float _4908 = tx;\n    float _4911 = (_4908 > 0.0) ? _4908 : 1000000015047466219876688855040.0;\n    tx = _4911;\n    float _4912 = ty;\n    float _4915 = (_4912 > 0.0) ? _4912 : 1000000015047466219876688855040.0;\n    ty = _4915;\n    float _4925 = fast::min(_4911, fast::min(_4915, (_4883 > 0.0) ? _4883 : 1000000015047466219876688855040.0));\n    if (_4925 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4941 = (fa_world_pos + (d * _4925)) - posw.xyz;\n    float3 _4946;\n    if (dot(_4941, _4941) > 1.0000000133514319600180897396058e-10)\n    {\n        _4946 = fast::normalize(_4941);\n    }\n    else\n    {\n        _4946 = d;\n    }\n    return _4946;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4621;\n    if (lv == 0)\n    {\n        _4621 = 0.0;\n    }\n    else\n    {\n        _4621 = res + 2.0;\n    }\n    float _4631;\n    if (lv == 0)\n    {\n        _4631 = 0.0;\n    }\n    else\n    {\n        _4631 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4621, _4631)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4677;\n    if (res > 64.5)\n    {\n        _4677 = 5.0;\n    }\n    else\n    {\n        _4677 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4692 = fast::clamp(rough, 0.0, 1.0) * (_4677 - 1.0);\n    int _4699 = int(fast::min(floor(_4692), _4677 - 2.0));\n    float _4704 = _4692 - float(_4699);\n    float3 param = d;\n    float2 _4708 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4699;\n    float2 param_4 = _4708;\n    float3 _4718 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4704 < 0.00200000009499490261077880859375)\n    {\n        return _4718;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4699 + 1;\n    float2 param_8 = _4708;\n    return mix(_4718, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4704));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _742, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4972 = (1.0 - _742.fa_rpa_tile.w) - _742.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4976 = _4972 > 0.0005000000237487256526947021484375;\n    bool _4983;\n    if (_4976)\n    {\n        _4983 = _742.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4983 = _4976;\n    }\n    if (_4983)\n    {\n        float _4989 = rough * rough;\n        float _5020 = 0.60000002384185791015625 * _4989;\n        outc = mix(mix(_742.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_742.fa_env_horizon.xyz, _742.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4989)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _5020, 0.0500000007450580596923828125 + _5020, d.y))), ((_742.fa_env_sky.xyz + _742.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4989 * 0.60000002384185791015625)) * _4972;\n    }\n    float4 _5084;\n    float4 _5105;\n    float4 _5119;\n    float4 _5133;\n    float4 _5147;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _742.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4972;\n        bool _5074;\n        if (_4976)\n        {\n            _5074 = _742.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _5074 = _4976;\n        }\n        bool run = _5074;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5084 = _742.fa_rpa_tile;\n            }\n            else\n            {\n                _5084 = _742.fa_rpb_tile;\n            }\n            origin = _5084.xy;\n            res = _5084.z;\n            wgt = _5084.w;\n            run = _5084.w > 0.0;\n            if (t == 1)\n            {\n                _5105 = _742.fa_rpa_pos;\n            }\n            else\n            {\n                _5105 = _742.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5119 = _742.fa_rpa_bx;\n            }\n            else\n            {\n                _5119 = _742.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5133 = _742.fa_rpa_by;\n            }\n            else\n            {\n                _5133 = _742.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5147 = _742.fa_rpa_bz;\n            }\n            else\n            {\n                _5147 = _742.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5105;\n                float4 param_2 = _5119;\n                float4 param_3 = _5133;\n                float4 param_4 = _5147;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_742);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _742, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5915 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5915, _5915) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5915), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5943;\n            if (L.aniso >= 0.0)\n            {\n                _5943 = L.b;\n            }\n            else\n            {\n                _5943 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5943, v), _5943), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5974 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5974.x) + (float3(L.f90) * _5974.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6044 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _6044.x) + _6044.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _742, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _742)\n{\n    return fast::max(floor(_742.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _742)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _742).y;\n    }\n    return float2(_742.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _742, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6911 = fa_xm_size(param, _742);\n    int param_1 = k;\n    float2 _6915 = fa_xm_origin(param_1, _742);\n    float2 _6921 = (uv * _6911) - float2(0.5);\n    float2 _6924 = fract(_6921);\n    float2 _6927 = floor(_6921);\n    float2 param_2 = _6911;\n    float2 param_3 = _6915;\n    float2 param_4 = _6927;\n    float2 param_5 = _6911;\n    float2 param_6 = _6915;\n    float2 param_7 = _6927 + float2(1.0, 0.0);\n    float2 param_8 = _6911;\n    float2 param_9 = _6915;\n    float2 param_10 = _6927 + float2(0.0, 1.0);\n    float2 param_11 = _6911;\n    float2 param_12 = _6915;\n    float2 param_13 = _6927 + float2(1.0);\n    float4 _6969 = float4(_6924.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6969), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6969), float4(_6924.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _742, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6988 = fast::max(_742.fa_tr_b.w - 1.0, 0.0);\n    float _6992 = fast::clamp(lod, 0.0, _6988);\n    int _6996 = int(floor(_6992));\n    int param = _6996;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1, _742, fa_shadow_smp, fa_screen_tex);\n    float _7006 = float(_6996);\n    float _7007 = _6992 - _7006;\n    bool _7009 = _7007 > 0.001000000047497451305389404296875;\n    bool _7016;\n    if (_7009)\n    {\n        _7016 = _7006 < _6988;\n    }\n    else\n    {\n        _7016 = _7009;\n    }\n    if (_7016)\n    {\n        int param_2 = _6996 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _742, fa_shadow_smp, fa_screen_tex), float4(_7007));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _742, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7042 = fa_env_brdf(param, param_1);\n    float3 _7066 = ((float3(1.0) - fast::clamp((f0 * _7042.x) + (float3(f90) * _7042.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _7066;\n    float _7072 = fast::max(s.thickness, 0.0);\n    bool _7077 = _7072 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7077)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _7072);\n    }\n    bool _7102 = _742.fa_tr_a.w > 1.5;\n    bool _7108;\n    if (_7102)\n    {\n        _7108 = _742.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _7108 = _7102;\n    }\n    bool _7115;\n    if (!_7108)\n    {\n        _7115 = _742.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _7115 = _7108;\n    }\n    if (_7115)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _7130 = float4(fa_world_pos, 1.0);\n    float _7135 = dot(_742.fa_ct_vpw, _7130);\n    float2 uv0 = float2(0.5);\n    if (_7135 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _7153 = float2(dot(_742.fa_ct_vpx, _7130), dot(_742.fa_ct_vpy, _7130)) / float2(_7135);\n        float _7161;\n        if (_742.fa_ct_a.y > 0.5)\n        {\n            _7161 = (_7153.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7161 = 0.5 - (_7153.y * 0.5);\n        }\n        uv0 = float2((_7153.x * 0.5) + 0.5, _7161);\n    }\n    if (_742.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _7182 = fa_xm_size(param_2, _742);\n        float2 _7190 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _7182);\n        if (fa_screen_tex.read(uint2(int2(_7190)), 0).w > 0.5)\n        {\n            int _7210 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7232 = abs(dx) > _7210;\n                    bool _7240;\n                    if (!_7232)\n                    {\n                        _7240 = abs(dy) > _7210;\n                    }\n                    else\n                    {\n                        _7240 = _7232;\n                    }\n                    if (_7240)\n                    {\n                        continue;\n                    }\n                    float4 _7261 = fa_screen_tex.read(uint2(int2(fast::clamp(_7190 + float2(float(dx), float(dy)), float2(0.0), _7182 - float2(1.0)))), 0);\n                    if (_7261.w > 0.5)\n                    {\n                        acc += _7261.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7066 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_7077)\n    {\n        float4 _7309 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _7072), 1.0);\n        float _7314 = dot(_742.fa_ct_vpw, _7309);\n        uv = float2(0.5);\n        if (_7314 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _7331 = float2(dot(_742.fa_ct_vpx, _7309), dot(_742.fa_ct_vpy, _7309)) / float2(_7314);\n            float _7339;\n            if (_742.fa_ct_a.y > 0.5)\n            {\n                _7339 = (_7331.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7339 = 0.5 - (_7331.y * 0.5);\n            }\n            uv = float2((_7331.x * 0.5) + 0.5, _7339);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_742.fa_tr_b.w - 1.0, 0.0);\n    float4 _7373 = fa_xm_sample(param_3, param_4, _742, fa_shadow_smp, fa_screen_tex);\n    bool _7377 = _742.fa_tr_a.w > 1.10000002384185791015625;\n    bool _7383;\n    if (_7377)\n    {\n        _7383 = _742.fa_tr_a.w < 1.5;\n    }\n    else\n    {\n        _7383 = _7377;\n    }\n    if (_7383)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)) * (1.0 - fast::clamp(_7373.w, 0.0, 1.0)), 0.0, 0.980000019073486328125);\n    }\n    return through * _7373.xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2436)\n{\n    if (_2436.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3395 = int(_2436.fa_shadow_cfg.x + 0.5);\n    float _3405 = dot(world - _2436.fa_shadow_eye.xyz, _2436.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3410 = _3395 > 0;\n    bool _3419;\n    if (_3410)\n    {\n        int param = _3395 - 1;\n        _3419 = _3405 <= fa_shadow_split_at(param, _2436);\n    }\n    else\n    {\n        _3419 = _3410;\n    }\n    if (_3419)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3425 = _3395 > 1;\n        bool _3432;\n        if (_3425)\n        {\n            _3432 = _3405 > _2436.fa_shadow_split.x;\n        }\n        else\n        {\n            _3432 = _3425;\n        }\n        if (_3432)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3438 = _3395 > 2;\n        bool _3445;\n        if (_3438)\n        {\n            _3445 = _3405 > _2436.fa_shadow_split.y;\n        }\n        else\n        {\n            _3445 = _3438;\n        }\n        if (_3445)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3451 = _3395 > 3;\n        bool _3458;\n        if (_3451)\n        {\n            _3458 = _3405 > _2436.fa_shadow_split.z;\n        }\n        else\n        {\n            _3458 = _3451;\n        }\n        if (_3458)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8713 = int2(frag) & int2(3);\n    int _8716 = _8713.x;\n    int _8719 = _8713.y;\n    int _8720 = _8719 & 1;\n    int _8733 = _8719 >> 1;\n    return (float((4 * ((2 * ((_8716 & 1) ^ _8720)) + _8720)) + ((2 * ((_8716 >> 1) ^ _8733)) + _8733)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _742, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8756 = _742.fa_retro.z > 0.5;\n    if (_8756)\n    {\n        float3 param = c;\n        float3 _8761 = fa_linear_to_srgb(param);\n        c = _8761;\n    }\n    float _8766 = exp2(_742.fa_retro.x) - 1.0;\n    float _8771;\n    if (_742.fa_retro.y > 0.5)\n    {\n        float _8781;\n        if (gl_FragCoord.x >= _742.fa_stereo_px.x)\n        {\n            _8781 = _742.fa_stereo_px.x;\n        }\n        else\n        {\n            _8781 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8781, 0.0);\n        _8771 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8771 = 0.5;\n    }\n    c = floor((c * _8766) + float3(_8771)) / float3(_8766);\n    if (_8756)\n    {\n        float3 param_2 = c;\n        float3 _8811 = fa_srgb_to_linear(param_2);\n        c = _8811;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _742 [[buffer(1)]], constant fa_shadows& _2436 [[buffer(7)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11536 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11536 = -_11536;\n    }\n    float2 param = in.fa_uv;\n    float2 _10628 = fa_retro_uv(param, _742, gl_FragCoord);\n    bool _10635 = _742.fa_stereo_px.x > 0.0;\n    bool _10643;\n    if (_10635)\n    {\n        _10643 = gl_FragCoord.x >= _742.fa_stereo_px.x;\n    }\n    else\n    {\n        _10643 = _10635;\n    }\n    float4 _10644;\n    if (_10643)\n    {\n        _10644 = _742.fa_camera_pos_r;\n    }\n    else\n    {\n        _10644 = _742.fa_camera_pos;\n    }\n    float3 _10656 = fast::normalize(_10644.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _742, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11536, in.fa_world_tangent, _10628, in.fa_vertex_color, _10656, short(gl_FrontFacing) };\n    Surface _10664 = fa_standard_surface(param_2, _742, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11567 = _10664.albedo;\n    float _11568 = _10664.alpha;\n    float3 _11569 = _10664.normal;\n    float _11570 = _10664.metallic;\n    float _11571 = _10664.roughness;\n    float _11572 = _10664.occlusion;\n    float3 _11573 = _10664.emission;\n    float _11574 = _10664.clearcoat;\n    float _11575 = _10664.clearcoat_roughness;\n    float3 _11576 = _10664.sheen_color;\n    float _11577 = _10664.sheen_roughness;\n    float _11578 = _10664.anisotropy;\n    float _11579 = _10664.anisotropy_rotation;\n    float _11580 = _10664.specular;\n    float _11581 = _10664.ior;\n    float3 _11582 = _10664.specular_color;\n    float _11583 = _10664.transmission;\n    float _11584 = _10664.thickness;\n    float3 _11585 = _10664.attenuation_color;\n    float _11586 = _10664.attenuation_distance;\n    float _11587 = _10664.hair;\n    float _11588 = _10664.hair_shift;\n    float _11589 = _10664.hair_secondary_shift;\n    float3 _11590 = _10664.hair_secondary_color;\n    float _11591 = _10664.hair_wrap;\n    float2 _11592 = _10664.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11536, in.fa_world_tangent, _10628, in.fa_vertex_color, _10656, short(gl_FrontFacing) };\n    Surface param_4 = _10664;\n    surface(param_3, param_4, points);\n    _11567 = param_4.albedo;\n    _11568 = param_4.alpha;\n    _11569 = param_4.normal;\n    _11570 = param_4.metallic;\n    _11571 = param_4.roughness;\n    _11572 = param_4.occlusion;\n    _11573 = param_4.emission;\n    _11574 = param_4.clearcoat;\n    _11575 = param_4.clearcoat_roughness;\n    _11576 = param_4.sheen_color;\n    _11577 = param_4.sheen_roughness;\n    _11578 = param_4.anisotropy;\n    _11579 = param_4.anisotropy_rotation;\n    _11580 = param_4.specular;\n    _11581 = param_4.ior;\n    _11582 = param_4.specular_color;\n    _11583 = param_4.transmission;\n    _11584 = param_4.thickness;\n    _11585 = param_4.attenuation_color;\n    _11586 = param_4.attenuation_distance;\n    _11587 = param_4.hair;\n    _11588 = param_4.hair_shift;\n    _11589 = param_4.hair_secondary_shift;\n    _11590 = param_4.hair_secondary_color;\n    _11591 = param_4.hair_wrap;\n    _11592 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _11536;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _742, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11567 = param_7;\n    _11569 = param_8;\n    if (_742.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574, _11575, _11576, _11577, _11578, _11579, _11580, _11581, _11582, _11583, _11584, _11585, _11586, _11587, _11588, _11589, _11590, _11591, _11592 };\n        float3 param_10 = _11536;\n        fa_apply_weather(param_9, param_10, fa_footprint, _742, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11567 = param_9.albedo;\n        _11568 = param_9.alpha;\n        _11569 = param_9.normal;\n        _11570 = param_9.metallic;\n        _11571 = param_9.roughness;\n        _11572 = param_9.occlusion;\n        _11573 = param_9.emission;\n        _11574 = param_9.clearcoat;\n        _11575 = param_9.clearcoat_roughness;\n        _11576 = param_9.sheen_color;\n        _11577 = param_9.sheen_roughness;\n        _11578 = param_9.anisotropy;\n        _11579 = param_9.anisotropy_rotation;\n        _11580 = param_9.specular;\n        _11581 = param_9.ior;\n        _11582 = param_9.specular_color;\n        _11583 = param_9.transmission;\n        _11584 = param_9.thickness;\n        _11585 = param_9.attenuation_color;\n        _11586 = param_9.attenuation_distance;\n        _11587 = param_9.hair;\n        _11588 = param_9.hair_shift;\n        _11589 = param_9.hair_secondary_shift;\n        _11590 = param_9.hair_secondary_color;\n        _11591 = param_9.hair_wrap;\n        _11592 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_742.fa_emissive.w > 0.5)\n    {\n        result = _11567;\n    }\n    else\n    {\n        float3 _10716 = fast::normalize(_11569);\n        float _10723 = fast::clamp(_11570, 0.0, 1.0);\n        float _10727 = fast::clamp(_11571, 0.0500000007450580596923828125, 1.0);\n        float _10731 = _10727 * _10727;\n        float _10735 = _10731 * _10731;\n        float _10740 = fast::max(dot(_10716, _10656), 9.9999997473787516355514526367188e-05);\n        float _10746 = 1.0 - _10723;\n        float _10747 = fast::clamp(_11583, 0.0, 1.0) * _10746;\n        float3 _10756 = (_11567 * _10746) * (1.0 - _10747);\n        float3 _10763 = mix(float3(0.039999999105930328369140625), _11567, float3(_10723));\n        float3 f0 = _10763;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _11536, in.fa_world_tangent, _10628, in.fa_vertex_color, _10656, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574, _11575, _11576, _11577, _11578, _11579, _11580, _11581, _11582, _11583, _11584, _11585, _11586, _11587, _11588, _11589, _11590, _11591, _11592 };\n        float3 param_13 = _10716;\n        float3 param_14 = _10656;\n        float param_15 = _10723;\n        float param_16 = _10727;\n        float3 param_17 = _10763;\n        FaLayers _10779 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10716;\n        float3 lit = (fa_indirect_diffuse(param_18, _742, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10756) * _11572;\n        if (_10779.on)\n        {\n            lit *= _10779.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_742.fa_gi_px.y > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float _10912;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_19 = ln;\n            int _10820 = fa_cl_light(param_19, _742, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10820;\n            if (fa_baked_keep(param_20, _742, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _10834 = (_742.fa_gi_px.y > 0.5) && (ln >= fa_cl_ndir);\n            bool _10841;\n            if (_10834)\n            {\n                int param_21 = _10820;\n                _10841 = !fa_light_baked(param_21, _742, fa_light_tex, fa_shadow_smp);\n            }\n            else\n            {\n                _10841 = _10834;\n            }\n            if (_10841)\n            {\n                continue;\n            }\n            float3 sgn = _11536;\n            bool _10850 = _742.fa_leaf_a.x > 0.0;\n            bool _10857;\n            if (_10850)\n            {\n                int param_22 = _10820;\n                _10857 = fa_light_type(param_22, _742, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _10857 = _10850;\n            }\n            if (_10857)\n            {\n                int param_23 = _10820;\n                float3 param_24 = in.fa_world_pos;\n                float3 param_25 = _11536;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25, _742, fa_light_tex, fa_shadow_smp);\n            }\n            int param_26 = _10820;\n            float3 param_27 = in.fa_world_pos;\n            float3 param_28 = sgn;\n            LightSample _10876 = fa_light_shadowed(param_26, param_27, param_28, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _742, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2436, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _10883 = dot(_10716, _10876.direction);\n            float _10884 = fast::max(_10883, 0.0);\n            float _10890 = _10876.attenuation * _10876.shadow;\n            float3 _10895 = fast::normalize(_10876.direction + _10656);\n            float _10900 = fast::max(dot(_10716, _10895), 0.0);\n            float _10905 = fast::max(dot(_10656, _10895), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10779.on)\n                {\n                    _10912 = _10779.f90;\n                }\n                else\n                {\n                    _10912 = 1.0;\n                }\n                int param_29 = _10820;\n                float3 param_30 = in.fa_world_pos;\n                float3 param_31 = _10716;\n                float3 param_32 = _10656;\n                float3 param_33 = _10756;\n                float3 param_34 = f0;\n                float param_35 = _10912;\n                float param_36 = _10727;\n                float param_37 = _10740;\n                float param_38 = _10890;\n                float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, _742, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10779.on)\n                {\n                    FaLayers param_39 = _10779;\n                    float3 param_40 = area;\n                    int param_41 = _10820;\n                    float3 param_42 = _10716;\n                    float3 param_43 = _10656;\n                    float3 param_44 = _10876.direction;\n                    float param_45 = _10740;\n                    float param_46 = _10890;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, _742, fa_light_tex, fa_shadow_smp);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10779.on)\n                {\n                    FaLayers param_47 = _10779;\n                    float3 param_48 = _10756;\n                    float3 param_49 = f0;\n                    float3 param_50 = _10716;\n                    float3 param_51 = _10656;\n                    float3 param_52 = _10876.direction;\n                    float3 param_53 = _10895;\n                    float param_54 = _10884;\n                    float param_55 = _10740;\n                    float param_56 = _10900;\n                    float param_57 = _10905;\n                    float param_58 = _10731;\n                    float param_59 = _10735;\n                    int param_60 = _10820;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60, _742, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10890));\n                }\n                else\n                {\n                    float _11016 = ((_10900 * _10900) * (_10735 - 1.0)) + 1.0;\n                    int param_61 = _10820;\n                    lit += (((_10756 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10905, 5.0))) * (((_10735 / ((3.1415927410125732421875 * _11016) * _11016)) * (0.5 / fast::max(mix((2.0 * _10884) * _10740, _10884 + _10740, _10731), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10884))) * (fa_light_rgb(param_61, _742, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10884 * _10890));\n                }\n            }\n            if (_10850 && (!fa_light_is_area))\n            {\n                float _11084 = fast::clamp(-_10883, 0.0, 1.0);\n                if (_11084 > 0.0)\n                {\n                    int param_62 = _10820;\n                    lit += (((_10756 * _742.fa_leaf_b.xyz) * (fa_light_rgb(param_62, _742, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_10890 * _11084) * powr(fast::clamp(dot(_10656, -_10876.direction), 9.9999997473787516355514526367188e-05, 1.0), _742.fa_leaf_a.y)) * _742.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_742.fa_gi_px.y > 0.5)\n        {\n            float3 param_63 = in.fa_world_pos;\n            float3 param_64 = _10756;\n            float3 param_65 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _11136 = fa_rt_many(param_63, param_64, param_65, fa_rt_many_px, fa_rt_many_err, _742, fa_shadow_smp, fa_screen_tex);\n            lit += _11136;\n        }\n        FaLayers param_66 = _10779;\n        float3 param_67 = _10716;\n        float3 param_68 = _10656;\n        float3 param_69 = f0;\n        float param_70 = _10727;\n        float param_71 = _11572;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71, _742, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10747 > 0.0)\n        {\n            float _11161;\n            if (_10779.on)\n            {\n                _11161 = _10779.f90;\n            }\n            else\n            {\n                _11161 = 1.0;\n            }\n            float _11169;\n            if (_10779.on)\n            {\n                _11169 = _10779.base_scale;\n            }\n            else\n            {\n                _11169 = 1.0;\n            }\n            Surface param_72 = Surface{ _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574, _11575, _11576, _11577, _11578, _11579, _11580, _11581, _11582, _11583, _11584, _11585, _11586, _11587, _11588, _11589, _11590, _11591, _11592 };\n            float3 param_73 = _10716;\n            float3 param_74 = _10656;\n            float param_75 = _10727;\n            float3 param_76 = f0;\n            float param_77 = _11161;\n            float param_78 = _11169;\n            float param_79 = _10747;\n            float param_80 = fa_tr_blend;\n            float3 _11193 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, _742, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_80;\n            lit += _11193;\n        }\n        result = lit;\n    }\n    float3 _11200 = result;\n    float3 _11201 = _11200 + _11573;\n    result = _11201;\n    float3 param_81 = _11201;\n    float3 param_82 = in.fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82, _2436);\n    bool _11210 = _742.fa_fog.w > 0.0;\n    bool _11217;\n    if (!_11210)\n    {\n        _11217 = _742.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _11217 = _11210;\n    }\n    if (_11217)\n    {\n        bool _11233;\n        if (_10635)\n        {\n            _11233 = gl_FragCoord.x >= _742.fa_stereo_px.x;\n        }\n        else\n        {\n            _11233 = _10635;\n        }\n        float4 _11234;\n        if (_11233)\n        {\n            _11234 = _742.fa_camera_pos_r;\n        }\n        else\n        {\n            _11234 = _742.fa_camera_pos;\n        }\n        float3 _11244 = in.fa_world_pos - _11234.xyz;\n        float _11250 = dot(_11244, _742.fa_fog_c.xyz);\n        bool _11254 = _742.fa_fog_c.w > 0.5;\n        float _11255;\n        if (_11254)\n        {\n            _11255 = _11250;\n        }\n        else\n        {\n            _11255 = length(_11244);\n        }\n        float _11267 = _11255 - _742.fa_fog_b.x;\n        if (_11267 > 0.0)\n        {\n            float _11276 = _742.fa_fog.w * _11267;\n            float tau = _11276 * _11276;\n            if (_742.fa_fog_b.y > 0.0)\n            {\n                float _11292;\n                if (_11254)\n                {\n                    _11292 = in.fa_world_pos.y - (_742.fa_fog_c.y * _11250);\n                }\n                else\n                {\n                    bool _11312;\n                    if (_10635)\n                    {\n                        _11312 = gl_FragCoord.x >= _742.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11312 = _10635;\n                    }\n                    float4 _11313;\n                    if (_11312)\n                    {\n                        _11313 = _742.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11313 = _742.fa_camera_pos;\n                    }\n                    _11292 = _11313.y;\n                }\n                float _11332 = mix(_11292, in.fa_world_pos.y, fast::clamp(_742.fa_fog_b.x / _11255, 0.0, 1.0));\n                float _11336 = in.fa_world_pos.y - _11332;\n                float _11341 = _11332 - _742.fa_fog_b.z;\n                float _11346 = in.fa_world_pos.y - _742.fa_fog_b.z;\n                bool _11349 = _11341 <= 0.0;\n                bool _11350 = !_11349;\n                bool _11356;\n                if (_11350)\n                {\n                    _11356 = _742.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11356 = _11349;\n                }\n                float _11357;\n                if (_11356)\n                {\n                    _11357 = _742.fa_fog_b.y;\n                }\n                else\n                {\n                    _11357 = _742.fa_fog_b.y * exp(-fast::min(_742.fa_fog_b.w * _11341, 80.0));\n                }\n                bool _11384;\n                if (_11350)\n                {\n                    _11384 = _742.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11384 = _11349;\n                }\n                float _11385;\n                if (_11384)\n                {\n                    _11385 = _742.fa_fog_b.y * _11341;\n                }\n                else\n                {\n                    _11385 = (_742.fa_fog_b.y * (1.0 - exp(-fast::min(_742.fa_fog_b.w * _11341, 80.0)))) / _742.fa_fog_b.w;\n                }\n                bool _11410 = _11346 <= 0.0;\n                bool _11417;\n                if (!_11410)\n                {\n                    _11417 = _742.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11417 = _11410;\n                }\n                float _11418;\n                if (_11417)\n                {\n                    _11418 = _742.fa_fog_b.y * _11346;\n                }\n                else\n                {\n                    _11418 = (_742.fa_fog_b.y * (1.0 - exp(-fast::min(_742.fa_fog_b.w * _11346, 80.0)))) / _742.fa_fog_b.w;\n                }\n                float _11445;\n                if (abs(_11336) < 0.001000000047497451305389404296875)\n                {\n                    _11445 = _11357;\n                }\n                else\n                {\n                    _11445 = (_11418 - _11385) / _11336;\n                }\n                tau += (_11267 * fast::max(_11445, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_742.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_11255 - _742.fa_retro_b.x) / fast::max(_742.fa_retro_b.y - _742.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _742.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11493 = fa_tr_blend;\n    float _11496 = fast::max(_11493, fast::min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11496;\n    if (_11496 > 0.0)\n    {\n        float _11502 = 1.0 - fa_tr_blend;\n        result /= float3(_11502);\n        _11568 *= _11502;\n    }\n    if (_742.fa_retro.x > 0.0)\n    {\n        float3 param_83 = result;\n        float3 _11519 = fa_retro_depth(param_83, _742, gl_FragCoord);\n        result = _11519;\n    }\n    out.fa_frag_color = float4(result, _11568);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_742",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _404)\n{\n    int _407 = int(_404.fa_skin_info.y);\n    return (_407 == (-2)) ? fa_anim_header : _407;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _404, thread uint& gl_VertexIndex)\n{\n    int _417 = fa_morph_header(fa_anim_header, _404);\n    if (_417 < 0)\n    {\n        return;\n    }\n    int param = _417;\n    float4 _426 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _432 = min(int(_426.x), 64);\n    int _436 = int(_426.y);\n    int _441 = max(int(_426.z), 1);\n    int _445 = int(_426.w);\n    int _448 = _445 & 1;\n    int _449 = 1 + _448;\n    int _453 = _449 + ((_445 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _436)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _492;\n    for (int i = 0; i < _432; i++)\n    {\n        int param_1 = (_417 + 1) + (i >> 1);\n        float4 _487 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _492 = _487.xy;\n        }\n        else\n        {\n            _492 = _487.zw;\n        }\n        int _510 = ((int(_492.x) * _436) + int(gl_VertexIndex)) * _453;\n        int param_2 = _510;\n        int param_3 = _441;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _492.y);\n        if (shading)\n        {\n            if (_448 != 0)\n            {\n                int param_4 = _510 + 1;\n                int param_5 = _441;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _492.y);\n            }\n            if ((_445 & 2) != 0)\n            {\n                int param_6 = _510 + _449;\n                int param_7 = _441;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _492.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _569 = tangent;\n    float3 _571 = _569.xyz + dt;\n    tangent.x = _571.x;\n    tangent.y = _571.y;\n    tangent.z = _571.z;\n    bool _585;\n    if (shading)\n    {\n        _585 = int(_404.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _585 = shading;\n    }\n    if (_585)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_445 & 2) != 0)\n        {\n            float4 _601 = tangent;\n            float4 _603 = tangent;\n            float4 _608 = tangent;\n            float3 _610 = _608.xyz * rsqrt(fast::max(dot(_601.xyz, _603.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _610.x;\n            tangent.y = _610.y;\n            tangent.z = _610.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _404, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _404, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _292 = cross(model[1].xyz, model[2].xyz);\n    float _295 = (dot(model[0].xyz, _292) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_292 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _295, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _295), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _199 = _93.fa_stereo.x > 0.5;\n    int _200;\n    if (_199)\n    {\n        _200 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _200 = int(gl_InstanceIndex);\n    }\n    bool _213 = fa_vs_points.data[_200].pos.w < 0.5;\n    bool _237;\n    if (!_213)\n    {\n        int _225;\n        if (_199)\n        {\n            _225 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _225 = int(gl_InstanceIndex);\n        }\n        _237 = ((device float*)&fa_vs_extra.data[_225].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _237 = _213;\n    }\n    if (_237)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_200].pos.xyz;\n    int _254;\n    if (_199)\n    {\n        _254 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _254 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_254].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _93.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _130 = _93.fa_retro.x > 0.0;\n    bool _138;\n    if (_130)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _130;\n    }\n    if (_138)\n    {\n        float2 _151 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _152 = p;\n        float _155 = p.w;\n        float _166 = p.w;\n        float2 _167 = (floor(((_152.xy / float2(_155)) * _151) + float2(0.5)) / _151) * _166;\n        p.x = _167.x;\n        p.y = _167.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _179;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _179 = uv * p.w;\n    }\n    else\n    {\n        _179 = uv;\n    }\n    return _179;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _642 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float2 _786 = _642.uv;\n    VertexData param_6 = _642;\n    vertex0(param_6, _93, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _786 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _671 = fa_view_proj_eye(_93, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _671;\n    float4 param_7 = _671;\n    float4 _674 = fa_retro_snap(param_7, _93);\n    clip = _674;\n    float2 param_8 = _786;\n    float4 param_9 = _674;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _93);\n    float inside = 1.0;\n    if (_93.fa_stereo.x > 0.5)\n    {\n        float _693 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _817 = clip;\n        inside = _817.w + (_693 * _817.x);\n        _817.x = (0.5 * _817.x) + ((0.5 * _693) * _817.w);\n        clip = _817;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _404 [[buffer(3)]], constant fa_inst_base& _747 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(_404.fa_skin_info.w);\n    fa_inst_begin(fa_inst_tint);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _404, gl_VertexIndex);\n    float4x4 param_3 = _747.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, gl_InstanceIndex, fa_vs_points, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_378",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_692",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_742",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_742",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _441)\n{\n    int _667 = int(_441.fa_skin_info.y);\n    return (_667 == (-2)) ? fa_anim_header : _667;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _441, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _677 = fa_morph_header(fa_anim_header, _441);\n    if (_677 < 0)\n    {\n        return;\n    }\n    int param = _677;\n    float4 _686 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _692 = min(int(_686.x), 64);\n    int _696 = int(_686.y);\n    int _701 = max(int(_686.z), 1);\n    int _705 = int(_686.w);\n    int _708 = _705 & 1;\n    int _709 = 1 + _708;\n    int _713 = _709 + ((_705 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _696)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _752;\n    for (int i = 0; i < _692; i++)\n    {\n        int param_1 = (_677 + 1) + (i >> 1);\n        float4 _747 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _752 = _747.xy;\n        }\n        else\n        {\n            _752 = _747.zw;\n        }\n        int _770 = ((int(_752.x) * _696) + int(gl_VertexIndex)) * _713;\n        int param_2 = _770;\n        int param_3 = _701;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _752.y);\n        if (shading)\n        {\n            if (_708 != 0)\n            {\n                int param_4 = _770 + 1;\n                int param_5 = _701;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _752.y);\n            }\n            if ((_705 & 2) != 0)\n            {\n                int param_6 = _770 + _709;\n                int param_7 = _701;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _752.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _829 = tangent;\n    float3 _831 = _829.xyz + dt;\n    tangent.x = _831.x;\n    tangent.y = _831.y;\n    tangent.z = _831.z;\n    bool _845;\n    if (shading)\n    {\n        _845 = int(_441.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _845 = shading;\n    }\n    if (_845)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_705 & 2) != 0)\n        {\n            float4 _861 = tangent;\n            float4 _863 = tangent;\n            float4 _868 = tangent;\n            float3 _870 = _868.xyz * rsqrt(fast::max(dot(_861.xyz, _863.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _870.x;\n            tangent.y = _870.y;\n            tangent.z = _870.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _441, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _441, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _407 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _407) & 65535u);\n    return float((weights[i >> 1] >> _407) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _441)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_441.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _454 = int(_441.fa_skin_layout.x);\n    if (_454 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _471 = as_type<float>(weights[i]);\n            int _484 = base + ((int(joints[i]) + ((_471 < 0.0) ? 256 : 0)) * 3);\n            float _487 = abs(_471);\n            int param = _484;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _487);\n            int param_1 = _484 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _487);\n            int param_2 = _484 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _487);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _454)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _539 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_539 == 0.0)\n            {\n                break;\n            }\n            int _550 = base + (param_6 * 3);\n            total += _539;\n            int param_7 = _550;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _539);\n            int param_8 = _550 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _539);\n            int param_9 = _550 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _539);\n        }\n        if ((_454 < 8) && (total > 0.0))\n        {\n            float4 _588 = float4(total);\n            r0 /= _588;\n            r1 /= _588;\n            r2 /= _588;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _307 = cross(model[1].xyz, model[2].xyz);\n    float _310 = (dot(model[0].xyz, _307) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_307 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _310, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _310), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _214 = _109.fa_stereo.x > 0.5;\n    int _215;\n    if (_214)\n    {\n        _215 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _215 = int(gl_InstanceIndex);\n    }\n    bool _228 = fa_vs_points.data[_215].pos.w < 0.5;\n    bool _252;\n    if (!_228)\n    {\n        int _240;\n        if (_214)\n        {\n            _240 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _240 = int(gl_InstanceIndex);\n        }\n        _252 = ((device float*)&fa_vs_extra.data[_240].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _252 = _228;\n    }\n    if (_252)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_215].pos.xyz;\n    int _269;\n    if (_214)\n    {\n        _269 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _269 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_269].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex)\n{\n    bool _116 = _109.fa_stereo.x > 0.5;\n    bool _126;\n    if (_116)\n    {\n        _126 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109.fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109.fa_view_proj;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _109)\n{\n    bool _145 = _109.fa_retro.x > 0.0;\n    bool _153;\n    if (_145)\n    {\n        _153 = p.w > 0.0;\n    }\n    else\n    {\n        _153 = _145;\n    }\n    if (_153)\n    {\n        float2 _166 = float2(_109.fa_retro.x * _109.fa_retro.y, _109.fa_retro.x) * 0.5;\n        float4 _167 = p;\n        float _170 = p.w;\n        float _181 = p.w;\n        float2 _182 = (floor(((_167.xy / float2(_170)) * _166) + float2(0.5)) / _166) * _181;\n        p.x = _182.x;\n        p.y = _182.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _109)\n{\n    float2 _194;\n    if (_109.fa_retro.z > 0.5)\n    {\n        _194 = uv * p.w;\n    }\n    else\n    {\n        _194 = uv;\n    }\n    return _194;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _109);\n    float2 _1056 = _902.uv;\n    VertexData param_6 = _902;\n    vertex0(param_6, _109, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _1056 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _931 = fa_view_proj_eye(_109, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _931;\n    float4 param_7 = _931;\n    float4 _934 = fa_retro_snap(param_7, _109);\n    clip = _934;\n    float2 param_8 = _1056;\n    float4 param_9 = _934;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _109);\n    float inside = 1.0;\n    if (_109.fa_stereo.x > 0.5)\n    {\n        float _953 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1099 = clip;\n        inside = _1099.w + (_953 * _1099.x);\n        _1099.x = (0.5 * _1099.x) + ((0.5 * _953) * _1099.w);\n        clip = _1099;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _441 [[buffer(3)]], constant fa_inst_base& _1004 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _441, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(_441.fa_skin_info.w);\n    float4x4 _1018 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _441);\n    float4x4 param_6 = _1004.fa_base_model * _1018;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _109, gl_InstanceIndex, fa_vs_points, fa_vs_extra, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_415",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_949",
            "msl_buffer_n": 6
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_742",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2436",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _72)\n{\n    return _72.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _72)\n{\n    float3 _277 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _277) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_277 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _72.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _184 = _72.fa_stereo.x > 0.5;\n    int _186;\n    if (_184)\n    {\n        _186 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _186 = int(gl_InstanceIndex);\n    }\n    bool _198 = fa_vs_points.data[_186].pos.w < 0.5;\n    bool _222;\n    if (!_198)\n    {\n        int _210;\n        if (_184)\n        {\n            _210 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _210 = int(gl_InstanceIndex);\n        }\n        _222 = ((device float*)&fa_vs_extra.data[_210].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _222 = _198;\n    }\n    if (_222)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_186].pos.xyz;\n    int _239;\n    if (_184)\n    {\n        _239 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _239 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_239].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex)\n{\n    bool _81 = _72.fa_stereo.x > 0.5;\n    bool _91;\n    if (_81)\n    {\n        _91 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72.fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72.fa_view_proj;\n    }\n    return _93;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _72)\n{\n    bool _109 = _72.fa_retro.x > 0.0;\n    bool _117;\n    if (_109)\n    {\n        _117 = p.w > 0.0;\n    }\n    else\n    {\n        _117 = _109;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72.fa_retro.x * _72.fa_retro.y, _72.fa_retro.x) * 0.5;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / float2(_134)) * _130) + float2(0.5)) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _72)\n{\n    float2 _158;\n    if (_72.fa_retro.z > 0.5)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _355, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _359;\n    if (has_prev)\n    {\n        _359 = _355.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _359 = has_prev;\n    }\n    fa_vtime = fa_time_now(_72);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _374 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _72);\n    float3 _576 = _374.world_pos;\n    float2 _579 = _374.uv;\n    VertexData param_6 = _374;\n    vertex0(param_6, _72, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _576 = param_6.world_pos;\n    _579 = param_6.uv;\n    float4 _388 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _406 = fa_view_proj_eye(_72, gl_InstanceIndex) * _388;\n    float4 clip = _406;\n    float4 param_7 = _406;\n    float4 _412 = fa_retro_snap(param_7, _72);\n    clip = _412;\n    float2 param_8 = _579;\n    float4 param_9 = _412;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _72);\n    fa_pre_depth = -(_72.fa_light_vp * float4(_576, 1.0)).z;\n    fa_pre_r0 = float3(_72.fa_light_vp[0].x, _72.fa_light_vp[1].x, _72.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_72.fa_light_vp[0].y, _72.fa_light_vp[1].y, _72.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_72.fa_light_vp[0].z, _72.fa_light_vp[1].z, _72.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_359)\n    {\n        fa_vtime.x = _355.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _72);\n        vertex0(param_16, _72, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n        fa_vel_cur = float3((_355.fa_vel_vp * _388).xyw);\n        fa_vel_prev = float3((_355.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _72 [[buffer(0)]], constant fa_vel_params& _355 [[buffer(2)]], constant fa_inst_base& _534 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint);\n    float4x4 param = _534.fa_base_model;\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _72, gl_InstanceIndex, fa_vs_points, fa_vs_extra, _355, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _218, thread float4& gl_FragCoord)\n{\n    float2 _223;\n    if (_218.fa_retro_b.z > 0.5)\n    {\n        _223 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _223 = uv;\n    }\n    return _223;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _201 = fa_linear_to_srgb(param);\n        c = _201;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _210 = fa_srgb_to_linear(param_1);\n            c = _210;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _68;\n    if (bool(i.front_facing))\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _93 = fast::normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _121 = fast::normalize(((_93 * m.x) + ((cross(_68, _93) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _124;\n    if (bool(i.front_facing))\n    {\n        _124 = _121;\n    }\n    else\n    {\n        _124 = -_121;\n    }\n    return _124;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _218, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w));\n    float param = _218.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _276 = fa_tex_fix(param_2, param_3);\n    float4 _991 = base_t;\n    _991.x = _276.x;\n    _991.y = _276.y;\n    _991.z = _276.z;\n    base_t = _991;\n    float4 _291 = (_991 * _218.fa_base_color) * i.vertex_color;\n    float3 _934 = i.world_normal;\n    float2 _957 = float2(0.0);\n    if (_218.fa_maps.z > 0.5)\n    {\n        float param_4 = _218.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _329 = fa_tex_fix(param_6, param_7);\n        float3 m = (_329 * 2.0) - float3(1.0);\n        bool _337 = _218.fa_layers_f.w > 0.5;\n        bool _344;\n        if (_337)\n        {\n            _344 = _218.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _344 = _337;\n        }\n        if (_344)\n        {\n            _957 = m.xy;\n        }\n        else\n        {\n            float3 _353 = m;\n            float2 _355 = _353.xy * _218.fa_maps.x;\n            float3 _999 = _353;\n            _999.x = _355.x;\n            _999.y = _355.y;\n            m = _999;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _999;\n            _934 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w));\n    float param_10 = _218.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _386 = fa_tex_fix(param_12, param_13);\n    float4 _1002 = mrt;\n    _1002.x = _386.x;\n    _1002.y = _386.y;\n    _1002.z = _386.z;\n    mrt = _1002;\n    float4 _418 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w));\n    float param_14 = _218.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _418.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _430 = fa_tex_fix(param_16, param_17);\n    float param_18 = _218.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_218.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _462 = fa_tex_fix(param_20, param_21);\n    float _939 = _218.fa_layers_a.x;\n    float _940 = _218.fa_layers_a.y;\n    float _943 = _218.fa_layers_a.z;\n    float _942 = _218.fa_layers_b.w;\n    float _945 = _218.fa_layers_c.x;\n    if (_218.fa_layers_c.z > 0.5)\n    {\n        if (mod(_218.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _939 *= _430.y;\n            _940 *= _430.z;\n            _942 *= _418.w;\n        }\n        if (_218.fa_layers_c.z > 1.5)\n        {\n            _943 *= mrt.x;\n            _945 *= mrt.w;\n        }\n    }\n    return Surface{ _291.xyz, _291.w, _934, fast::clamp(_218.fa_pbr.x * _386.z, 0.0, 1.0), fast::clamp(_218.fa_pbr.y * _386.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_218.fa_maps.y * (_430.x - 1.0)), _218.fa_emissive.xyz + (_218.fa_model_emissive.xyz * _462), _939, _940, _218.fa_layers_b.xyz, _942, _943, _218.fa_layers_a.w, _945, _218.fa_layers_c.y, _218.fa_layers_d.xyz, _218.fa_tr_a.x, _218.fa_tr_a.y, _218.fa_tr_b.xyz, _218.fa_tr_a.z, _218.fa_layers_e.x, _218.fa_layers_e.y, _218.fa_layers_e.z, _218.fa_layers_f.xyz, _218.fa_layers_e.w, _957 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _218 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _805 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _805 = -_805;\n    }\n    float2 param = in.fa_uv;\n    float2 _632 = fa_retro_uv(param, _218, gl_FragCoord);\n    bool _640 = _218.fa_stereo_px.x > 0.0;\n    bool _648;\n    if (_640)\n    {\n        _648 = gl_FragCoord.x >= _218.fa_stereo_px.x;\n    }\n    else\n    {\n        _648 = _640;\n    }\n    float4 _649;\n    if (_648)\n    {\n        _649 = _218.fa_camera_pos_r;\n    }\n    else\n    {\n        _649 = _218.fa_camera_pos;\n    }\n    float3 _662 = fast::normalize(_649.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _805, in.fa_world_tangent, _632, in.fa_vertex_color, _662, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _805, in.fa_world_tangent, _632, in.fa_vertex_color, _662, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _218, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, points);\n    float3 _677 = fast::normalize(param_3.normal);\n    float3 _692 = fast::normalize(float3(dot(in.fa_pre_r0, _677), dot(in.fa_pre_r1, _677), dot(in.fa_pre_r2, _677)));\n    float _704 = _692.z;\n    float2 e = _692.xy / float2((abs(_692.x) + abs(_692.y)) + abs(_704));\n    if (_704 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _747 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _754;\n    if (_747)\n    {\n        _754 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _754 = _747;\n    }\n    if (_754)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _417)\n{\n    int _420 = int(_417.fa_skin_info.y);\n    return (_420 == (-2)) ? fa_anim_header : _420;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _417, thread uint& gl_VertexIndex)\n{\n    int _430 = fa_morph_header(fa_anim_header, _417);\n    if (_430 < 0)\n    {\n        return;\n    }\n    int param = _430;\n    float4 _439 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _445 = min(int(_439.x), 64);\n    int _449 = int(_439.y);\n    int _454 = max(int(_439.z), 1);\n    int _458 = int(_439.w);\n    int _461 = _458 & 1;\n    int _462 = 1 + _461;\n    int _466 = _462 + ((_458 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _449)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _505;\n    for (int i = 0; i < _445; i++)\n    {\n        int param_1 = (_430 + 1) + (i >> 1);\n        float4 _500 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _505 = _500.xy;\n        }\n        else\n        {\n            _505 = _500.zw;\n        }\n        int _523 = ((int(_505.x) * _449) + int(gl_VertexIndex)) * _466;\n        int param_2 = _523;\n        int param_3 = _454;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _505.y);\n        if (shading)\n        {\n            if (_461 != 0)\n            {\n                int param_4 = _523 + 1;\n                int param_5 = _454;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _505.y);\n            }\n            if ((_458 & 2) != 0)\n            {\n                int param_6 = _523 + _462;\n                int param_7 = _454;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _505.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _582 = tangent;\n    float3 _584 = _582.xyz + dt;\n    tangent.x = _584.x;\n    tangent.y = _584.y;\n    tangent.z = _584.z;\n    bool _598;\n    if (shading)\n    {\n        _598 = int(_417.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _598 = shading;\n    }\n    if (_598)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_458 & 2) != 0)\n        {\n            float4 _614 = tangent;\n            float4 _616 = tangent;\n            float4 _621 = tangent;\n            float3 _623 = _621.xyz * rsqrt(fast::max(dot(_614.xyz, _616.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _623.x;\n            tangent.y = _623.y;\n            tangent.z = _623.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _417, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _417, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _103)\n{\n    return _103.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _103)\n{\n    float3 _306 = cross(model[1].xyz, model[2].xyz);\n    float _309 = (dot(model[0].xyz, _306) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_306 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _309, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _309), texcoord0 * _103.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _214 = _103.fa_stereo.x > 0.5;\n    int _215;\n    if (_214)\n    {\n        _215 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _215 = int(gl_InstanceIndex);\n    }\n    bool _227 = fa_vs_points.data[_215].pos.w < 0.5;\n    bool _251;\n    if (!_227)\n    {\n        int _239;\n        if (_214)\n        {\n            _239 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _239 = int(gl_InstanceIndex);\n        }\n        _251 = ((device float*)&fa_vs_extra.data[_239].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _251 = _227;\n    }\n    if (_251)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_215].pos.xyz;\n    int _268;\n    if (_214)\n    {\n        _268 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _268 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_268].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex)\n{\n    bool _111 = _103.fa_stereo.x > 0.5;\n    bool _121;\n    if (_111)\n    {\n        _121 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _121 = _111;\n    }\n    float4x4 _123;\n    if (_121)\n    {\n        _123 = _103.fa_view_proj_r;\n    }\n    else\n    {\n        _123 = _103.fa_view_proj;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _103)\n{\n    bool _139 = _103.fa_retro.x > 0.0;\n    bool _147;\n    if (_139)\n    {\n        _147 = p.w > 0.0;\n    }\n    else\n    {\n        _147 = _139;\n    }\n    if (_147)\n    {\n        float2 _160 = float2(_103.fa_retro.x * _103.fa_retro.y, _103.fa_retro.x) * 0.5;\n        float4 _161 = p;\n        float _164 = p.w;\n        float _175 = p.w;\n        float2 _176 = (floor(((_161.xy / float2(_164)) * _160) + float2(0.5)) / _160) * _175;\n        p.x = _176.x;\n        p.y = _176.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _103)\n{\n    float2 _188;\n    if (_103.fa_retro.z > 0.5)\n    {\n        _188 = uv * p.w;\n    }\n    else\n    {\n        _188 = uv;\n    }\n    return _188;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _648, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _652;\n    if (has_prev)\n    {\n        _652 = _648.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _652 = has_prev;\n    }\n    fa_vtime = fa_time_now(_103);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _667 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _103);\n    float3 _887 = _667.world_pos;\n    float2 _890 = _667.uv;\n    VertexData param_6 = _667;\n    vertex0(param_6, _103, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _887 = param_6.world_pos;\n    _890 = param_6.uv;\n    float4 _681 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _699 = fa_view_proj_eye(_103, gl_InstanceIndex) * _681;\n    float4 clip = _699;\n    float4 param_7 = _699;\n    float4 _705 = fa_retro_snap(param_7, _103);\n    clip = _705;\n    float2 param_8 = _890;\n    float4 param_9 = _705;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _103);\n    fa_pre_depth = -(_103.fa_light_vp * float4(_887, 1.0)).z;\n    fa_pre_r0 = float3(_103.fa_light_vp[0].x, _103.fa_light_vp[1].x, _103.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_103.fa_light_vp[0].y, _103.fa_light_vp[1].y, _103.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_103.fa_light_vp[0].z, _103.fa_light_vp[1].z, _103.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_652)\n    {\n        fa_vtime.x = _648.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _103);\n        vertex0(param_16, _103, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n        fa_vel_cur = float3((_648.fa_vel_vp * _681).xyw);\n        fa_vel_prev = float3((_648.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _103 [[buffer(0)]], constant fa_vel_params& _648 [[buffer(2)]], constant fa_skin& _417 [[buffer(3)]], constant fa_inst_base& _850 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(_417.fa_skin_info.w);\n    fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _417, gl_VertexIndex);\n    float4x4 param_3 = _850.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _103, gl_InstanceIndex, fa_vs_points, fa_vs_extra, _648, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "inst_name": "_392",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_623",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_827",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _454)\n{\n    int _679 = int(_454.fa_skin_info.y);\n    return (_679 == (-2)) ? fa_anim_header : _679;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _454, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _689 = fa_morph_header(fa_anim_header, _454);\n    if (_689 < 0)\n    {\n        return;\n    }\n    int param = _689;\n    float4 _698 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _704 = min(int(_698.x), 64);\n    int _708 = int(_698.y);\n    int _713 = max(int(_698.z), 1);\n    int _717 = int(_698.w);\n    int _720 = _717 & 1;\n    int _721 = 1 + _720;\n    int _725 = _721 + ((_717 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _708)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _764;\n    for (int i = 0; i < _704; i++)\n    {\n        int param_1 = (_689 + 1) + (i >> 1);\n        float4 _759 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _764 = _759.xy;\n        }\n        else\n        {\n            _764 = _759.zw;\n        }\n        int _782 = ((int(_764.x) * _708) + int(gl_VertexIndex)) * _725;\n        int param_2 = _782;\n        int param_3 = _713;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _764.y);\n        if (shading)\n        {\n            if (_720 != 0)\n            {\n                int param_4 = _782 + 1;\n                int param_5 = _713;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _764.y);\n            }\n            if ((_717 & 2) != 0)\n            {\n                int param_6 = _782 + _721;\n                int param_7 = _713;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _764.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _841 = tangent;\n    float3 _843 = _841.xyz + dt;\n    tangent.x = _843.x;\n    tangent.y = _843.y;\n    tangent.z = _843.z;\n    bool _857;\n    if (shading)\n    {\n        _857 = int(_454.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _857 = shading;\n    }\n    if (_857)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_717 & 2) != 0)\n        {\n            float4 _873 = tangent;\n            float4 _875 = tangent;\n            float4 _880 = tangent;\n            float3 _882 = _880.xyz * rsqrt(fast::max(dot(_873.xyz, _875.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _882.x;\n            tangent.y = _882.y;\n            tangent.z = _882.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _454, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _454, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _420 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _420) & 65535u);\n    return float((weights[i >> 1] >> _420) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _454)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_454.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _466 = int(_454.fa_skin_layout.x);\n    if (_466 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _483 = as_type<float>(weights[i]);\n            int _496 = base + ((int(joints[i]) + ((_483 < 0.0) ? 256 : 0)) * 3);\n            float _499 = abs(_483);\n            int param = _496;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _499);\n            int param_1 = _496 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _499);\n            int param_2 = _496 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _499);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _466)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _551 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_551 == 0.0)\n            {\n                break;\n            }\n            int _562 = base + (param_6 * 3);\n            total += _551;\n            int param_7 = _562;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _551);\n            int param_8 = _562 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _551);\n            int param_9 = _562 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _551);\n        }\n        if ((_466 < 8) && (total > 0.0))\n        {\n            float4 _600 = float4(total);\n            r0 /= _600;\n            r1 /= _600;\n            r2 /= _600;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _321 = cross(model[1].xyz, model[2].xyz);\n    float _324 = (dot(model[0].xyz, _321) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_321 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _324, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _324), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _229 = _119.fa_stereo.x > 0.5;\n    int _230;\n    if (_229)\n    {\n        _230 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _230 = int(gl_InstanceIndex);\n    }\n    bool _242 = fa_vs_points.data[_230].pos.w < 0.5;\n    bool _266;\n    if (!_242)\n    {\n        int _254;\n        if (_229)\n        {\n            _254 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _254 = int(gl_InstanceIndex);\n        }\n        _266 = ((device float*)&fa_vs_extra.data[_254].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _266 = _242;\n    }\n    if (_266)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_230].pos.xyz;\n    int _283;\n    if (_229)\n    {\n        _283 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _283 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_283].tint;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _126 = _119.fa_stereo.x > 0.5;\n    bool _136;\n    if (_126)\n    {\n        _136 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119.fa_view_proj;\n    }\n    return _138;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _154 = _119.fa_retro.x > 0.0;\n    bool _162;\n    if (_154)\n    {\n        _162 = p.w > 0.0;\n    }\n    else\n    {\n        _162 = _154;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / float2(_179)) * _175) + float2(0.5)) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _203;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model()\n{\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, const device fa_vs_points_buf& fa_vs_points, const device fa_vs_extra_buf& fa_vs_extra, constant fa_vel_params& _907, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev)\n{\n    bool _911;\n    if (has_prev)\n    {\n        _911 = _907.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _911 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _926 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1152 = _926.world_pos;\n    float2 _1155 = _926.uv;\n    VertexData param_6 = _926;\n    vertex0(param_6, _119, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n    _1152 = param_6.world_pos;\n    _1155 = param_6.uv;\n    float4 _940 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _958 = fa_view_proj_eye(_119, gl_InstanceIndex) * _940;\n    float4 clip = _958;\n    float4 param_7 = _958;\n    float4 _964 = fa_retro_snap(param_7, _119);\n    clip = _964;\n    float2 param_8 = _1155;\n    float4 param_9 = _964;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _119);\n    fa_pre_depth = -(_119.fa_light_vp * float4(_1152, 1.0)).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_911)\n    {\n        fa_vtime.x = _907.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _119);\n        vertex0(param_16, _119, gl_InstanceIndex, fa_vs_points, fa_vs_extra);\n        fa_vel_cur = float3((_907.fa_vel_vp * _940).xyw);\n        fa_vel_prev = float3((_907.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _907 [[buffer(2)]], constant fa_skin& _454 [[buffer(3)]], constant fa_inst_base& _1101 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _454, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(_454.fa_skin_info.w);\n    float4x4 _1115 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _454);\n    float4x4 param_6 = _1101.fa_base_model * _1115;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _119, gl_InstanceIndex, fa_vs_points, fa_vs_extra, _907, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev);\n    return out;\n}\n\n",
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
            "inst_name": "_429",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_882",
            "msl_buffer_n": 2
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_1078",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _301)\n{\n    int _304 = int(_301.fa_skin_info.y);\n    return (_304 == (-2)) ? fa_anim_header : _304;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _301, thread uint& gl_VertexIndex)\n{\n    int _314 = fa_morph_header(fa_anim_header, _301);\n    if (_314 < 0)\n    {\n        return;\n    }\n    int param = _314;\n    float4 _323 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _329 = min(int(_323.x), 64);\n    int _333 = int(_323.y);\n    int _338 = max(int(_323.z), 1);\n    int _342 = int(_323.w);\n    int _345 = _342 & 1;\n    int _346 = 1 + _345;\n    int _350 = _346 + ((_342 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _333)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _389;\n    for (int i = 0; i < _329; i++)\n    {\n        int param_1 = (_314 + 1) + (i >> 1);\n        float4 _384 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _389 = _384.xy;\n        }\n        else\n        {\n            _389 = _384.zw;\n        }\n        int _407 = ((int(_389.x) * _333) + int(gl_VertexIndex)) * _350;\n        int param_2 = _407;\n        int param_3 = _338;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _389.y);\n        if (shading)\n        {\n            if (_345 != 0)\n            {\n                int param_4 = _407 + 1;\n                int param_5 = _338;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _389.y);\n            }\n            if ((_342 & 2) != 0)\n            {\n                int param_6 = _407 + _346;\n                int param_7 = _338;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _389.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _466 = tangent;\n    float3 _468 = _466.xyz + dt;\n    tangent.x = _468.x;\n    tangent.y = _468.y;\n    tangent.z = _468.z;\n    bool _482;\n    if (shading)\n    {\n        _482 = int(_301.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _482 = shading;\n    }\n    if (_482)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_342 & 2) != 0)\n        {\n            float4 _498 = tangent;\n            float4 _500 = tangent;\n            float4 _505 = tangent;\n            float3 _507 = _505.xyz * rsqrt(fast::max(dot(_498.xyz, _500.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _507.x;\n            tangent.y = _507.y;\n            tangent.z = _507.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _301, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _301, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _184 = cross(model[1].xyz, model[2].xyz);\n    float _188 = (dot(model[0].xyz, _184) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_184 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _188, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _188), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _86 = _78.fa_stereo.x > 0.5;\n    int _87;\n    if (_86)\n    {\n        _87 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _87 = int(gl_InstanceIndex);\n    }\n    bool _105 = fa_vs_points.data[_87].pos.w < 0.5;\n    bool _129;\n    if (!_105)\n    {\n        int _117;\n        if (_86)\n        {\n            _117 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _117 = int(gl_InstanceIndex);\n        }\n        _129 = ((device float*)&fa_vs_extra.data[_117].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _129 = _105;\n    }\n    if (_129)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_87].pos.xyz;\n    int _146;\n    if (_86)\n    {\n        _146 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _146 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_146].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_skin& _301 [[buffer(3)]], constant fa_inst_base& _532 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(_301.fa_skin_info.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _301, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = _532.fa_base_model;\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _78);\n    vertex0(param_9, fa_vs_points, _78, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _78.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_301",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_532",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct extra_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_vs_extra_buf\n{\n    extra_item data[1];\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_inst_base\n{\n    float4x4 fa_base_model;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _304 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _304) & 65535u);\n    return float((weights[i >> 1] >> _304) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _338)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_338.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _351 = int(_338.fa_skin_layout.x);\n    if (_351 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _368 = as_type<float>(weights[i]);\n            int _381 = base + ((int(joints[i]) + ((_368 < 0.0) ? 256 : 0)) * 3);\n            float _384 = abs(_368);\n            int param = _381;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _384);\n            int param_1 = _381 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _384);\n            int param_2 = _381 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _384);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _351)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _436 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_436 == 0.0)\n            {\n                break;\n            }\n            int _447 = base + (param_6 * 3);\n            total += _436;\n            int param_7 = _447;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _436);\n            int param_8 = _447 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _436);\n            int param_9 = _447 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _436);\n        }\n        if ((_351 < 8) && (total > 0.0))\n        {\n            float4 _485 = float4(total);\n            r0 /= _485;\n            r1 /= _485;\n            r2 /= _485;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint)\n{\n    fa_inst_tint = float3(1.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _338)\n{\n    int _564 = int(_338.fa_skin_info.y);\n    return (_564 == (-2)) ? fa_anim_header : _564;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _338, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _574 = fa_morph_header(fa_anim_header, _338);\n    if (_574 < 0)\n    {\n        return;\n    }\n    int param = _574;\n    float4 _583 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _589 = min(int(_583.x), 64);\n    int _593 = int(_583.y);\n    int _598 = max(int(_583.z), 1);\n    int _602 = int(_583.w);\n    int _605 = _602 & 1;\n    int _606 = 1 + _605;\n    int _610 = _606 + ((_602 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _593)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _649;\n    for (int i = 0; i < _589; i++)\n    {\n        int param_1 = (_574 + 1) + (i >> 1);\n        float4 _644 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _649 = _644.xy;\n        }\n        else\n        {\n            _649 = _644.zw;\n        }\n        int _667 = ((int(_649.x) * _593) + int(gl_VertexIndex)) * _610;\n        int param_2 = _667;\n        int param_3 = _598;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _649.y);\n        if (shading)\n        {\n            if (_605 != 0)\n            {\n                int param_4 = _667 + 1;\n                int param_5 = _598;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _649.y);\n            }\n            if ((_602 & 2) != 0)\n            {\n                int param_6 = _667 + _606;\n                int param_7 = _598;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _649.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _726 = tangent;\n    float3 _728 = _726.xyz + dt;\n    tangent.x = _728.x;\n    tangent.y = _728.y;\n    tangent.z = _728.z;\n    bool _742;\n    if (shading)\n    {\n        _742 = int(_338.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _742 = shading;\n    }\n    if (_742)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_602 & 2) != 0)\n        {\n            float4 _758 = tangent;\n            float4 _760 = tangent;\n            float4 _765 = tangent;\n            float3 _767 = _765.xyz * rsqrt(fast::max(dot(_758.xyz, _760.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _767.x;\n            tangent.y = _767.y;\n            tangent.z = _767.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _338, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _338, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _94)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _94.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, const device fa_vs_points_buf& fa_vs_points, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex, const device fa_vs_extra_buf& fa_vs_extra)\n{\n    bool _101 = _94.fa_stereo.x > 0.5;\n    int _102;\n    if (_101)\n    {\n        _102 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _102 = int(gl_InstanceIndex);\n    }\n    bool _120 = fa_vs_points.data[_102].pos.w < 0.5;\n    bool _144;\n    if (!_120)\n    {\n        int _132;\n        if (_101)\n        {\n            _132 = int(gl_InstanceIndex) >> 1;\n        }\n        else\n        {\n            _132 = int(gl_InstanceIndex);\n        }\n        _144 = ((device float*)&fa_vs_extra.data[_132].pos)[3u] < (-1.0);\n    }\n    else\n    {\n        _144 = _120;\n    }\n    if (_144)\n    {\n        v.world_pos = float3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_102].pos.xyz;\n    int _161;\n    if (_101)\n    {\n        _161 = int(gl_InstanceIndex) >> 1;\n    }\n    else\n    {\n        _161 = int(gl_InstanceIndex);\n    }\n    v.color = fa_vs_points.data[_161].tint;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _94 [[buffer(0)]], constant fa_skin& _338 [[buffer(3)]], constant fa_inst_base& _789 [[buffer(6)]], const device fa_vs_extra_buf& fa_vs_extra [[buffer(8)]], const device fa_vs_points_buf& fa_vs_points [[buffer(9)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(_338.fa_skin_info.w);\n    float4x4 _804 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _338);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _338, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = _789.fa_base_model * _804;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _94);\n    vertex0(param_12, fa_vs_points, _94, gl_InstanceIndex, fa_vs_extra);\n    out.gl_Position = _94.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_338",
            "msl_buffer_n": 3
          },
          {
            "slot": 6,
            "stage": "vertex",
            "size": 64,
            "struct_name": "fa_inst_base",
            "inst_name": "_789",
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
