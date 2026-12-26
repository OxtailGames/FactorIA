{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "f34d71c9181911d648c8f4f7689e7e0fdce023e29320ba1ee45bcffa334dab13",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nconstant spvUnsafeArray<float, 63> _5651 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _736, thread float4& gl_FragCoord)\n{\n    float2 _8849;\n    if (_736.fa_retro_b.z > 0.5)\n    {\n        _8849 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8849 = uv;\n    }\n    return _8849;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1697 = _736.fa_cl_info.x < 0.0;\n    bool _1704;\n    if (!_1697)\n    {\n        _1704 = _736.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1704 = _1697;\n    }\n    bool _1712;\n    if (!_1704)\n    {\n        _1712 = _736.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1712 = _1704;\n    }\n    bool _1719;\n    if (!_1712)\n    {\n        _1719 = _736.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1719 = _1712;\n    }\n    bool _1726;\n    if (!_1719)\n    {\n        _1726 = _736.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1726 = _1719;\n    }\n    if (_1726)\n    {\n        return float4(0.0);\n    }\n    float4 _1736 = float4(world_pos, 1.0);\n    float _1742 = dot(_736.fa_cl_vpw, _1736);\n    if (!(_1742 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1764 = float2(dot(_736.fa_cl_vpx, _1736), dot(_736.fa_cl_vpy, _1736)) / float2(_1742);\n    int _1768 = int(_736.fa_cl_grid.x);\n    int _1772 = int(_736.fa_cl_grid.y);\n    int param = (int(_736.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_736.fa_cl_fwd.xyz, world_pos) + _736.fa_cl_fwd.w, _736.fa_cl_grid.w) / _736.fa_cl_grid.w) * _736.fa_cl_grid.z)), 0, int(_736.fa_cl_info.y) - 1) * _1772) + clamp(int(floor(((_1764.y * 0.5) + 0.5) * _736.fa_cl_grid.y)), 0, _1772 - 1)) * _1768)) + clamp(int(floor(((_1764.x * 0.5) + 0.5) * _736.fa_cl_grid.x)), 0, _1768 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1848 = fa_cluster_texel(param, _736, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1848.x), int(_1848.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7594 = dot(_736.fa_ct_fwd.xyz, world_pos) + _736.fa_ct_fwd.w;\n    float _7597 = fwidth(_7594);\n    bool _7600 = _736.fa_ct_b.y > 0.5;\n    bool _7607;\n    if (!_7600)\n    {\n        _7607 = _736.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7607 = _7600;\n    }\n    if (_7607)\n    {\n        fa_rt_slope = fast::min(1.5 * _7597, 0.100000001490116119384765625 * _7594);\n    }\n    fa_cl_ndir = int(_736.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7622 = fa_cluster_lookup(param, _736, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7622.x;\n    fa_cl_local = _7622.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8833 = fa_linear_to_srgb(param);\n        c = _8833;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8841 = fa_srgb_to_linear(param_1);\n            c = _8841;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _619;\n    if (bool(i.front_facing))\n    {\n        _619 = i.world_normal;\n    }\n    else\n    {\n        _619 = -i.world_normal;\n    }\n    float3 _643 = fast::normalize(i.world_tangent.xyz - (_619 * dot(_619, i.world_tangent.xyz)));\n    float3 _670 = fast::normalize(((_643 * m.x) + ((cross(_619, _643) * i.world_tangent.w) * m.y)) + (_619 * m.z));\n    float3 _673;\n    if (bool(i.front_facing))\n    {\n        _673 = _670;\n    }\n    else\n    {\n        _673 = -_670;\n    }\n    return _673;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _736, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w));\n    float param = _736.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8995 = fa_tex_fix(param_2, param_3);\n    float4 _12434 = base_t;\n    _12434.x = _8995.x;\n    _12434.y = _8995.y;\n    _12434.z = _8995.z;\n    base_t = _12434;\n    float4 _9009 = (_12434 * _736.fa_base_color) * i.vertex_color;\n    float3 _12140 = i.world_normal;\n    float2 _12163 = float2(0.0);\n    if (_736.fa_maps.z > 0.5)\n    {\n        float param_4 = _736.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9044 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9044 * 2.0) - float3(1.0);\n        bool _9051 = _736.fa_layers_f.w > 0.5;\n        bool _9058;\n        if (_9051)\n        {\n            _9058 = _736.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _9058 = _9051;\n        }\n        if (_9058)\n        {\n            _12163 = m.xy;\n        }\n        else\n        {\n            float3 _9067 = m;\n            float2 _9069 = _9067.xy * _736.fa_maps.x;\n            float3 _12442 = _9067;\n            _12442.x = _9069.x;\n            _12442.y = _9069.y;\n            m = _12442;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12442;\n            _12140 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w));\n    float param_10 = _736.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _9099 = fa_tex_fix(param_12, param_13);\n    float4 _12445 = mrt;\n    _12445.x = _9099.x;\n    _12445.y = _9099.y;\n    _12445.z = _9099.z;\n    mrt = _12445;\n    float4 _9129 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w));\n    float param_14 = _736.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _9129.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _9140 = fa_tex_fix(param_16, param_17);\n    float param_18 = _736.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _9172 = fa_tex_fix(param_20, param_21);\n    float _12145 = _736.fa_layers_a.x;\n    float _12146 = _736.fa_layers_a.y;\n    float _12149 = _736.fa_layers_a.z;\n    float _12148 = _736.fa_layers_b.w;\n    float _12151 = _736.fa_layers_c.x;\n    if (_736.fa_layers_c.z > 0.5)\n    {\n        if (mod(_736.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _12145 *= _9140.y;\n            _12146 *= _9140.z;\n            _12148 *= _9129.w;\n        }\n        if (_736.fa_layers_c.z > 1.5)\n        {\n            _12149 *= mrt.x;\n            _12151 *= mrt.w;\n        }\n    }\n    return Surface{ _9009.xyz, _9009.w, _12140, fast::clamp(_736.fa_pbr.x * _9099.z, 0.0, 1.0), fast::clamp(_736.fa_pbr.y * _9099.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_736.fa_maps.y * (_9140.x - 1.0)), _736.fa_emissive.xyz + (_736.fa_model_emissive.xyz * _9172), _12145, _12146, _736.fa_layers_b.xyz, _12148, _12149, _736.fa_layers_a.w, _12151, _736.fa_layers_c.y, _736.fa_layers_d.xyz, _736.fa_tr_a.x, _736.fa_tr_a.y, _736.fa_tr_b.xyz, _736.fa_tr_a.z, _736.fa_layers_e.x, _736.fa_layers_e.y, _736.fa_layers_e.z, _736.fa_layers_f.xyz, _736.fa_layers_e.w, _12163 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1928 = rect.zw - rect.xy;\n    float2 _1932 = _1928 * atlas;\n    float2 _1936 = ddx * _1932;\n    float2 _1940 = ddy * _1932;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1928)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1936, _1936), dot(_1940, _1940)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1973 = _736.fa_counts.y < 0.5;\n    bool _1980;\n    if (!_1973)\n    {\n        _1980 = _736.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1980 = _1973;\n    }\n    if (_1980)\n    {\n        return;\n    }\n    float3 _1986 = dfdx(world_pos);\n    float3 _1989 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1993 = fa_cluster_texel(param, _736, fa_light_tex, fa_shadow_smp);\n    int _1997 = int(_1993.w);\n    if (_1997 < 1)\n    {\n        return;\n    }\n    int _2007 = int(_736.fa_counts.y + 0.5);\n    int param_1 = _2007;\n    float4 _2011 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2014 = _2011.yz;\n    int _2018 = int(_2011.w);\n    int param_2 = _2007 + 1;\n    float4 _2023 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2024 = _2023.x;\n    int _2030 = int(_736.fa_counts.w + 0.5) - 1;\n    int _2034 = int(_1993.z);\n    float3 _2299;\n    for (int k = 0; k < _1997; k++)\n    {\n        int _2047 = _2034 + k;\n        int param_3 = _2018 + (_2047 >> 2);\n        int _2064 = (_2007 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2047 & 3]) * 7);\n        int param_4 = _2064 + 6;\n        float4 _2069 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2069.w + 0.5) >> _2030) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2064;\n        float4 _2084 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2064 + 1;\n        float4 _2089 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2064 + 2;\n        float4 _2094 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2097 = _2084.xyz;\n        float _2102 = dot(_2097, world_pos) + _2084.w;\n        float3 _2104 = _2089.xyz;\n        float _2109 = dot(_2104, world_pos) + _2089.w;\n        float3 _2111 = _2094.xyz;\n        float _2116 = dot(_2111, world_pos) + _2094.w;\n        bool _2121 = abs(_2102) > 0.5;\n        bool _2129;\n        if (!_2121)\n        {\n            _2129 = abs(_2109) > 0.5;\n        }\n        else\n        {\n            _2129 = _2121;\n        }\n        bool _2137;\n        if (!_2129)\n        {\n            _2137 = abs(_2116) > 0.5;\n        }\n        else\n        {\n            _2137 = _2129;\n        }\n        if (_2137)\n        {\n            continue;\n        }\n        float _2152 = fast::clamp(dot(geo_normal, fast::normalize(_2111)) * _2069.z, 0.0, 1.0);\n        if (_2152 <= 0.0)\n        {\n            continue;\n        }\n        float _2172 = (fast::clamp((0.5 - abs(_2116)) * 10.0, 0.0, 1.0) * _2152) * _2069.x;\n        float2 _2180 = float2(_2102 + 0.5, 0.5 - _2109);\n        float2 _2190 = float2(dot(_2097, _1986), dot(_2104, _1986));\n        float2 _2200 = float2(dot(_2097, _1989), dot(_2104, _1989));\n        int param_8 = _2064 + 5;\n        float4 _2205 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2064 + 3;\n        float4 _2210 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2064 + 4;\n        float4 _2215 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2205.xyz;\n        bool _2225 = _2210.z > _2210.x;\n        if (_2225)\n        {\n            float4 param_11 = _2210;\n            float2 param_12 = _2180;\n            float2 param_13 = _2014;\n            float2 param_14 = _2190;\n            float2 param_15 = _2200;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2024 > 0.5) && (_2024 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2251 = fa_dc_to_linear(param_16);\n                float4 _12241 = tx;\n                _12241.x = _2251.x;\n                _12241.y = _2251.y;\n                _12241.z = _2251.z;\n                tx = _12241;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2172 * tex_a) * _2205.w, 0.0, 1.0)));\n        if (_2215.z > _2215.x)\n        {\n            float4 param_17 = _2215;\n            float2 param_18 = _2180;\n            float2 param_19 = _2014;\n            float2 param_20 = _2190;\n            float2 param_21 = _2200;\n            float4 _2295 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2024 > 1.5)\n            {\n                float3 param_22 = _2295.xyz;\n                float3 _2305 = fa_dc_to_srgb(param_22);\n                _2299 = _2305;\n            }\n            else\n            {\n                _2299 = _2295.xyz;\n            }\n            float3 _2314 = (_2299 * 2.0) - float3(1.0);\n            float2 _2319 = _2314.xy * _2069.y;\n            float3 _2341 = (fast::normalize(_2097) * _2319.x) + (fast::normalize(_2104) * _2319.y);\n            float3 _2344 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2344, fast::normalize((_2344 * fast::max(_2314.z, 0.0500000007450580596923828125)) + (_2341 - (_2344 * dot(_2344, _2341)))), float3(fast::clamp(_2172 * (_2225 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _9501 = ix < org.x;\n    bool _9510;\n    if (!_9501)\n    {\n        _9510 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9510 = _9501;\n    }\n    bool _9518;\n    if (!_9510)\n    {\n        _9518 = iz < org.y;\n    }\n    else\n    {\n        _9518 = _9510;\n    }\n    bool _9527;\n    if (!_9518)\n    {\n        _9527 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9527 = _9518;\n    }\n    if (_9527)\n    {\n        return 0.0;\n    }\n    int _9537 = ((ix & 31) * 32) + (iz & 31);\n    int _9542 = base + (_9537 >> 2);\n    float4 _9553 = fa_light_tex.read(uint2(int2(_9542 & 1023, _9542 >> 10)), 0);\n    int _9556 = _9537 & 3;\n    float _9560;\n    if (_9556 == 0)\n    {\n        _9560 = _9553.x;\n    }\n    else\n    {\n        float _9568;\n        if (_9556 == 1)\n        {\n            _9568 = _9553.y;\n        }\n        else\n        {\n            float _9576;\n            if (_9556 == 2)\n            {\n                _9576 = _9553.z;\n            }\n            else\n            {\n                _9576 = _9553.w;\n            }\n            _9568 = _9576;\n        }\n        _9560 = _9568;\n    }\n    return float(y < (_9560 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_736.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9606 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9611 = _9606.xz - float2(0.5);\n    float2 _9614 = floor(_9611);\n    float2 _9618 = _9611 - _9614;\n    int _9622 = int(_9614.x);\n    int _9626 = int(_9614.y);\n    int _9630 = int(_736.fa_weather3.x);\n    int2 _9638 = int2(int(_736.fa_weather3.y), int(_736.fa_weather3.z));\n    int param = _9622;\n    int param_1 = _9626;\n    float _9646 = _9606.y;\n    float param_2 = _9646;\n    int param_3 = _9630;\n    int2 param_4 = _9638;\n    int _9654 = _9622 + 1;\n    int param_5 = _9654;\n    int param_6 = _9626;\n    float param_7 = _9646;\n    int param_8 = _9630;\n    int2 param_9 = _9638;\n    int _9668 = _9626 + 1;\n    int param_10 = _9622;\n    int param_11 = _9668;\n    float param_12 = _9646;\n    int param_13 = _9630;\n    int2 param_14 = _9638;\n    int param_15 = _9654;\n    int param_16 = _9668;\n    float param_17 = _9646;\n    int param_18 = _9630;\n    int2 param_19 = _9638;\n    float _9698 = _9618.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9698), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9698), _9618.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _736)\n{\n    return _736.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _9288 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _9298 = _9288 + float3(dot(_9288, _9288.yzx + float3(33.3300018310546875)));\n    return fract((_9298.x + _9298.y) * _9298.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _9312 = floor(p);\n    float2 _9315 = fract(p);\n    float2 _9323 = (_9315 * _9315) * (float2(3.0) - (_9315 * 2.0));\n    float2 _9328 = mod(_9312, float2(period));\n    float2 _9335 = mod(_9312 + float2(1.0), float2(period));\n    float2 param = _9328;\n    float2 param_1 = float2(_9335.x, _9328.y);\n    float _9347 = _9323.x;\n    float2 param_2 = float2(_9328.x, _9335.y);\n    float2 param_3 = _9335;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9347), mix(fa_hash21(param_2), fa_hash21(param_3), _9347), _9323.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _736)\n{\n    float _9390 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9390 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _9398 = xz * 3.0;\n    float2 _9404 = mod(floor(_9398), float2(3840.0));\n    float2 param = _9404 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _9422 = fract(_9398) - float2(0.5);\n    float2 param_1 = _9404 + float2(3.0);\n    float2 param_2 = _9404 + float2(29.0);\n    float2 _9440 = _9422 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _9404 + float2(17.0);\n    float _9452 = fract((_736.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _9455 = length(_9440);\n    float _9460 = _9455 - (_9452 * 0.3499999940395355224609375);\n    return (_9440 / float2(fast::max(_9455, 9.9999997473787516355514526367188e-05))) * ((sin(_9460 * 70.0) * (((1.0 - _9452) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9460)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_9422.x), abs(_9422.y))))) * _9390);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9714 = fast::clamp(_736.fa_weather.x, 0.0, 1.0);\n    float wet = _9714;\n    float _9718 = fast::clamp(_736.fa_weather.y, 0.0, 1.0);\n    float snow = _9718;\n    float _9722 = fast::clamp(_736.fa_weather.w, 0.0, 1.0);\n    float pud = _9722;\n    if (((_9714 <= 0.0) && (_9718 <= 0.0)) && (_9722 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9740 = 1.0 - fa_shelter(param, _736, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9742 = wet;\n    float _9743 = _9742 * _9740;\n    wet = _9743;\n    float _9745 = snow;\n    float _9746 = _9745 * _9740;\n    snow = _9746;\n    float _9748 = pud;\n    float _9749 = _9748 * _9740;\n    pud = _9749;\n    if (((_9743 <= 0.0) && (_9746 <= 0.0)) && (_9749 <= 0.0))\n    {\n        return;\n    }\n    float3 _9764 = s.normal;\n    float _9768 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9764).y);\n    float _9771 = s.metallic;\n    float _9773 = 1.0 - fast::clamp(_9771, 0.0, 1.0);\n    float _9777 = 1.0 - _9768;\n    float _9778 = wet * _9777;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9778) * _9773));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9778);\n    float _9801 = (0.300000011920928955078125 * _9778) * _9773;\n    if (_9801 > s.clearcoat)\n    {\n        s.clearcoat = _9801;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9814;\n    if (pud > 0.0)\n    {\n        _9814 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9814 = 0.0;\n    }\n    if (_9814 > 0.0)\n    {\n        float2 _9832 = fa_world_pos.xz + fa_weather_origin(_736);\n        float2 param_1 = _9832 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9832 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9865 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9814) * _9777;\n        if (_9865 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9865));\n            float _9880 = fast::clamp(_736.fa_weather2.x, 0.0, 1.0);\n            if (_9880 > 0.0)\n            {\n                float2 param_5 = _9832;\n                float param_6 = _9880;\n                float param_7 = fa_footprint;\n                float2 _9892 = fa_ripples(param_5, param_6, param_7, _736);\n                n += (float3(_9892.x, 0.0, _9892.y) * _9865);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9865));\n            s.metallic *= (1.0 - _9865);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9865);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9865);\n            s.clearcoat = fast::max(s.clearcoat, _9865);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_736.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9768 * 0.949999988079071044921875));\n    s.metallic *= _9777;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9768);\n    s.clearcoat *= _9777;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _5576 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5584 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5587 = int(_5576);\n    int _5590 = int(_5584);\n    float _5600 = _5584 - float(_5590);\n    int _5655 = (_5587 * 9) + _5590;\n    int _5675 = ((_5587 + 1) * 9) + _5590;\n    return mix(mix(_5651[_5655], _5651[_5655 + 1], _5600), mix(_5651[_5675], _5651[_5675 + 1], _5600), _5576 - float(_5587));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _12049 = false;\n    float _12050 = 1.0;\n    float _12051 = 1.0;\n    float _12052 = 1.0;\n    float _12053 = 0.0;\n    float _12054 = 0.0;\n    float _12055 = 0.0;\n    float _12056 = 0.0;\n    float _12058 = 1.0;\n    bool _12059 = false;\n    float3 _12060 = float3(0.0);\n    float _12061 = 1.0;\n    float _12062 = 1.0;\n    float _12063 = 1.0;\n    float _12064 = 0.0;\n    float _12065 = 0.0;\n    float3 _12066 = float3(1.0, 0.0, 0.0);\n    float3 _12067 = float3(0.0, 0.0, 1.0);\n    float _12068 = 1.0;\n    float _12069 = 1.0;\n    bool _12070 = false;\n    float _12071 = 0.0;\n    float3 _12072 = float3(1.0, 0.0, 0.0);\n    float _12073 = 0.0;\n    float _12074 = 0.0;\n    float3 _12075 = float3(1.0);\n    float _12076 = 0.0;\n    float _5734 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5738 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5743 = (_5734 != 1.0) || (_5738 != 1.5);\n    bool _5751;\n    if (!_5743)\n    {\n        _5751 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5751 = _5743;\n    }\n    if (_5751)\n    {\n        float _5759 = (_5738 - 1.0) / (_5738 + 1.0);\n        f0 = mix(fast::min(float3(_5759 * _5759) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5734, s.albedo, float3(metallic));\n        _12050 = mix(_5734, 1.0, metallic);\n        _12049 = true;\n    }\n    float _5786 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5786 > 0.0)\n    {\n        float _5794 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12053 = _5786;\n        _12054 = _5794;\n        float _5801 = _5794 * _5794;\n        _12055 = _5801;\n        _12056 = _5801 * _5801;\n        float _5813 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12058 = _5813;\n        _12051 = 1.0 - (_5786 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5813, 0.0, 1.0), 5.0))));\n        _12049 = true;\n    }\n    float3 _5832 = fast::max(s.sheen_color, float3(0.0));\n    float _5841 = fast::max(_5832.x, fast::max(_5832.y, _5832.z));\n    if (_5841 > 0.0)\n    {\n        float _5849 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12059 = true;\n        _12060 = _5832;\n        _12061 = _5849;\n        _12062 = _5849 * _5849;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5849;\n        float _5866 = fa_sheen_albedo(param, param_1);\n        _12064 = _5866;\n        _12063 = 1.0 - fast::min(_5841 * _5866, 1.0);\n        _12049 = true;\n    }\n    _12052 = _12051 * _12063;\n    float _5885 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5885 != 0.0)\n    {\n        float3 _5900 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5900;\n        if (dot(_5900, _5900) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5916 = t;\n        float3 _5917 = fast::normalize(_5916);\n        t = _5917;\n        float3 _5942 = fast::normalize((_5917 * cos(s.anisotropy_rotation)) + ((cross(n, _5917) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12066 = _5942;\n        _12067 = cross(n, _5942);\n        float _5952 = roughness * roughness;\n        float _5958 = mix(_5952, 1.0, _5885 * _5885);\n        bool _5960 = _5885 > 0.0;\n        _12068 = _5960 ? _5958 : _5952;\n        _12069 = _5960 ? _5952 : _5958;\n        _12065 = _5885;\n        _12049 = true;\n    }\n    float _5977 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5977 > 0.0)\n    {\n        float3 _5992 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5992;\n        if (dot(_5992, _5992) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6007 = t_1;\n        float3 _6008 = fast::normalize(_6007);\n        t_1 = _6008;\n        float3 _6017 = cross(n, _6008) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12072 = fast::normalize((t_1 * s.hair_flow.x) + (_6017 * s.hair_flow.y));\n        }\n        else\n        {\n            _12072 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6017 * sin(s.anisotropy_rotation)));\n        }\n        _12070 = true;\n        _12071 = _5977;\n        _12073 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _12074 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12075 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _12076 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5977;\n        _12049 = true;\n    }\n    return FaLayers{ short(_12049), _12050, _12051, _12052, _12053, _12054, _12055, _12056, i.world_normal, _12058, short(_12059), _12060, _12061, _12062, _12063, _12064, _12065, _12066, _12067, _12068, _12069, short(_12070), _12071, _12072, _12073, _12074, _12075, _12076 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _736, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_736.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4734 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4734;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _736)\n{\n    return 1.0 + (3.0 * fast::clamp(_736.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _736, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5387 = (1.0 - _736.fa_rpa_tile.w) - _736.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5392 = _736.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5387 > 0.0005000000237487256526947021484375)\n    {\n        if (_5392)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _736.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _736, fa_env_smp, fa_probe_atlas) * _5387;\n            }\n        }\n        else\n        {\n            amb = _736.fa_ambient.xyz * _5387;\n        }\n    }\n    bool _5443 = _736.fa_rpa_tile.w > 0.0;\n    if (_5443)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _736.fa_rpa_tile.xy;\n            float param_4 = _736.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _736, fa_env_smp, fa_probe_atlas) * _736.fa_rpa_tile.w);\n        }\n    }\n    bool _5474 = _736.fa_rpb_tile.w > 0.0;\n    if (_5474)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _736.fa_rpb_tile.xy;\n            float param_7 = _736.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _736, fa_env_smp, fa_probe_atlas) * _736.fa_rpb_tile.w);\n        }\n    }\n    if ((_5392 || _5443) || _5474)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_736);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4754 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4757 = _4754.x;\n    float _4759 = _4754.z;\n    float2 e = float2(_4757, _4759);\n    if (_4754.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4759)) * ((_4757 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4757)) * ((_4759 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9980 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9985 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9990 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9995 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9998 = _9995.z < 0.5;\n    bool _10006;\n    if (!_9998)\n    {\n        _10006 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _10006 = _9998;\n    }\n    if (_10006)\n    {\n        return float3(0.0);\n    }\n    float _10013 = fast::max(_9980.w, 9.9999997473787516355514526367188e-05);\n    float3 _10016 = _9985.xyz;\n    float3 _10020 = _9980.xyz;\n    float3 _10024 = (fa_world_pos - _10020) / float3(_10013);\n    float3 _10033 = fast::min(_10024 + float3(0.5), (_10016 - float3(0.5)) - _10024);\n    float _10042 = fast::min(_10033.x, fast::min(_10033.y, _10033.z));\n    if (!(_10042 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _10057 = _10016 - float3(1.0);\n    float3 _10058 = fast::clamp(_10024, float3(0.0), _10057);\n    float3 _10066 = fast::min(floor(_10058), fast::max(_10016 - float3(2.0), float3(0.0)));\n    float3 _10070 = _10058 - _10066;\n    float3 _10081 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10013));\n    int _10086 = int(_9990.y + 0.5);\n    float _10091 = 0.3257350027561187744140625 * n.y;\n    float _10095 = 0.3257350027561187744140625 * n.z;\n    float _10099 = 0.3257350027561187744140625 * n.x;\n    float _10106 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10113 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10122 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10129 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10142 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _10149 = 8 + int(_9995.w);\n    float _10176;\n    float _10189;\n    float _10203;\n    for (int k = 0; k < _10149; k++)\n    {\n        float _10162 = float(k & 1);\n        float _10166 = float((k >> 1) & 1);\n        float _10170 = float((k >> 2) & 1);\n        if (_10162 > 0.5)\n        {\n            _10176 = _10070.x;\n        }\n        else\n        {\n            _10176 = 1.0 - _10070.x;\n        }\n        if (_10166 > 0.5)\n        {\n            _10189 = _10070.y;\n        }\n        else\n        {\n            _10189 = 1.0 - _10070.y;\n        }\n        if (_10170 > 0.5)\n        {\n            _10203 = _10070.z;\n        }\n        else\n        {\n            _10203 = 1.0 - _10070.z;\n        }\n        float _10213 = (_10176 * _10189) * _10203;\n        if (!(_10213 > 0.0))\n        {\n            continue;\n        }\n        float3 _10226 = fast::min(_10066 + float3(_10162, _10166, _10170), _10057);\n        int _10246 = int(((_9990.x + _10226.x) + (_9985.x * (_10226.y + (_9985.y * _10226.z)))) + 0.5);\n        float2 _10260 = float2(float(_10246 % _10086) * 10.0, 1024.0 + (float(_10246 / _10086) * 11.0));\n        float2 param_4 = _10260 + float2(9.5, 10.5);\n        float4 _10268 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _10271 = _10268.y < 0.5;\n        bool _10280;\n        if (!_10271)\n        {\n            _10280 = _10268.x > _9995.y;\n        }\n        else\n        {\n            _10280 = _10271;\n        }\n        if (_10280)\n        {\n            continue;\n        }\n        float3 _10292 = _10081 - (_10020 + (_10226 * _10013));\n        float _10295 = length(_10292);\n        float3 _10301 = _10292 / float3(fast::max(_10295, 9.9999997473787516355514526367188e-05));\n        float _10311 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_10301, n) + 1.0) * 0.5);\n        float w = _10213 * (_10311 * _10311);\n        float3 param_5 = _10301;\n        float2 param_6 = (_10260 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _10330 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _10337 = _10295 / fast::max(_9990.z, 9.9999997473787516355514526367188e-05);\n        float _10340 = _10330.x;\n        if (_10337 > _10340)\n        {\n            float _10353 = fast::max(_10330.y - (_10340 * _10340), 0.0);\n            float _10358 = _10337 - _10340;\n            float _10367 = _10353 / fast::max(_10353 + (_10358 * _10358), 9.9999999600419720025001879548654e-13);\n            w *= ((_10367 * _10367) * _10367);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _10260 + float2(0.5, 10.5);\n        float2 param_8 = _10260 + float2(1.5, 10.5);\n        float2 param_9 = _10260 + float2(2.5, 10.5);\n        float2 param_10 = _10260 + float2(3.5, 10.5);\n        float2 param_11 = _10260 + float2(4.5, 10.5);\n        float2 param_12 = _10260 + float2(5.5, 10.5);\n        float2 param_13 = _10260 + float2(6.5, 10.5);\n        float2 param_14 = _10260 + float2(7.5, 10.5);\n        float2 param_15 = _10260 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _10091)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _10095)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _10099)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _10106)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _10113)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _10122)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _10129)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _10142)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_10042 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10491;\n    if (_736.fa_gi.z > 0.5)\n    {\n        _10491 = _9995.x;\n    }\n    else\n    {\n        _10491 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9990.w * _10491);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _10512 = _736.fa_stereo_px.x > 0.0;\n    bool _10520;\n    if (_10512)\n    {\n        _10520 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n    }\n    else\n    {\n        _10520 = _10512;\n    }\n    float4 _10521;\n    if (_10520)\n    {\n        _10521 = _736.fa_camera_pos_r;\n    }\n    else\n    {\n        _10521 = _736.fa_camera_pos;\n    }\n    float3 _10533 = fast::normalize(_10521.xyz - fa_world_pos);\n    int _10538 = int(_736.fa_gi.x + 0.5);\n    int _10543 = int(_736.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10543) && (k < 8); k++)\n    {\n        int param = _10538 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10533;\n        float3 _10568 = fa_gi_grid(param, param_1, param_2, param_3, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _10573 = param_3 * left;\n        acc += (_10568 * _10573);\n        left -= _10573;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_736.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10602 = fa_gi_light(param, param_1, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _10602;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _736, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_736.fa_gi_px.x > 0.5)\n    {\n        float4 _10644 = float4(fa_world_pos, 1.0);\n        float2 _10663 = float2(dot(_736.fa_ct_vpx, _10644), dot(_736.fa_ct_vpy, _10644)) / float2(fast::max(dot(_736.fa_ct_vpw, _10644), 9.9999997473787516355514526367188e-05));\n        float _10672;\n        if (_736.fa_ct_a.y > 0.5)\n        {\n            _10672 = (_10663.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10672 = 0.5 - (_10663.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_10663.x * 0.5) + 0.5, _10672) * _736.fa_ct_a.zw), int2(0), int2(_736.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_736.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _736.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _736, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_736.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_736.fa_cl_info.x) + int(_736.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _736, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _736)\n{\n    return li * ((_736.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _736) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _7564;\n    if (fa_lm.z > 0.5)\n    {\n        _7564 = 0.0;\n    }\n    else\n    {\n        _7564 = 1.0 - fast::clamp(_736.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _7575 = _7564 < 1.0;\n    bool _7581;\n    if (_7575)\n    {\n        int param = li;\n        _7581 = fa_light_baked(param, _736, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _7581 = _7575;\n    }\n    return _7581 ? _7564 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _736) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _736);\n    float3 _7795 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _7801;\n    if (fa_light_type(param_2, _736, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _7801 = fast::normalize(_7795);\n    }\n    else\n    {\n        _7801 = fast::normalize(_7795 - world_pos);\n    }\n    float3 _7816;\n    if (dot(gn, _7801) < 0.0)\n    {\n        _7816 = -gn;\n    }\n    else\n    {\n        _7816 = gn;\n    }\n    return _7816;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _923 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _936 = (c - (ru * hx)) - p;\n        float3 _942 = ru * (2.0 * hx);\n        float _948 = fast::max(dot(_942, _942), 9.9999999392252902907785028219223e-09);\n        float _952 = dot(_936, _942);\n        float t = fast::clamp((-_952) / _948, 0.0, 1.0);\n        if (_923)\n        {\n            float _967 = dot(r, _942);\n            float _973 = _948 - (_967 * _967);\n            if (abs(_973) > (9.9999997473787516355514526367188e-06 * _948))\n            {\n                t = fast::clamp(((dot(r, _936) * _967) - _952) / _973, 0.0, 1.0);\n            }\n        }\n        return (p + _936) + (_942 * t);\n    }\n    float3 q = p;\n    float _1005 = dot(r, axis);\n    bool _1013;\n    if (_923)\n    {\n        _1013 = abs(_1005) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1013 = _923;\n    }\n    if (_1013)\n    {\n        float _1023 = dot(c - p, axis) / _1005;\n        if (_1023 > 0.0)\n        {\n            q = p + (r * _1023);\n        }\n    }\n    float3 _1036 = q - c;\n    float2 xy = float2(dot(_1036, ru), dot(_1036, uu));\n    if (shape > 0.5)\n    {\n        float _1051 = length(xy);\n        if (_1051 > hx)\n        {\n            xy *= (hx / _1051);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _685 = abs(d);\n    float _687 = _685.x;\n    float _689 = _685.y;\n    bool _690 = _687 >= _689;\n    bool _698;\n    if (_690)\n    {\n        _698 = _687 >= _685.z;\n    }\n    else\n    {\n        _698 = _690;\n    }\n    int _699;\n    if (_698)\n    {\n        _699 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _713;\n        if (_689 >= _685.z)\n        {\n            _713 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _713 = (d.z > 0.0) ? 4 : 5;\n        }\n        _699 = _713;\n    }\n    return _699;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _843 = dot(d, right);\n    float _847 = dot(d, up);\n    float _858;\n    if (((_843 * _843) + (_847 * _847)) > 1.0000000133514319600180897396058e-10)\n    {\n        _858 = precise::atan2(_847, _843) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _858 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_858 - floor(_858)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1089 = fa_light_base(param, _736);\n    bool _1093 = _736.fa_ambient.w > 4.5;\n    int param_1 = _1089;\n    float4 _1097 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1089 + 1;\n    float4 _1102 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1105 = _1102.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1117 = _1093 && (_1105 > 2.5);\n    fa_light_is_area = _1117;\n    bool _1119 = _1105 < 0.5;\n    float3 l;\n    if (_1119)\n    {\n        l = fast::normalize(_1097.xyz);\n        if (_1093)\n        {\n            int param_3 = _1089 + 6;\n            float4 _1133 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1133.z > 0.5)\n            {\n                int param_4 = _1089 + 4;\n                float4 _1143 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1089 + 5;\n                float4 _1148 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1133.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1143.xyz) * _1143.w, (-dot(world_pos, _1148.xyz)) * _1148.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1178 = _1097.xyz;\n        float3 _1180 = _1178 - world_pos;\n        float3 to_light = _1180;\n        float _1183 = length(_1180);\n        float reach = _1183;\n        bool front = true;\n        if (_1117)\n        {\n            int param_8 = _1089 + 7;\n            reach = fast::max(_1183 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1089 + 4;\n            float4 _1207 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1089 + 5;\n            float4 _1212 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1089 + 6;\n            float4 _1217 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1218 = _1217.w;\n            int param_12 = _1089 + 2;\n            float3 _1225 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1227 = _1218 > 1.5;\n            bool _1235;\n            if (!_1227)\n            {\n                _1235 = dot(_1225, to_light) < 0.0;\n            }\n            else\n            {\n                _1235 = _1227;\n            }\n            front = _1235;\n            float3 r = float3(0.0);\n            bool _1242 = _736.fa_stereo_px.x > 0.0;\n            bool _1253;\n            if (_1242)\n            {\n                _1253 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n            }\n            else\n            {\n                _1253 = _1242;\n            }\n            float4 _1254;\n            if (_1253)\n            {\n                _1254 = _736.fa_camera_pos_r;\n            }\n            else\n            {\n                _1254 = _736.fa_camera_pos;\n            }\n            float3 _1267 = _1254.xyz - world_pos;\n            bool _1271 = dot(n, n) > 0.5;\n            bool _1279;\n            if (_1271)\n            {\n                _1279 = dot(_1267, _1267) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1279 = _1271;\n            }\n            if (_1279)\n            {\n                r = reflect(-fast::normalize(_1267), fast::normalize(n));\n            }\n            float3 param_13 = _1178;\n            float3 param_14 = _1225;\n            float3 param_15 = _1207.xyz;\n            float3 param_16 = _1212.xyz;\n            float param_17 = _1207.w;\n            float param_18 = _1212.w;\n            float param_19 = _1218;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1315 = length(to_light);\n        dist = _1315;\n        l = to_light / float3(fast::max(_1315, 9.9999997473787516355514526367188e-05));\n        float _1329 = reach / fast::max(_1097.w, 0.001000000047497451305389404296875);\n        float _1335 = fast::clamp(1.0 - (_1329 * _1329), 0.0, 1.0);\n        float _1337;\n        if (front)\n        {\n            _1337 = _1335 * _1335;\n        }\n        else\n        {\n            _1337 = 0.0;\n        }\n        atten = _1337;\n        bool _1348 = _1105 < 2.5;\n        if ((_1105 > 1.5) && _1348)\n        {\n            int param_22 = _1089 + 2;\n            float4 _1356 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1366 = _1356.w;\n            int param_23 = _1089 + 3;\n            float4 _1371 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1372 = _1371.x;\n            float cos_inner = _1372;\n            if (_1372 > 1.5)\n            {\n                cos_inner = mix(_1366, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1366, cos_inner, dot(-l, fast::normalize(_1356.xyz)));\n        }\n        if (_1093 && (_1105 < 1.5))\n        {\n            int param_24 = _1089 + 6;\n            float4 _1396 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1396.z > 0.5)\n            {\n                float3 _1404 = -to_light;\n                int param_25 = _1089 + 4;\n                int param_26 = _1089 + 5;\n                float3 _1418 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1422 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1431 = float3(dot(_1404, _1418), dot(_1404, _1422), dot(_1404, cross(_1418, _1422)));\n                float3 param_27 = _1431;\n                int _1435 = fa_cube_face(param_27);\n                int param_28 = _1435;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1462 = float2(dot(_1431, cross(param_29, param_30)), dot(_1431, param_30)) / float2(fast::max(dot(_1431, param_29), 9.9999997473787516355514526367188e-05));\n                int _1466 = _1435 / 3;\n                float2 param_31 = _1396.xy + (float2(float(_1435 - (_1466 * 3)), float(_1466)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1462.x), 0.5 - (0.5 * _1462.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1089 + 7;\n            float4 _1496 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1496.z > 0.5)\n            {\n                int param_34 = _1089 + 2;\n                int param_35 = _1089 + 4;\n                int param_36 = _1089 + 5;\n                float2 param_37 = _1496.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1093 && _1348)\n            {\n                int param_42 = _1089 + 6;\n                float4 _1543 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1089 + 7;\n                float4 _1548 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1551 = _1543.z > 0.5;\n                bool _1558;\n                if (!_1551)\n                {\n                    _1558 = _1548.z > 0.5;\n                }\n                else\n                {\n                    _1558 = _1551;\n                }\n                if (_1558)\n                {\n                    int param_44 = _1089 + 2;\n                    float4 _1565 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1569 = fast::normalize(_1565.xyz);\n                    int param_45 = _1089 + 4;\n                    float4 _1574 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1089 + 5;\n                    float4 _1579 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1551)\n                    {\n                        float3 _1587 = -to_light;\n                        float _1594 = _1565.w;\n                        float _1610 = 0.5 / fast::max(dot(_1587, _1569) * (sqrt(fast::max(1.0 - (_1594 * _1594), 0.0)) / fast::max(_1594, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1543.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1587, _1574.xyz) * _1610), 0.5 - (dot(_1587, _1579.xyz) * _1610));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1548.z > 0.5)\n                    {\n                        float2 param_49 = _1548.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1569;\n                        float3 param_52 = _1574.xyz;\n                        float3 param_53 = _1579.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12037 = _1102.xyz * atten;\n    if (_1093)\n    {\n        _12037 *= fa_light_tint;\n    }\n    int _1679;\n    if (_1119)\n    {\n        _1679 = 0;\n    }\n    else\n    {\n        _1679 = ((_1105 > 1.5) && (_1105 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _12037, atten, 1.0, dist, _1679 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2433)\n{\n    float _2423;\n    if (i == 0)\n    {\n        _2423 = _2433.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2439;\n        if (i == 1)\n        {\n            _2439 = _2433.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2447;\n            if (i == 2)\n            {\n                _2447 = _2433.fa_shadow_split.z;\n            }\n            else\n            {\n                _2447 = _2433.fa_shadow_split.w;\n            }\n            _2439 = _2447;\n        }\n        _2423 = _2439;\n    }\n    return _2423;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2433)\n{\n    int param = (int(_2433.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_vsm_page_at(thread const int& level0, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2433)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int param = level0;\n    float4 _2880 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2433);\n    int param_1 = 12;\n    float4 _2884 = fa_vsm_texel(param_1, fa_light_tex, fa_shadow_smp, _2433);\n    int param_2 = 13;\n    float4 _2888 = fa_vsm_texel(param_2, fa_light_tex, fa_shadow_smp, _2433);\n    int param_3 = 14;\n    float4 _2891 = fa_vsm_texel(param_3, fa_light_tex, fa_shadow_smp, _2433);\n    float _2896 = exp2(float(level0));\n    float3 _2901 = _2884.xyz;\n    float3 _2905 = _2888.xyz;\n    float2 _2909 = _2880.xy;\n    float2 _2912 = float2(0.125 * _2896);\n    float2 _2914 = floor((float2(dot(world, _2901), dot(world, _2905)) - _2909) / _2912);\n    float _2916 = _2914.x;\n    bool _2917 = _2916 < 0.0;\n    bool _2924;\n    if (!_2917)\n    {\n        _2924 = _2914.y < 0.0;\n    }\n    else\n    {\n        _2924 = _2917;\n    }\n    bool _2931;\n    if (!_2924)\n    {\n        _2931 = _2916 >= 64.0;\n    }\n    else\n    {\n        _2931 = _2924;\n    }\n    bool _2938;\n    if (!_2931)\n    {\n        _2938 = _2914.y >= 64.0;\n    }\n    else\n    {\n        _2938 = _2931;\n    }\n    if (_2938)\n    {\n        return false;\n    }\n    int2 _2952 = (int2(_2880.zw + float2(0.5)) + int2(_2914)) & int2(63);\n    int _2960 = (_2952.y * 64) + _2952.x;\n    int param_4 = (1024 * (1 + level0)) + (_2960 >> 2);\n    float4 _2970 = fa_vsm_texel(param_4, fa_light_tex, fa_shadow_smp, _2433);\n    int _2973 = _2960 & 3;\n    float _2977;\n    if (_2973 == 0)\n    {\n        _2977 = _2970.x;\n    }\n    else\n    {\n        float _2985;\n        if (_2973 == 1)\n        {\n            _2985 = _2970.y;\n        }\n        else\n        {\n            float _2993;\n            if (_2973 == 2)\n            {\n                _2993 = _2970.z;\n            }\n            else\n            {\n                _2993 = _2970.w;\n            }\n            _2985 = _2993;\n        }\n        _2977 = _2985;\n    }\n    if (_2977 < 0.5)\n    {\n        return false;\n    }\n    float _3013 = float(_2977 > 8191.5);\n    int _3022 = int((_2977 - (_3013 * 8192.0)) + 0.5) - 1;\n    int _3027 = int(_2891.w + 0.5);\n    int param_5 = 16;\n    float4 _3030 = fa_vsm_texel(param_5, fa_light_tex, fa_shadow_smp, _2433);\n    float _3034 = _2896 * 0.0009765625;\n    float _3039 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3045 = sqrt(1.0 - (_3039 * _3039));\n    float _3051 = fast::min(_3045 / fast::max(_3039, 0.20000000298023223876953125), 4.0);\n    float _3056;\n    if (_2433.fa_shadow_bias.y > 0.0)\n    {\n        _3056 = _2433.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3056 = _2896 * 0.00146484375;\n    }\n    float3 _3072 = world + (n * (_3056 * _3045));\n    int _3102 = _3022 / _3027;\n    float2 _3118 = (float2(float(_3022 - (_3102 * _3027)), float(_3102)) * 136.0) + float2(4.0, 4.0 + _3030.w);\n    float2 _3123 = _3030.xy;\n    uv = (_3118 + fast::clamp((((float2(dot(_3072, _2901), dot(_3072, _2905)) - _2909) / _2912) - _2914) * 128.0, float2(-4.0), float2(132.0))) / _3123;\n    rect = float4((_3118 - float2(3.5)) / _3123, (_3118 + float2(131.5)) / _3123);\n    float _3147 = fast::max(_3030.z, 0.001000000047497451305389404296875);\n    float _3152;\n    if (_2433.fa_shadow_bias.x > 0.0)\n    {\n        _3152 = _2433.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3152 = _2896 * 0.00146484375;\n    }\n    z = float4(fast::clamp((dot(_3072, _2891.xyz) - _2884.w) * _2888.w, 0.0, 1.0) - ((_3152 * (1.0 + (0.5 * _3051))) / _3147), _3034, _3147, ((_3034 * fast::min(_3051, 3.0)) * 0.5) / _3147);\n    fa_vsm_fresh = _3013;\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2433)\n{\n    float _2731 = fast::max(_2433.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2736 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2742 = sqrt(1.0 - (_2736 * _2736));\n    float _2750 = fast::min(_2742 / fast::max(_2736, 0.20000000298023223876953125), 4.0);\n    float _2755;\n    if (_2433.fa_shadow_bias.y > 0.0)\n    {\n        _2755 = _2433.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2755 = 1.5 * _2433.fa_shadow_info[ci].x;\n    }\n    float4 _2780 = _2433.fa_shadow_mat[ci] * float4(world + (n * (_2755 * _2742)), 1.0);\n    rect = _2433.fa_shadow_rect[ci];\n    uv = _2780.xy;\n    z = float4(0.0);\n    float _2788 = _2780.x;\n    bool _2791 = _2788 < rect.x;\n    bool _2800;\n    if (!_2791)\n    {\n        _2800 = _2788 > rect.z;\n    }\n    else\n    {\n        _2800 = _2791;\n    }\n    bool _2809;\n    if (!_2800)\n    {\n        _2809 = _2780.y < rect.y;\n    }\n    else\n    {\n        _2809 = _2800;\n    }\n    bool _2818;\n    if (!_2809)\n    {\n        _2818 = _2780.y > rect.w;\n    }\n    else\n    {\n        _2818 = _2809;\n    }\n    bool _2825;\n    if (!_2818)\n    {\n        _2825 = _2780.z > 1.0;\n    }\n    else\n    {\n        _2825 = _2818;\n    }\n    if (_2825)\n    {\n        return false;\n    }\n    float _2834;\n    if (_2433.fa_shadow_bias.x > 0.0)\n    {\n        _2834 = _2433.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2834 = 1.5 * _2433.fa_shadow_info[ci].x;\n    }\n    z = float4(_2780.z - ((_2834 * (1.0 + (0.5 * _2750))) / _2731), _2433.fa_shadow_info[ci].x, _2731, ((_2433.fa_shadow_info[ci].x * fast::min(_2750, 3.0)) * 0.5) / _2731);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2480 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2484;\n    if (conv.x < 0.5)\n    {\n        _2484 = _2480;\n    }\n    else\n    {\n        _2484 = (conv.y * conv.z) / (conv.z - (_2480 * (conv.z - conv.y)));\n    }\n    return _2484;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _736, thread float4& gl_FragCoord)\n{\n    float _2384;\n    if (gl_FragCoord.x >= _736.fa_stereo_px.x)\n    {\n        _2384 = _736.fa_stereo_px.x;\n    }\n    else\n    {\n        _2384 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2384, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _736, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2433, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2530 = fa_shadow_noise(_736, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2536 = float2(cos(_2530), sin(_2530));\n    float2 dir = _2536;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2545;\n        if (k < 0.0)\n        {\n            _2545 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2545 = k;\n        }\n        float _2568 = fast::clamp((_2545 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2586 = sqrt((float(i) + 0.5) * 0.0625) * _2568;\n            float2 param_3 = uv + (dir * (_2433.fa_shadow_bias.zw * _2586));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2600 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2600 < (zr - (_2586 * plane)))\n            {\n                sum += _2600;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2628 = sum / cnt;\n        float _2638;\n        if (k < 0.0)\n        {\n            _2638 = (-k) / fast::max(_2628, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2638 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2628, 0.0) * unit) * _2638) / texel_m;\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2536;\n    }\n    float lit = 0.0;\n    int _2666 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2666; i_1++)\n    {\n        float _2685 = sqrt((float(i_1) + 0.5) / float(_2666)) * radius;\n        float2 param_7 = uv + (dir * (_2433.fa_shadow_bias.zw * _2685));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2685 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2666);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2433, texture2d<float> fa_shadow_tex)\n{\n    if (_736.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3517 = int(_2433.fa_shadow_cfg.x + 0.5);\n    if (_3517 < 1)\n    {\n        return 1.0;\n    }\n    bool _3526 = _2433.fa_shadow_lcfg.y > 0.5;\n    float _3536 = dot(world - _2433.fa_shadow_eye.xyz, _2433.fa_shadow_fwd.xyz);\n    float _3539;\n    if (_3526)\n    {\n        _3539 = _2433.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3517 - 1;\n        _3539 = fa_shadow_split_at(param, _2433);\n    }\n    if (_3536 > _3539)\n    {\n        return 1.0;\n    }\n    int _3561 = int(_2433.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3526)\n    {\n        int param_1 = 15;\n        float4 _3573 = fa_vsm_texel(param_1, fa_light_tex, fa_shadow_smp, _2433);\n        int _3578 = int(_3573.w + 0.5);\n        float _3593 = log2(fast::max(((_3573.x * _3536) + _3573.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3573.z;\n        int _3598 = clamp(int(floor(_3593)), 0, _3578);\n        own = _3598;\n        if (((_2433.fa_shadow_cfg.y > 0.0) && (_3593 > 0.0)) && (_3598 < _3578))\n        {\n            t = fast::clamp((fract(_3593) - (1.0 - _2433.fa_shadow_cfg.y)) / _2433.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _3623 = (_3561 == 2) && (own < _3578);\n        wide = _3623;\n        int _3625;\n        if (_3623)\n        {\n            _3625 = min((own + 2), _3578);\n        }\n        else\n        {\n            _3625 = own;\n        }\n        m = _3625;\n        end = _3578 + 1;\n        tries = _3578 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3641 = _3517 > 1;\n        bool _3648;\n        if (_3641)\n        {\n            _3648 = _3536 > _2433.fa_shadow_split.x;\n        }\n        else\n        {\n            _3648 = _3641;\n        }\n        if (_3648)\n        {\n            m = 1;\n        }\n        bool _3652 = _3517 > 2;\n        bool _3659;\n        if (_3652)\n        {\n            _3659 = _3536 > _2433.fa_shadow_split.y;\n        }\n        else\n        {\n            _3659 = _3652;\n        }\n        if (_3659)\n        {\n            m = 2;\n        }\n        bool _3663 = _3517 > 3;\n        bool _3670;\n        if (_3663)\n        {\n            _3670 = _3536 > _2433.fa_shadow_split.z;\n        }\n        else\n        {\n            _3670 = _3663;\n        }\n        if (_3670)\n        {\n            m = 3;\n        }\n        int _3674 = min(_3517, 4);\n        end = _3674;\n        tries = _3674;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _3826;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        if (_3526)\n        {\n            int param_2 = m;\n            float3 param_3 = world;\n            float3 param_4 = n;\n            float3 param_5 = l;\n            bool _3713 = fa_vsm_page_at(param_2, param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2433);\n            uv = param_6;\n            rect = param_7;\n            z = param_8;\n            has = _3713;\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3729 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2433);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3729;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _3561;\n            float param_25 = _2433.fa_shadow_cfg.w;\n            float _3763 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, fa_shadow_rmax, fa_shadow_want, _736, fa_shadow_smp, gl_FragCoord, _2433, fa_shadow_tex);\n            v = _3763;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3772 = (v >= 0.0) && (v < 1.0);\n            bool _3783;\n            if (_3772)\n            {\n                _3783 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _3783 = _3772;\n            }\n            if (!_3783)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            m++;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3526)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2433.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3826 = fa_shadow_split_at(param_26, _2433);\n                }\n                else\n                {\n                    _3826 = _2433.fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _3845 = _2433.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_27, _2433) - _3826, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = fast::clamp((_3536 - (fa_shadow_split_at(param_28, _2433) - _3845)) / _3845, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3526)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3526)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _3894 = fast::max(_2433.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2433.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_3536 - (_2433.fa_shadow_split.x - _3894)) / _3894, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _3915;\n        if ((found + 1) < _3517)\n        {\n            _3915 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3915 = 1.0;\n        }\n        s = mix(s, _3915, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2433, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4084 = _736.fa_ct_b.y > 0.5;\n    bool _4090;\n    if (_4084)\n    {\n        _4090 = _736.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4090 = _4084;\n    }\n    if (_4090)\n    {\n        float _4104 = dot(_736.fa_ct_fwd.xyz, fa_world_pos) + _736.fa_ct_fwd.w;\n        float4 _4112 = float4(fa_world_pos, 1.0);\n        float _4118 = dot(_736.fa_ct_vpw, _4112);\n        if (_4118 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4137 = float2(dot(_736.fa_ct_vpx, _4112), dot(_736.fa_ct_vpy, _4112)) / float2(_4118);\n            float _4142 = (_4137.x * 0.5) + 0.5;\n            float _4146;\n            if (_736.fa_ct_a.y > 0.5)\n            {\n                _4146 = (_4137.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4146 = 0.5 - (_4137.y * 0.5);\n            }\n            bool _4162 = _4142 >= 0.0;\n            bool _4168;\n            if (_4162)\n            {\n                _4168 = _4142 < 1.0;\n            }\n            else\n            {\n                _4168 = _4162;\n            }\n            bool _4174;\n            if (_4168)\n            {\n                _4174 = _4146 >= 0.0;\n            }\n            else\n            {\n                _4174 = _4168;\n            }\n            bool _4180;\n            if (_4174)\n            {\n                _4180 = _4146 < 1.0;\n            }\n            else\n            {\n                _4180 = _4174;\n            }\n            if (_4180)\n            {\n                float4 _4205 = fa_screen_tex.read(uint2(clamp(int2(float2(_4142, _4146) * _736.fa_ct_a.zw), int2(0), int2(_736.fa_ct_a.zw) - int2(1))), 0);\n                bool _4208 = _4205.w > 0.5;\n                bool _4224;\n                if (_4208)\n                {\n                    _4224 = abs(_4104 - _4205.x) <= (((0.00200000009499490261077880859375 * _4104) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4224 = _4208;\n                }\n                if (_4224)\n                {\n                    rt_hit = true;\n                    rt_vis = _4205.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4231 = !rt_hit;\n    bool _4238;\n    if (!_4231)\n    {\n        _4238 = _736.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4238 = _4231;\n    }\n    if (_4238)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4247 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _736, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2433, fa_shadow_tex);\n        sun = _4247;\n    }\n    if (rt_hit)\n    {\n        float _4254;\n        if (_736.fa_ct_b.z > 0.5)\n        {\n            _4254 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _4254 = rt_vis;\n        }\n        return _4254;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _4277 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _4280 = _4277.w > 0.5;\n    bool _4290;\n    if (_4280)\n    {\n        _4290 = abs(d - _4277.x) <= tol;\n    }\n    else\n    {\n        _4290 = _4280;\n    }\n    if (_4290)\n    {\n        best = fast::min(best, mod(floor(_4277.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2433, texture2d<float> fa_shadow_tex)\n{\n    bool _3197 = _736.fa_pbr.z < 0.5;\n    bool _3204;\n    if (!_3197)\n    {\n        _3204 = _2433.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3204 = _3197;\n    }\n    if (_3204)\n    {\n        return 1.0;\n    }\n    int param = (int(_2433.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3217 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3218 = _3217.x;\n    if (_3218 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3227 = int(_3218 + 0.5);\n    int param_1 = _3227;\n    float4 _3231 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3227 + 1;\n    float4 _3236 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3239 = _3231.y;\n    if (_3239 > 0.0)\n    {\n        float _3256 = 1.0 - smoothstep(0.75 * _3239, _3239, length(world - _2433.fa_shadow_eye.xyz));\n        fade = _3256;\n        if (_3256 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3231.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3280 = (_3227 + 2) + (face * 6);\n    int param_4 = _3280;\n    int param_5 = _3280 + 1;\n    int param_6 = _3280 + 3;\n    float4 _3294 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _3280 + 4;\n    float4 _3299 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _3280 + 5;\n    float4 _3304 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _3316 = _3304.x * fast::max(dot(_3294, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3321 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3344 = fast::clamp(dot(n, _3294.xyz), -1.0, 1.0);\n    float _3363 = fast::min(sqrt(1.0 - (_3344 * _3344)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3294, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3366 = _3236.y;\n    float _3368;\n    if (_3366 > 0.0)\n    {\n        _3368 = _3366;\n    }\n    else\n    {\n        _3368 = 1.5 * _3316;\n    }\n    float4 _3388 = float4(world + (n * (_3368 * sqrt(1.0 - (_3321 * _3321)))), 1.0);\n    float _3392 = dot(_3294, _3388);\n    float _3395 = _3304.y;\n    if (_3392 < _3395)\n    {\n        return 1.0;\n    }\n    float2 _3410 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3388), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3388)) / float2(_3392);\n    float _3412 = _3410.x;\n    bool _3415 = _3412 < _3299.x;\n    bool _3424;\n    if (!_3415)\n    {\n        _3424 = _3412 > _3299.z;\n    }\n    else\n    {\n        _3424 = _3415;\n    }\n    bool _3433;\n    if (!_3424)\n    {\n        _3433 = _3410.y < _3299.y;\n    }\n    else\n    {\n        _3433 = _3424;\n    }\n    bool _3442;\n    if (!_3433)\n    {\n        _3442 = _3410.y > _3299.w;\n    }\n    else\n    {\n        _3442 = _3433;\n    }\n    if (_3442)\n    {\n        return 1.0;\n    }\n    float _3448 = _3236.x;\n    float _3450;\n    if (_3448 > 0.0)\n    {\n        _3450 = _3448;\n    }\n    else\n    {\n        _3450 = 1.5 * _3316;\n    }\n    float2 param_9 = _3410;\n    float4 param_10 = _3299;\n    float param_11 = _3392 - (_3450 * (1.0 + (0.5 * _3363)));\n    float param_12 = _3316;\n    float param_13 = 1.0;\n    float param_14 = _3304.z * 0.25;\n    float param_15 = (_3316 * fast::min(_3363, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3395, _3304.z);\n    int param_17 = int(_3231.z + 0.5);\n    float param_18 = _3231.w;\n    float _3501 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_rmax, fa_shadow_want, _736, fa_shadow_smp, gl_FragCoord, _2433, fa_shadow_tex);\n    return mix(1.0, _3501, fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread float& fa_rt_slope, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2433, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4310 = _736.fa_ct_b.w > 0.5;\n    bool _4316;\n    if (_4310)\n    {\n        _4316 = _736.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4316 = _4310;\n    }\n    bool _4322;\n    if (_4316)\n    {\n        _4322 = _2433.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _4322 = _4316;\n    }\n    if (_4322)\n    {\n        int param = (int(_2433.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _4334 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _4335 = _4334.z;\n        if (_4335 > 0.5)\n        {\n            traced = true;\n            float _4348 = dot(_736.fa_ct_fwd.xyz, world) + _736.fa_ct_fwd.w;\n            float _4354 = ((0.00200000009499490261077880859375 * _4348) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _4360 = float4(world, 1.0);\n            float _4365 = dot(_736.fa_ct_vpw, _4360);\n            if (_4365 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _4382 = float2(dot(_736.fa_ct_vpx, _4360), dot(_736.fa_ct_vpy, _4360)) / float2(_4365);\n                float _4387 = (_4382.x * 0.5) + 0.5;\n                float _4391;\n                if (_736.fa_ct_a.y > 0.5)\n                {\n                    _4391 = (_4382.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4391 = 0.5 - (_4382.y * 0.5);\n                }\n                bool _4407 = _4387 >= 0.0;\n                bool _4413;\n                if (_4407)\n                {\n                    _4413 = _4387 < 1.0;\n                }\n                else\n                {\n                    _4413 = _4407;\n                }\n                bool _4419;\n                if (_4413)\n                {\n                    _4419 = _4391 >= 0.0;\n                }\n                else\n                {\n                    _4419 = _4413;\n                }\n                bool _4425;\n                if (_4419)\n                {\n                    _4425 = _4391 < 1.0;\n                }\n                else\n                {\n                    _4425 = _4419;\n                }\n                if (_4425)\n                {\n                    int2 _4432 = int2(_736.fa_ct_a.zw);\n                    int2 _4443 = clamp(int2(float2(_4387, _4391) * _736.fa_ct_a.zw), int2(0), _4432 - int2(1));\n                    float _4447;\n                    if (_4335 < 1.5)\n                    {\n                        _4447 = 1.0;\n                    }\n                    else\n                    {\n                        _4447 = (_4335 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _4462 = fa_screen_tex.read(uint2(_4443), 0);\n                    bool _4465 = _4462.w > 0.5;\n                    bool _4475;\n                    if (_4465)\n                    {\n                        _4475 = abs(_4348 - _4462.x) <= _4354;\n                    }\n                    else\n                    {\n                        _4475 = _4465;\n                    }\n                    if (_4475)\n                    {\n                        best = mod(floor(_4462.z / _4447), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4443 + int2(-1);\n                        int2 param_2 = _4432;\n                        float param_3 = _4348;\n                        float param_4 = _4354;\n                        float param_5 = _4447;\n                        float param_6 = best;\n                        float _4500 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _4500;\n                        int2 param_7 = _4443 + int2(0, -1);\n                        int2 param_8 = _4432;\n                        float param_9 = _4348;\n                        float param_10 = _4354;\n                        float param_11 = _4447;\n                        float param_12 = _4500;\n                        float _4515 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _4515;\n                        int2 param_13 = _4443 + int2(1, -1);\n                        int2 param_14 = _4432;\n                        float param_15 = _4348;\n                        float param_16 = _4354;\n                        float param_17 = _4447;\n                        float param_18 = _4515;\n                        float _4530 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _4530;\n                        int2 param_19 = _4443 + int2(-1, 0);\n                        int2 param_20 = _4432;\n                        float param_21 = _4348;\n                        float param_22 = _4354;\n                        float param_23 = _4447;\n                        float param_24 = _4530;\n                        float _4545 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _4545;\n                        int2 param_25 = _4443 + int2(1, 0);\n                        int2 param_26 = _4432;\n                        float param_27 = _4348;\n                        float param_28 = _4354;\n                        float param_29 = _4447;\n                        float param_30 = _4545;\n                        float _4560 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _4560;\n                        int2 param_31 = _4443 + int2(-1, 1);\n                        int2 param_32 = _4432;\n                        float param_33 = _4348;\n                        float param_34 = _4354;\n                        float param_35 = _4447;\n                        float param_36 = _4560;\n                        float _4575 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _4575;\n                        int2 param_37 = _4443 + int2(0, 1);\n                        int2 param_38 = _4432;\n                        float param_39 = _4348;\n                        float param_40 = _4354;\n                        float param_41 = _4447;\n                        float param_42 = _4575;\n                        float _4590 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _4590;\n                        int2 param_43 = _4443 + int2(1);\n                        int2 param_44 = _4432;\n                        float param_45 = _4348;\n                        float param_46 = _4354;\n                        float param_47 = _4447;\n                        float param_48 = _4590;\n                        float _4605 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _4605;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4608 = !traced;\n    bool _4615;\n    if (!_4608)\n    {\n        _4615 = _736.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4615 = _4608;\n    }\n    if (_4615)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _4628 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, _736, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2433, fa_shadow_tex);\n        m = _4628;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2433, texture2d<float> fa_screen_tex)\n{\n    bool _6762 = _736.fa_ct_a.x < 0.5;\n    bool _6769;\n    if (!_6762)\n    {\n        _6769 = _2433.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6769 = _6762;\n    }\n    if (_6769)\n    {\n        return 1.0;\n    }\n    int param = (int(_2433.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6782 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6783 = _6782.y;\n    float len = _6783;\n    if (_6783 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6793 = _736.fa_stereo_px.x > 0.0;\n    bool _6801;\n    if (_6793)\n    {\n        _6801 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n    }\n    else\n    {\n        _6801 = _6793;\n    }\n    float4 _6802;\n    if (_6801)\n    {\n        _6802 = _736.fa_camera_pos_r;\n    }\n    else\n    {\n        _6802 = _736.fa_camera_pos;\n    }\n    float _6813 = length(world - _6802.xyz);\n    float _6822 = 1.0 - smoothstep(0.5 * _736.fa_ct_b.x, _736.fa_ct_b.x, _6813);\n    if (_6822 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6828 = len;\n    float _6831 = fast::min(_6828, 0.89999997615814208984375 * dist);\n    len = _6831;\n    float _6836 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6813);\n    float _6841 = _6836 + (0.5 * _6831);\n    float3 _6847 = world + (gn * _6836);\n    float _6849 = fa_shadow_noise(_736, gl_FragCoord);\n    float occ = 0.0;\n    float _6910;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6864 = (float(k) + _6849) * 0.083333335816860198974609375;\n        float3 _6872 = _6847 + (l * (_6864 * len));\n        float4 _6878 = float4(_6872, 1.0);\n        float _6883 = dot(_736.fa_ct_vpw, _6878);\n        if (_6883 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6901 = float2(dot(_736.fa_ct_vpx, _6878), dot(_736.fa_ct_vpy, _6878)) / float2(_6883);\n        float _6905 = _6901.x * 0.5;\n        float _6906 = _6905 + 0.5;\n        if (_736.fa_ct_a.y > 0.5)\n        {\n            _6910 = (_6901.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6910 = 0.5 - (_6901.y * 0.5);\n        }\n        bool _6926 = _6906 < 0.0;\n        bool _6933;\n        if (!_6926)\n        {\n            _6933 = _6906 >= 1.0;\n        }\n        else\n        {\n            _6933 = _6926;\n        }\n        bool _6940;\n        if (!_6933)\n        {\n            _6940 = _6910 < 0.0;\n        }\n        else\n        {\n            _6940 = _6933;\n        }\n        bool _6947;\n        if (!_6940)\n        {\n            _6947 = _6910 >= 1.0;\n        }\n        else\n        {\n            _6947 = _6940;\n        }\n        if (_6947)\n        {\n            break;\n        }\n        float4 _6971 = fa_screen_tex.read(uint2(clamp(int2(float2(_6906, _6910) * _736.fa_ct_a.zw), int2(0), int2(_736.fa_ct_a.zw) - int2(1))), 0);\n        if (_6971.w < 0.5)\n        {\n            continue;\n        }\n        float _6989 = (dot(_736.fa_ct_fwd.xyz, _6872) + _736.fa_ct_fwd.w) - _6971.x;\n        if ((_6989 > _6836) && (_6989 < _6841))\n        {\n            occ = fast::max(occ, (1.0 - (_6864 * _6864)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6906, 0.5 - _6905), fast::min(_6910, 1.0 - _6910))));\n        }\n    }\n    return 1.0 - (occ * _6822);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2433, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7648 = fa_baked_keep(param, _736, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7648 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _736, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7674 = fa_light_sample_n(param_2, param_3, param_4, _736, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _12120 = _7674.color;\n    float _12121 = _7674.attenuation;\n    float _12122 = _7674.shadow;\n    bool _7677 = _7674.type == 0;\n    if (_7677 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7674.direction;\n        float _7688 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _736, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2433, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _12122 = _7688;\n        _12120 *= _7688;\n    }\n    else\n    {\n        bool _7699 = _7674.type != 0;\n        bool _7705;\n        if (_7699)\n        {\n            _7705 = _12121 > 0.0;\n        }\n        else\n        {\n            _7705 = _7699;\n        }\n        if (_7705)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _736);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7674.direction;\n            float _7724 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_rt_slope, _736, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2433, fa_shadow_tex, fa_screen_tex);\n            _12122 = _7724;\n            _12120 *= _7724;\n        }\n    }\n    bool _7734 = _736.fa_ct_a.x > 0.5;\n    bool _7740;\n    if (_7734)\n    {\n        _7740 = _12121 > 0.0;\n    }\n    else\n    {\n        _7740 = _7734;\n    }\n    if (_7740)\n    {\n        float _7747;\n        if (_7677)\n        {\n            _7747 = 1000000000.0;\n        }\n        else\n        {\n            _7747 = _7674._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7674.direction;\n        float param_18 = _7747;\n        float _7765 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _736, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2433, fa_screen_tex);\n        _12122 *= _7765;\n        _12120 *= _7765;\n    }\n    float _7778 = _12121;\n    float _7779 = _7778 * _7648;\n    _12121 = _7779;\n    float3 _7783 = _12120;\n    float3 _7784 = _7783 * _7648;\n    _12120 = _7784;\n    return LightSample{ _7674.direction, _7784, _7779, _12122, _7674._distance, _7674.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7855 = v - (n * dot(v, n));\n    float3 t = _7855;\n    float _7859 = dot(_7855, _7855);\n    float l2 = _7859;\n    if (_7859 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7869;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7869 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7869 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7869;\n        l2 = dot(_7869, _7869);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _8256;\n    if ((j == 0) || (j == 7))\n    {\n        _8256 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8266;\n        if ((j == 3) || (j == 4))\n        {\n            _8266 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8266 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8256 = _8266;\n    }\n    float _8287;\n    if ((j == 1) || (j == 2))\n    {\n        _8287 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8296;\n        if ((j == 5) || (j == 6))\n        {\n            _8296 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8296 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8287 = _8296;\n    }\n    return (pc + (ex * _8256)) + (ey * _8287);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7904 = dot(a, a);\n    float _7908 = dot(b, b);\n    if ((_7904 < 1.0000000195414813782625560981111e-24) || (_7908 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7922 = a * rsqrt(_7904);\n    float3 _7927 = b * rsqrt(_7908);\n    float _7931 = dot(_7922, _7927);\n    float _7934 = abs(_7931);\n    float g = (((((((((((0.0416471660137176513671875 * _7934) - 0.1924748718738555908203125) * _7934) + 0.4179156124591827392578125) * _7934) - 0.616057217121124267578125) * _7934) + 0.777722418308258056640625) * _7934) - 0.999542415142059326171875) * _7934) + 1.570791721343994140625;\n    if (_7931 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7931 * _7931), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7922, _7927) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7991 = a.z > 0.0;\n    bool _7995 = b.z > 0.0;\n    if (_7991 && _7995)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7991 != _7995)\n        {\n            float3 _8030 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8030.z = 0.0;\n            if (_7991)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8030;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8030;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _8030;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8030;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _8079 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _8105 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _8131 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _8157 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _8079;\n    float3 param_1 = _8105;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _8105;\n    float3 param_7 = _8131;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _8131;\n    float3 param_13 = _8157;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _8157;\n    float3 param_19 = _8079;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _8325 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _8343;\n    for (int k = 0; k < (2 * _8325); k++)\n    {\n        bool _8340 = k >= _8325;\n        if (_8340)\n        {\n            _8343 = k - _8325;\n        }\n        else\n        {\n            _8343 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8325 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8389 = 2 * _8343;\n            int param_4 = _8389 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8389 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8389 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_8340));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8437 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8340)\n        {\n            float2 _12411 = sum;\n            _12411.y = _12411.y + _8437;\n            sum = _12411;\n        }\n        else\n        {\n            float2 _12414 = sum;\n            _12414.x = _12414.x + _8437;\n            sum = _12414;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _8461 = fa_light_base(param, _736);\n    int param_1 = _8461;\n    int param_2 = _8461 + 1;\n    int param_3 = _8461 + 2;\n    int param_4 = _8461 + 4;\n    float4 _8483 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _8461 + 5;\n    float4 _8488 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _8461 + 6;\n    float4 _8493 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _8494 = _8493.w;\n    float3 _8499 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _8501 = _8494 < 1.5;\n    bool _8508;\n    if (_8501)\n    {\n        _8508 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _8499) >= 0.0;\n    }\n    else\n    {\n        _8508 = _8501;\n    }\n    if (_8508)\n    {\n        return float3(0.0);\n    }\n    bool _8517 = (_8494 > 0.5) && _8501;\n    float _8521 = _8517 ? 1.0539000034332275390625 : 1.0;\n    float3 _8524 = _8483.xyz;\n    float _8526 = _8483.w;\n    float3 _8532 = _8488.xyz;\n    float _8534 = _8488.w;\n    float3 up = _8532 * (_8534 * _8521);\n    float _8540;\n    if (_8517)\n    {\n        _8540 = (3.1415927410125732421875 * _8526) * _8526;\n    }\n    else\n    {\n        _8540 = (4.0 * _8526) * _8534;\n    }\n    if (_8494 > 1.5)\n    {\n        float3 _8566 = cross(_8524, -_8499);\n        float3 perp = _8566;\n        float _8570 = dot(_8566, _8566);\n        float3 _8573;\n        if (_8570 > 1.0000000133514319600180897396058e-10)\n        {\n            _8573 = perp * rsqrt(_8570);\n        }\n        else\n        {\n            _8573 = _8532;\n        }\n        perp = _8573;\n        up = _8573 * _8534;\n    }\n    float _8594 = fast::max(_8540, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8604 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8604;\n    float3 param_10 = n;\n    float3 param_11 = _8499;\n    float3 param_12 = _8604;\n    float3 param_13 = n;\n    float3 param_14 = _8524 * (_8526 * _8521);\n    float3 param_15 = _8604;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8635 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _8635;\n    float2 param_21 = _8635 + float2(64.0, 0.0);\n    float4 _8645 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _8494;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8657 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8657.x) + (((f0 * _8645.x) + ((float3(f90) - f0) * _8645.y)) * _8657.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_8499, _8499)) + _8594) / _8594) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _736) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _6373 = 1.0 / alpha;\n    return ((2.0 + _6373) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6373)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _6408 = fast::max(dot(L.nc, l), 0.0);\n    float _6414 = fast::max(dot(L.nc, h), 0.0);\n    float _6423 = ((_6414 * _6414) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6423) * _6423)) * (0.5 / fast::max(mix((2.0 * _6408) * L.coat_ndv, _6408 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6408)) * _6408;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8694;\n    if (bool(L.sheen_on))\n    {\n        _8694 = L.sheen_scale;\n    }\n    else\n    {\n        _8694 = 1.0;\n    }\n    float3 result = base * (L.keep * _8694);\n    float3 _8707 = fast::normalize(l + v);\n    int param = li;\n    float3 _8718 = fa_light_rgb(param, _736, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8727 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8707), 0.0);\n        float param_3 = _8727;\n        float param_4 = ndv;\n        result += ((L.sheen * _8718) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8727)) * _8727) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8707;\n        float param_8 = fast::max(dot(v, _8707), 0.0);\n        result += (_8718 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _6276 = tdh / at;\n    float _6280 = bdh / ab;\n    float _6292 = ((_6276 * _6276) + (_6280 * _6280)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6292) * _6292);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _6476 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6480 = fast::max(_6476 * 0.25, 1.0);\n    float _6502 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _6506 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6502) * powr(sqrt(fast::max(1.0 - (_6502 * _6502), 0.0)), _6476)) * (_6476 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6506) * powr(sqrt(fast::max(1.0 - (_6506 * _6506), 0.0)), _6480)) * (_6480 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _6553 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _6566 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6632 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6632) * _6632);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_6566 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6553);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6566;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6566 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6553, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6553));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _5540 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5543 = _5540.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_5543 * _5543, exp2((-9.27999973297119140625) * ndv)) * _5543) + _5540.y)) + _5540.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4973 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4980 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4987 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4993 = dot(bx.xyz, d);\n    float _4997 = dot(by.xyz, d);\n    float _5001 = dot(bz.xyz, d);\n    float _5007;\n    if (_4993 > 9.9999999747524270787835121154785e-07)\n    {\n        _5007 = (1.0 - _4973) / _4993;\n    }\n    else\n    {\n        float _5021;\n        if (_4993 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5021 = ((-1.0) - _4973) / _4993;\n        }\n        else\n        {\n            _5021 = 1000000015047466219876688855040.0;\n        }\n        _5007 = _5021;\n    }\n    float tx = _5007;\n    float _5038;\n    if (_4997 > 9.9999999747524270787835121154785e-07)\n    {\n        _5038 = (1.0 - _4980) / _4997;\n    }\n    else\n    {\n        float _5051;\n        if (_4997 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5051 = ((-1.0) - _4980) / _4997;\n        }\n        else\n        {\n            _5051 = 1000000015047466219876688855040.0;\n        }\n        _5038 = _5051;\n    }\n    float ty = _5038;\n    float _5067;\n    if (_5001 > 9.9999999747524270787835121154785e-07)\n    {\n        _5067 = (1.0 - _4987) / _5001;\n    }\n    else\n    {\n        float _5080;\n        if (_5001 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5080 = ((-1.0) - _4987) / _5001;\n        }\n        else\n        {\n            _5080 = 1000000015047466219876688855040.0;\n        }\n        _5067 = _5080;\n    }\n    float _5092 = tx;\n    float _5095 = (_5092 > 0.0) ? _5092 : 1000000015047466219876688855040.0;\n    tx = _5095;\n    float _5096 = ty;\n    float _5099 = (_5096 > 0.0) ? _5096 : 1000000015047466219876688855040.0;\n    ty = _5099;\n    float _5109 = fast::min(_5095, fast::min(_5099, (_5067 > 0.0) ? _5067 : 1000000015047466219876688855040.0));\n    if (_5109 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _5125 = (fa_world_pos + (d * _5109)) - posw.xyz;\n    float3 _5130;\n    if (dot(_5125, _5125) > 1.0000000133514319600180897396058e-10)\n    {\n        _5130 = fast::normalize(_5125);\n    }\n    else\n    {\n        _5130 = d;\n    }\n    return _5130;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4806;\n    if (lv == 0)\n    {\n        _4806 = 0.0;\n    }\n    else\n    {\n        _4806 = res + 2.0;\n    }\n    float _4816;\n    if (lv == 0)\n    {\n        _4816 = 0.0;\n    }\n    else\n    {\n        _4816 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4806, _4816)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4862;\n    if (res > 64.5)\n    {\n        _4862 = 5.0;\n    }\n    else\n    {\n        _4862 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4877 = fast::clamp(rough, 0.0, 1.0) * (_4862 - 1.0);\n    int _4884 = int(fast::min(floor(_4877), _4862 - 2.0));\n    float _4889 = _4877 - float(_4884);\n    float3 param = d;\n    float2 _4893 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4884;\n    float2 param_4 = _4893;\n    float3 _4903 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4889 < 0.00200000009499490261077880859375)\n    {\n        return _4903;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4884 + 1;\n    float2 param_8 = _4893;\n    return mix(_4903, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4889));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _736, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _5156 = (1.0 - _736.fa_rpa_tile.w) - _736.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _5160 = _5156 > 0.0005000000237487256526947021484375;\n    bool _5167;\n    if (_5160)\n    {\n        _5167 = _736.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _5167 = _5160;\n    }\n    if (_5167)\n    {\n        float _5173 = rough * rough;\n        float _5202 = 0.60000002384185791015625 * _5173;\n        outc = mix(mix(_736.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_736.fa_env_horizon.xyz, _736.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _5173)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _5202, 0.0500000007450580596923828125 + _5202, d.y))), ((_736.fa_env_sky.xyz + _736.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_5173 * 0.60000002384185791015625)) * _5156;\n    }\n    float4 _5266;\n    float4 _5287;\n    float4 _5301;\n    float4 _5315;\n    float4 _5329;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _736.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _5156;\n        bool _5256;\n        if (_5160)\n        {\n            _5256 = _736.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _5256 = _5160;\n        }\n        bool run = _5256;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5266 = _736.fa_rpa_tile;\n            }\n            else\n            {\n                _5266 = _736.fa_rpb_tile;\n            }\n            origin = _5266.xy;\n            res = _5266.z;\n            wgt = _5266.w;\n            run = _5266.w > 0.0;\n            if (t == 1)\n            {\n                _5287 = _736.fa_rpa_pos;\n            }\n            else\n            {\n                _5287 = _736.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5301 = _736.fa_rpa_bx;\n            }\n            else\n            {\n                _5301 = _736.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5315 = _736.fa_rpa_by;\n            }\n            else\n            {\n                _5315 = _736.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5329 = _736.fa_rpa_bz;\n            }\n            else\n            {\n                _5329 = _736.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5287;\n                float4 param_2 = _5301;\n                float4 param_3 = _5315;\n                float4 param_4 = _5329;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_736);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _736, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6096 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6096, _6096) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6096), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _6124;\n            if (L.aniso >= 0.0)\n            {\n                _6124 = L.b;\n            }\n            else\n            {\n                _6124 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_6124, v), _6124), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6155 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6155.x) + (float3(L.f90) * _6155.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6225 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _6225.x) + _6225.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _736, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _736)\n{\n    return fast::max(floor(_736.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _736)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _736).y;\n    }\n    return float2(_736.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _736, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _7092 = fa_xm_size(param, _736);\n    int param_1 = k;\n    float2 _7096 = fa_xm_origin(param_1, _736);\n    float2 _7102 = (uv * _7092) - float2(0.5);\n    float2 _7105 = fract(_7102);\n    float2 _7108 = floor(_7102);\n    float2 param_2 = _7092;\n    float2 param_3 = _7096;\n    float2 param_4 = _7108;\n    float2 param_5 = _7092;\n    float2 param_6 = _7096;\n    float2 param_7 = _7108 + float2(1.0, 0.0);\n    float2 param_8 = _7092;\n    float2 param_9 = _7096;\n    float2 param_10 = _7108 + float2(0.0, 1.0);\n    float2 param_11 = _7092;\n    float2 param_12 = _7096;\n    float2 param_13 = _7108 + float2(1.0);\n    float3 _7150 = float3(_7105.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _7150), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _7150), float3(_7105.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _736, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _7169 = fast::max(_736.fa_tr_b.w - 1.0, 0.0);\n    float _7173 = fast::clamp(lod, 0.0, _7169);\n    int _7177 = int(floor(_7173));\n    int param = _7177;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _736, fa_shadow_smp, fa_screen_tex);\n    float _7187 = float(_7177);\n    float _7188 = _7173 - _7187;\n    bool _7190 = _7188 > 0.001000000047497451305389404296875;\n    bool _7197;\n    if (_7190)\n    {\n        _7197 = _7187 < _7169;\n    }\n    else\n    {\n        _7197 = _7190;\n    }\n    if (_7197)\n    {\n        int param_2 = _7177 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _736, fa_shadow_smp, fa_screen_tex), float3(_7188));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _736, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7223 = fa_env_brdf(param, param_1);\n    float3 _7247 = ((float3(1.0) - fast::clamp((f0 * _7223.x) + (float3(f90) * _7223.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _7247;\n    float _7253 = fast::max(s.thickness, 0.0);\n    bool _7258 = _7253 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7258)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _7253);\n    }\n    bool _7283 = _736.fa_tr_a.w > 1.5;\n    bool _7289;\n    if (_7283)\n    {\n        _7289 = _736.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _7289 = _7283;\n    }\n    bool _7296;\n    if (!_7289)\n    {\n        _7296 = _736.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _7296 = _7289;\n    }\n    if (_7296)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _7311 = float4(fa_world_pos, 1.0);\n    float _7316 = dot(_736.fa_ct_vpw, _7311);\n    float2 uv0 = float2(0.5);\n    if (_7316 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _7334 = float2(dot(_736.fa_ct_vpx, _7311), dot(_736.fa_ct_vpy, _7311)) / float2(_7316);\n        float _7342;\n        if (_736.fa_ct_a.y > 0.5)\n        {\n            _7342 = (_7334.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7342 = 0.5 - (_7334.y * 0.5);\n        }\n        uv0 = float2((_7334.x * 0.5) + 0.5, _7342);\n    }\n    if (_736.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _7363 = fa_xm_size(param_2, _736);\n        float2 _7371 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _7363);\n        if (fa_screen_tex.read(uint2(int2(_7371)), 0).w > 0.5)\n        {\n            int _7391 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7414 = abs(dx) > _7391;\n                    bool _7422;\n                    if (!_7414)\n                    {\n                        _7422 = abs(dy) > _7391;\n                    }\n                    else\n                    {\n                        _7422 = _7414;\n                    }\n                    if (_7422)\n                    {\n                        continue;\n                    }\n                    float4 _7443 = fa_screen_tex.read(uint2(int2(fast::clamp(_7371 + float2(float(dx), float(dy)), float2(0.0), _7363 - float2(1.0)))), 0);\n                    if (_7443.w > 0.5)\n                    {\n                        acc += _7443.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7247 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_7258)\n    {\n        float4 _7491 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _7253), 1.0);\n        float _7496 = dot(_736.fa_ct_vpw, _7491);\n        uv = float2(0.5);\n        if (_7496 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _7513 = float2(dot(_736.fa_ct_vpx, _7491), dot(_736.fa_ct_vpy, _7491)) / float2(_7496);\n            float _7521;\n            if (_736.fa_ct_a.y > 0.5)\n            {\n                _7521 = (_7513.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7521 = 0.5 - (_7513.y * 0.5);\n            }\n            uv = float2((_7513.x * 0.5) + 0.5, _7521);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_736.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _736, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2433)\n{\n    if (_2433.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if (_2433.fa_shadow_lcfg.y > 0.5)\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _3956 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _3959;\n            if (_3956 == 0)\n            {\n                _3959 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _3967;\n                if (_3956 == 1)\n                {\n                    _3967 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _3975;\n                    if (_3956 == 2)\n                    {\n                        _3975 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _3983;\n                        if (_3956 == 3)\n                        {\n                            _3983 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _3983 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_3956 == 4));\n                        }\n                        _3975 = _3983;\n                    }\n                    _3967 = _3975;\n                }\n                _3959 = _3967;\n            }\n            paint = mix(_3959, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4015 = int(_2433.fa_shadow_cfg.x + 0.5);\n    float _4025 = dot(world - _2433.fa_shadow_eye.xyz, _2433.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4028 = _4015 > 0;\n    bool _4037;\n    if (_4028)\n    {\n        int param = _4015 - 1;\n        _4037 = _4025 <= fa_shadow_split_at(param, _2433);\n    }\n    else\n    {\n        _4037 = _4028;\n    }\n    if (_4037)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4041 = _4015 > 1;\n        bool _4048;\n        if (_4041)\n        {\n            _4048 = _4025 > _2433.fa_shadow_split.x;\n        }\n        else\n        {\n            _4048 = _4041;\n        }\n        if (_4048)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4052 = _4015 > 2;\n        bool _4059;\n        if (_4052)\n        {\n            _4059 = _4025 > _2433.fa_shadow_split.y;\n        }\n        else\n        {\n            _4059 = _4052;\n        }\n        if (_4059)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4063 = _4015 > 3;\n        bool _4070;\n        if (_4063)\n        {\n            _4070 = _4025 > _2433.fa_shadow_split.z;\n        }\n        else\n        {\n            _4070 = _4063;\n        }\n        if (_4070)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8865 = int2(frag) & int2(3);\n    int _8868 = _8865.x;\n    int _8871 = _8865.y;\n    int _8872 = _8871 & 1;\n    int _8885 = _8871 >> 1;\n    return (float((4 * ((2 * ((_8868 & 1) ^ _8872)) + _8872)) + ((2 * ((_8868 >> 1) ^ _8885)) + _8885)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _736, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8908 = _736.fa_retro.z > 0.5;\n    if (_8908)\n    {\n        float3 param = c;\n        float3 _8913 = fa_linear_to_srgb(param);\n        c = _8913;\n    }\n    float _8918 = exp2(_736.fa_retro.x) - 1.0;\n    float _8923;\n    if (_736.fa_retro.y > 0.5)\n    {\n        float _8933;\n        if (gl_FragCoord.x >= _736.fa_stereo_px.x)\n        {\n            _8933 = _736.fa_stereo_px.x;\n        }\n        else\n        {\n            _8933 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8933, 0.0);\n        _8923 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8923 = 0.5;\n    }\n    c = floor((c * _8918) + float3(_8923)) / float3(_8918);\n    if (_8908)\n    {\n        float3 param_2 = c;\n        float3 _8963 = fa_srgb_to_linear(param_2);\n        c = _8963;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _736 [[buffer(1)]], constant fa_shadows& _2433 [[buffer(7)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11641 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11641 = -_11641;\n    }\n    float2 param = in.fa_uv;\n    float2 _10778 = fa_retro_uv(param, _736, gl_FragCoord);\n    bool _10785 = _736.fa_stereo_px.x > 0.0;\n    bool _10793;\n    if (_10785)\n    {\n        _10793 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n    }\n    else\n    {\n        _10793 = _10785;\n    }\n    float4 _10794;\n    if (_10793)\n    {\n        _10794 = _736.fa_camera_pos_r;\n    }\n    else\n    {\n        _10794 = _736.fa_camera_pos;\n    }\n    float3 _10806 = fast::normalize(_10794.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _736, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11641, in.fa_world_tangent, _10778, in.fa_vertex_color, _10806, short(gl_FrontFacing) };\n    Surface _10814 = fa_standard_surface(param_2, _736, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11672 = _10814.albedo;\n    float _11673 = _10814.alpha;\n    float3 _11674 = _10814.normal;\n    float _11675 = _10814.metallic;\n    float _11676 = _10814.roughness;\n    float _11677 = _10814.occlusion;\n    float3 _11678 = _10814.emission;\n    float _11679 = _10814.clearcoat;\n    float _11680 = _10814.clearcoat_roughness;\n    float3 _11681 = _10814.sheen_color;\n    float _11682 = _10814.sheen_roughness;\n    float _11683 = _10814.anisotropy;\n    float _11684 = _10814.anisotropy_rotation;\n    float _11685 = _10814.specular;\n    float _11686 = _10814.ior;\n    float3 _11687 = _10814.specular_color;\n    float _11688 = _10814.transmission;\n    float _11689 = _10814.thickness;\n    float3 _11690 = _10814.attenuation_color;\n    float _11691 = _10814.attenuation_distance;\n    float _11692 = _10814.hair;\n    float _11693 = _10814.hair_shift;\n    float _11694 = _10814.hair_secondary_shift;\n    float3 _11695 = _10814.hair_secondary_color;\n    float _11696 = _10814.hair_wrap;\n    float2 _11697 = _10814.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11641, in.fa_world_tangent, _10778, in.fa_vertex_color, _10806, short(gl_FrontFacing) };\n    Surface param_4 = _10814;\n    surface(param_3, param_4, points);\n    _11672 = param_4.albedo;\n    _11673 = param_4.alpha;\n    _11674 = param_4.normal;\n    _11675 = param_4.metallic;\n    _11676 = param_4.roughness;\n    _11677 = param_4.occlusion;\n    _11678 = param_4.emission;\n    _11679 = param_4.clearcoat;\n    _11680 = param_4.clearcoat_roughness;\n    _11681 = param_4.sheen_color;\n    _11682 = param_4.sheen_roughness;\n    _11683 = param_4.anisotropy;\n    _11684 = param_4.anisotropy_rotation;\n    _11685 = param_4.specular;\n    _11686 = param_4.ior;\n    _11687 = param_4.specular_color;\n    _11688 = param_4.transmission;\n    _11689 = param_4.thickness;\n    _11690 = param_4.attenuation_color;\n    _11691 = param_4.attenuation_distance;\n    _11692 = param_4.hair;\n    _11693 = param_4.hair_shift;\n    _11694 = param_4.hair_secondary_shift;\n    _11695 = param_4.hair_secondary_color;\n    _11696 = param_4.hair_wrap;\n    _11697 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _11641;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11672 = param_7;\n    _11674 = param_8;\n    if (_736.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _11672, _11673, _11674, _11675, _11676, _11677, _11678, _11679, _11680, _11681, _11682, _11683, _11684, _11685, _11686, _11687, _11688, _11689, _11690, _11691, _11692, _11693, _11694, _11695, _11696, _11697 };\n        float3 param_10 = _11641;\n        fa_apply_weather(param_9, param_10, fa_footprint, _736, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11672 = param_9.albedo;\n        _11673 = param_9.alpha;\n        _11674 = param_9.normal;\n        _11675 = param_9.metallic;\n        _11676 = param_9.roughness;\n        _11677 = param_9.occlusion;\n        _11678 = param_9.emission;\n        _11679 = param_9.clearcoat;\n        _11680 = param_9.clearcoat_roughness;\n        _11681 = param_9.sheen_color;\n        _11682 = param_9.sheen_roughness;\n        _11683 = param_9.anisotropy;\n        _11684 = param_9.anisotropy_rotation;\n        _11685 = param_9.specular;\n        _11686 = param_9.ior;\n        _11687 = param_9.specular_color;\n        _11688 = param_9.transmission;\n        _11689 = param_9.thickness;\n        _11690 = param_9.attenuation_color;\n        _11691 = param_9.attenuation_distance;\n        _11692 = param_9.hair;\n        _11693 = param_9.hair_shift;\n        _11694 = param_9.hair_secondary_shift;\n        _11695 = param_9.hair_secondary_color;\n        _11696 = param_9.hair_wrap;\n        _11697 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_736.fa_emissive.w > 0.5)\n    {\n        result = _11672;\n    }\n    else\n    {\n        float3 _10866 = fast::normalize(_11674);\n        float _10873 = fast::clamp(_11675, 0.0, 1.0);\n        float _10877 = fast::clamp(_11676, 0.0500000007450580596923828125, 1.0);\n        float _10881 = _10877 * _10877;\n        float _10885 = _10881 * _10881;\n        float _10890 = fast::max(dot(_10866, _10806), 9.9999997473787516355514526367188e-05);\n        float _10896 = 1.0 - _10873;\n        float _10897 = fast::clamp(_11688, 0.0, 1.0) * _10896;\n        float3 _10906 = (_11672 * _10896) * (1.0 - _10897);\n        float3 _10913 = mix(float3(0.039999999105930328369140625), _11672, float3(_10873));\n        float3 f0 = _10913;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _11641, in.fa_world_tangent, _10778, in.fa_vertex_color, _10806, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _11672, _11673, _11674, _11675, _11676, _11677, _11678, _11679, _11680, _11681, _11682, _11683, _11684, _11685, _11686, _11687, _11688, _11689, _11690, _11691, _11692, _11693, _11694, _11695, _11696, _11697 };\n        float3 param_13 = _10866;\n        float3 param_14 = _10806;\n        float param_15 = _10873;\n        float param_16 = _10877;\n        float3 param_17 = _10913;\n        FaLayers _10929 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10866;\n        float3 lit = (fa_indirect_diffuse(param_18, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10906) * _11677;\n        if (_10929.on)\n        {\n            lit *= _10929.base_scale;\n        }\n        int _10951 = fa_cl_ndir + fa_cl_local;\n        float _11039;\n        for (int ln = 0; ln < _10951; ln++)\n        {\n            int param_19 = ln;\n            int _10964 = fa_cl_light(param_19, _736, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10964;\n            if (fa_baked_keep(param_20, _736, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _11641;\n            bool _10977 = _736.fa_leaf_a.x > 0.0;\n            bool _10984;\n            if (_10977)\n            {\n                int param_21 = _10964;\n                _10984 = fa_light_type(param_21, _736, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _10984 = _10977;\n            }\n            if (_10984)\n            {\n                int param_22 = _10964;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _11641;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24, _736, fa_light_tex, fa_shadow_smp);\n            }\n            int param_25 = _10964;\n            float3 param_26 = in.fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _11003 = fa_light_shadowed(param_25, param_26, param_27, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _736, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2433, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _11010 = dot(_10866, _11003.direction);\n            float _11011 = fast::max(_11010, 0.0);\n            float _11017 = _11003.attenuation * _11003.shadow;\n            float3 _11022 = fast::normalize(_11003.direction + _10806);\n            float _11027 = fast::max(dot(_10866, _11022), 0.0);\n            float _11032 = fast::max(dot(_10806, _11022), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10929.on)\n                {\n                    _11039 = _10929.f90;\n                }\n                else\n                {\n                    _11039 = 1.0;\n                }\n                int param_28 = _10964;\n                float3 param_29 = in.fa_world_pos;\n                float3 param_30 = _10866;\n                float3 param_31 = _10806;\n                float3 param_32 = _10906;\n                float3 param_33 = f0;\n                float param_34 = _11039;\n                float param_35 = _10877;\n                float param_36 = _10890;\n                float param_37 = _11017;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, _736, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10929.on)\n                {\n                    FaLayers param_38 = _10929;\n                    float3 param_39 = area;\n                    int param_40 = _10964;\n                    float3 param_41 = _10866;\n                    float3 param_42 = _10806;\n                    float3 param_43 = _11003.direction;\n                    float param_44 = _10890;\n                    float param_45 = _11017;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, _736, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10929.on)\n                {\n                    FaLayers param_46 = _10929;\n                    float3 param_47 = _10906;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10866;\n                    float3 param_50 = _10806;\n                    float3 param_51 = _11003.direction;\n                    float3 param_52 = _11022;\n                    float param_53 = _11011;\n                    float param_54 = _10890;\n                    float param_55 = _11027;\n                    float param_56 = _11032;\n                    float param_57 = _10881;\n                    float param_58 = _10885;\n                    int param_59 = _10964;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59, _736, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _11017));\n                }\n                else\n                {\n                    float _11141 = ((_11027 * _11027) * (_10885 - 1.0)) + 1.0;\n                    int param_60 = _10964;\n                    lit += (((_10906 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _11032, 5.0))) * (((_10885 / ((3.1415927410125732421875 * _11141) * _11141)) * (0.5 / fast::max(mix((2.0 * _11011) * _10890, _11011 + _10890, _10881), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11011))) * (fa_light_rgb(param_60, _736, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_11011 * _11017));\n                }\n            }\n            if (_10977 && (!fa_light_is_area))\n            {\n                float _11209 = fast::clamp(-_11010, 0.0, 1.0);\n                if (_11209 > 0.0)\n                {\n                    int param_61 = _10964;\n                    lit += (((_10906 * _736.fa_leaf_b.xyz) * (fa_light_rgb(param_61, _736, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_11017 * _11209) * powr(fast::clamp(dot(_10806, -_11003.direction), 9.9999997473787516355514526367188e-05, 1.0), _736.fa_leaf_a.y)) * _736.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10929;\n        float3 param_63 = _10866;\n        float3 param_64 = _10806;\n        float3 param_65 = f0;\n        float param_66 = _10877;\n        float param_67 = _11677;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67, _736, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10897 > 0.0)\n        {\n            float _11270;\n            if (_10929.on)\n            {\n                _11270 = _10929.f90;\n            }\n            else\n            {\n                _11270 = 1.0;\n            }\n            float _11278;\n            if (_10929.on)\n            {\n                _11278 = _10929.base_scale;\n            }\n            else\n            {\n                _11278 = 1.0;\n            }\n            Surface param_68 = Surface{ _11672, _11673, _11674, _11675, _11676, _11677, _11678, _11679, _11680, _11681, _11682, _11683, _11684, _11685, _11686, _11687, _11688, _11689, _11690, _11691, _11692, _11693, _11694, _11695, _11696, _11697 };\n            float3 param_69 = _10866;\n            float3 param_70 = _10806;\n            float param_71 = _10877;\n            float3 param_72 = f0;\n            float param_73 = _11270;\n            float param_74 = _11278;\n            float param_75 = _10897;\n            float param_76 = fa_tr_blend;\n            float3 _11302 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, _736, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_76;\n            lit += _11302;\n        }\n        result = lit;\n    }\n    float3 _11309 = result;\n    float3 _11310 = _11309 + _11678;\n    result = _11310;\n    float3 param_77 = _11310;\n    float3 param_78 = in.fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78, fa_vsm_level, fa_vsm_fresh, _2433);\n    bool _11319 = _736.fa_fog.w > 0.0;\n    bool _11326;\n    if (!_11319)\n    {\n        _11326 = _736.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _11326 = _11319;\n    }\n    if (_11326)\n    {\n        bool _11342;\n        if (_10785)\n        {\n            _11342 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n        }\n        else\n        {\n            _11342 = _10785;\n        }\n        float4 _11343;\n        if (_11342)\n        {\n            _11343 = _736.fa_camera_pos_r;\n        }\n        else\n        {\n            _11343 = _736.fa_camera_pos;\n        }\n        float3 _11353 = in.fa_world_pos - _11343.xyz;\n        float _11359 = dot(_11353, _736.fa_fog_c.xyz);\n        bool _11363 = _736.fa_fog_c.w > 0.5;\n        float _11364;\n        if (_11363)\n        {\n            _11364 = _11359;\n        }\n        else\n        {\n            _11364 = length(_11353);\n        }\n        float _11376 = _11364 - _736.fa_fog_b.x;\n        if (_11376 > 0.0)\n        {\n            float _11385 = _736.fa_fog.w * _11376;\n            float tau = _11385 * _11385;\n            if (_736.fa_fog_b.y > 0.0)\n            {\n                float _11401;\n                if (_11363)\n                {\n                    _11401 = in.fa_world_pos.y - (_736.fa_fog_c.y * _11359);\n                }\n                else\n                {\n                    bool _11421;\n                    if (_10785)\n                    {\n                        _11421 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11421 = _10785;\n                    }\n                    float4 _11422;\n                    if (_11421)\n                    {\n                        _11422 = _736.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11422 = _736.fa_camera_pos;\n                    }\n                    _11401 = _11422.y;\n                }\n                float _11441 = mix(_11401, in.fa_world_pos.y, fast::clamp(_736.fa_fog_b.x / _11364, 0.0, 1.0));\n                float _11445 = in.fa_world_pos.y - _11441;\n                float _11450 = _11441 - _736.fa_fog_b.z;\n                float _11455 = in.fa_world_pos.y - _736.fa_fog_b.z;\n                bool _11458 = _11450 <= 0.0;\n                bool _11459 = !_11458;\n                bool _11465;\n                if (_11459)\n                {\n                    _11465 = _736.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11465 = _11458;\n                }\n                float _11466;\n                if (_11465)\n                {\n                    _11466 = _736.fa_fog_b.y;\n                }\n                else\n                {\n                    _11466 = _736.fa_fog_b.y * exp(-fast::min(_736.fa_fog_b.w * _11450, 80.0));\n                }\n                bool _11493;\n                if (_11459)\n                {\n                    _11493 = _736.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11493 = _11458;\n                }\n                float _11494;\n                if (_11493)\n                {\n                    _11494 = _736.fa_fog_b.y * _11450;\n                }\n                else\n                {\n                    _11494 = (_736.fa_fog_b.y * (1.0 - exp(-fast::min(_736.fa_fog_b.w * _11450, 80.0)))) / _736.fa_fog_b.w;\n                }\n                bool _11519 = _11455 <= 0.0;\n                bool _11526;\n                if (!_11519)\n                {\n                    _11526 = _736.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11526 = _11519;\n                }\n                float _11527;\n                if (_11526)\n                {\n                    _11527 = _736.fa_fog_b.y * _11455;\n                }\n                else\n                {\n                    _11527 = (_736.fa_fog_b.y * (1.0 - exp(-fast::min(_736.fa_fog_b.w * _11455, 80.0)))) / _736.fa_fog_b.w;\n                }\n                float _11554;\n                if (abs(_11445) < 0.001000000047497451305389404296875)\n                {\n                    _11554 = _11466;\n                }\n                else\n                {\n                    _11554 = (_11527 - _11494) / _11445;\n                }\n                tau += (_11376 * fast::max(_11554, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_736.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_11364 - _736.fa_retro_b.x) / fast::max(_736.fa_retro_b.y - _736.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _736.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11607 = 1.0 - fa_tr_blend;\n        result /= float3(_11607);\n        _11673 *= _11607;\n    }\n    if (_736.fa_retro.x > 0.0)\n    {\n        float3 param_79 = result;\n        float3 _11624 = fa_retro_depth(param_79, _736, gl_FragCoord);\n        result = _11624;\n    }\n    out.fa_frag_color = float4(result, _11673);\n    return out;\n}\n\n",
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
            "inst_name": "_736",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2433",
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
            "inst_name": "_736",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2433",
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
            "inst_name": "_736",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2433",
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
            "inst_name": "_736",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2433",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _217, thread float4& gl_FragCoord)\n{\n    float2 _222;\n    if (_217.fa_retro_b.z > 0.5)\n    {\n        _222 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _209 = fa_srgb_to_linear(param_1);\n            c = _209;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _217, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w));\n    float param = _217.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _275 = fa_tex_fix(param_2, param_3);\n    float4 _990 = base_t;\n    _990.x = _275.x;\n    _990.y = _275.y;\n    _990.z = _275.z;\n    base_t = _990;\n    float4 _290 = (_990 * _217.fa_base_color) * i.vertex_color;\n    float3 _933 = i.world_normal;\n    float2 _956 = float2(0.0);\n    if (_217.fa_maps.z > 0.5)\n    {\n        float param_4 = _217.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _328 = fa_tex_fix(param_6, param_7);\n        float3 m = (_328 * 2.0) - float3(1.0);\n        bool _336 = _217.fa_layers_f.w > 0.5;\n        bool _343;\n        if (_336)\n        {\n            _343 = _217.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _343 = _336;\n        }\n        if (_343)\n        {\n            _956 = m.xy;\n        }\n        else\n        {\n            float3 _352 = m;\n            float2 _354 = _352.xy * _217.fa_maps.x;\n            float3 _998 = _352;\n            _998.x = _354.x;\n            _998.y = _354.y;\n            m = _998;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _998;\n            _933 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w));\n    float param_10 = _217.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _385 = fa_tex_fix(param_12, param_13);\n    float4 _1001 = mrt;\n    _1001.x = _385.x;\n    _1001.y = _385.y;\n    _1001.z = _385.z;\n    mrt = _1001;\n    float4 _417 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w));\n    float param_14 = _217.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _417.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _429 = fa_tex_fix(param_16, param_17);\n    float param_18 = _217.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _461 = fa_tex_fix(param_20, param_21);\n    float _938 = _217.fa_layers_a.x;\n    float _939 = _217.fa_layers_a.y;\n    float _942 = _217.fa_layers_a.z;\n    float _941 = _217.fa_layers_b.w;\n    float _944 = _217.fa_layers_c.x;\n    if (_217.fa_layers_c.z > 0.5)\n    {\n        if (mod(_217.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _938 *= _429.y;\n            _939 *= _429.z;\n            _941 *= _417.w;\n        }\n        if (_217.fa_layers_c.z > 1.5)\n        {\n            _942 *= mrt.x;\n            _944 *= mrt.w;\n        }\n    }\n    return Surface{ _290.xyz, _290.w, _933, fast::clamp(_217.fa_pbr.x * _385.z, 0.0, 1.0), fast::clamp(_217.fa_pbr.y * _385.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_217.fa_maps.y * (_429.x - 1.0)), _217.fa_emissive.xyz + (_217.fa_model_emissive.xyz * _461), _938, _939, _217.fa_layers_b.xyz, _941, _942, _217.fa_layers_a.w, _944, _217.fa_layers_c.y, _217.fa_layers_d.xyz, _217.fa_tr_a.x, _217.fa_tr_a.y, _217.fa_tr_b.xyz, _217.fa_tr_a.z, _217.fa_layers_e.x, _217.fa_layers_e.y, _217.fa_layers_e.z, _217.fa_layers_f.xyz, _217.fa_layers_e.w, _956 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _217 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _804 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _804 = -_804;\n    }\n    float2 param = in.fa_uv;\n    float2 _631 = fa_retro_uv(param, _217, gl_FragCoord);\n    bool _639 = _217.fa_stereo_px.x > 0.0;\n    bool _647;\n    if (_639)\n    {\n        _647 = gl_FragCoord.x >= _217.fa_stereo_px.x;\n    }\n    else\n    {\n        _647 = _639;\n    }\n    float4 _648;\n    if (_647)\n    {\n        _648 = _217.fa_camera_pos_r;\n    }\n    else\n    {\n        _648 = _217.fa_camera_pos;\n    }\n    float3 _661 = fast::normalize(_648.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _804, in.fa_world_tangent, _631, in.fa_vertex_color, _661, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _804, in.fa_world_tangent, _631, in.fa_vertex_color, _661, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _217, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, points);\n    float3 _676 = fast::normalize(param_3.normal);\n    float3 _691 = fast::normalize(float3(dot(in.fa_pre_r0, _676), dot(in.fa_pre_r1, _676), dot(in.fa_pre_r2, _676)));\n    float _703 = _691.z;\n    float2 e = _691.xy / float2((abs(_691.x) + abs(_691.y)) + abs(_703));\n    if (_703 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _746 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _753;\n    if (_746)\n    {\n        _753 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _753 = _746;\n    }\n    if (_753)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_217",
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
            "inst_name": "_217",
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
            "inst_name": "_217",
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
            "inst_name": "_217",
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
