{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nconstant spvUnsafeArray<float, 63> _6572 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _898, thread float4& gl_FragCoord)\n{\n    float2 _9813;\n    if (_898.fa_retro_b.z > 0.5)\n    {\n        _9813 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9813 = uv;\n    }\n    return _9813;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1857 = _898.fa_cl_info.x < 0.0;\n    bool _1864;\n    if (!_1857)\n    {\n        _1864 = _898.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1864 = _1857;\n    }\n    bool _1872;\n    if (!_1864)\n    {\n        _1872 = _898.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1872 = _1864;\n    }\n    bool _1879;\n    if (!_1872)\n    {\n        _1879 = _898.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1879 = _1872;\n    }\n    bool _1886;\n    if (!_1879)\n    {\n        _1886 = _898.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1886 = _1879;\n    }\n    if (_1886)\n    {\n        return float4(0.0);\n    }\n    float4 _1896 = float4(world_pos, 1.0);\n    float _1902 = dot(_898.fa_cl_vpw, _1896);\n    if (!(_1902 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1924 = float2(dot(_898.fa_cl_vpx, _1896), dot(_898.fa_cl_vpy, _1896)) / float2(_1902);\n    int _1928 = int(_898.fa_cl_grid.x);\n    int _1932 = int(_898.fa_cl_grid.y);\n    int param = (int(_898.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_898.fa_cl_fwd.xyz, world_pos) + _898.fa_cl_fwd.w, _898.fa_cl_grid.w) / _898.fa_cl_grid.w) * _898.fa_cl_grid.z)), 0, int(_898.fa_cl_info.y) - 1) * _1932) + clamp(int(floor(((_1924.y * 0.5) + 0.5) * _898.fa_cl_grid.y)), 0, _1932 - 1)) * _1928)) + clamp(int(floor(((_1924.x * 0.5) + 0.5) * _898.fa_cl_grid.x)), 0, _1928 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2008 = fa_cluster_texel(param, _898, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2008.x), int(_2008.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8517 = dot(_898.fa_ct_fwd.xyz, world_pos) + _898.fa_ct_fwd.w;\n    float _8520 = fwidth(_8517);\n    bool _8523 = _898.fa_ct_b.y > 0.5;\n    bool _8530;\n    if (!_8523)\n    {\n        _8530 = _898.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8530 = _8523;\n    }\n    if (_8530)\n    {\n        fa_rt_slope = fast::min(1.5 * _8520, 0.100000001490116119384765625 * _8517);\n    }\n    fa_cl_ndir = int(_898.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8545 = fa_cluster_lookup(param, _898, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8545.x;\n    fa_cl_local = _8545.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _9797 = fa_linear_to_srgb(param);\n        c = _9797;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _9805 = fa_srgb_to_linear(param_1);\n            c = _9805;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _706;\n    if (bool(i.front_facing))\n    {\n        _706 = i.world_normal;\n    }\n    else\n    {\n        _706 = -i.world_normal;\n    }\n    float3 _730 = fast::normalize(i.world_tangent.xyz - (_706 * dot(_706, i.world_tangent.xyz)));\n    float3 _757 = fast::normalize(((_730 * m.x) + ((cross(_706, _730) * i.world_tangent.w) * m.y)) + (_706 * m.z));\n    float3 _760;\n    if (bool(i.front_facing))\n    {\n        _760 = _757;\n    }\n    else\n    {\n        _760 = -_757;\n    }\n    return _760;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _898, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_898.fa_env_horizon.w));\n    float param = _898.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9959 = fa_tex_fix(param_2, param_3);\n    float4 _14801 = base_t;\n    _14801.x = _9959.x;\n    _14801.y = _9959.y;\n    _14801.z = _9959.z;\n    base_t = _14801;\n    float4 _9973 = (_14801 * _898.fa_base_color) * i.vertex_color;\n    float3 _14474 = i.world_normal;\n    float2 _14497 = float2(0.0);\n    if (_898.fa_maps.z > 0.5)\n    {\n        float param_4 = _898.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_898.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10008 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10008 * 2.0) - float3(1.0);\n        bool _10015 = _898.fa_layers_f.w > 0.5;\n        bool _10022;\n        if (_10015)\n        {\n            _10022 = _898.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10022 = _10015;\n        }\n        if (_10022)\n        {\n            _14497 = m.xy;\n        }\n        else\n        {\n            float3 _10031 = m;\n            float2 _10033 = _10031.xy * _898.fa_maps.x;\n            float3 _14809 = _10031;\n            _14809.x = _10033.x;\n            _14809.y = _10033.y;\n            m = _14809;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14809;\n            _14474 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_898.fa_env_horizon.w));\n    float param_10 = _898.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10063 = fa_tex_fix(param_12, param_13);\n    float4 _14812 = mrt;\n    _14812.x = _10063.x;\n    _14812.y = _10063.y;\n    _14812.z = _10063.z;\n    mrt = _14812;\n    float4 _10093 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_898.fa_env_horizon.w));\n    float param_14 = _898.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10093.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10104 = fa_tex_fix(param_16, param_17);\n    float param_18 = _898.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_898.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10136 = fa_tex_fix(param_20, param_21);\n    float _14479 = _898.fa_layers_a.x;\n    float _14480 = _898.fa_layers_a.y;\n    float _14483 = _898.fa_layers_a.z;\n    float _14482 = _898.fa_layers_b.w;\n    float _14485 = _898.fa_layers_c.x;\n    if (_898.fa_layers_c.z > 0.5)\n    {\n        if (mod(_898.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _14479 *= _10104.y;\n            _14480 *= _10104.z;\n            _14482 *= _10093.w;\n        }\n        if (_898.fa_layers_c.z > 1.5)\n        {\n            _14483 *= mrt.x;\n            _14485 *= mrt.w;\n        }\n    }\n    return Surface{ _9973.xyz, _9973.w, _14474, fast::clamp(_898.fa_pbr.x * _10063.z, 0.0, 1.0), fast::clamp(_898.fa_pbr.y * _10063.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_898.fa_maps.y * (_10104.x - 1.0)), _898.fa_emissive.xyz + (_898.fa_model_emissive.xyz * _10136), _14479, _14480, _898.fa_layers_b.xyz, _14482, _14483, _898.fa_layers_a.w, _14485, _898.fa_layers_c.y, _898.fa_layers_d.xyz, _898.fa_tr_a.x, _898.fa_tr_a.y, _898.fa_tr_b.xyz, _898.fa_tr_a.z, _898.fa_layers_e.x, _898.fa_layers_e.y, _898.fa_layers_e.z, _898.fa_layers_f.xyz, _898.fa_layers_e.w, _14497 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2088 = rect.zw - rect.xy;\n    float2 _2092 = _2088 * atlas;\n    float2 _2096 = ddx * _2092;\n    float2 _2100 = ddy * _2092;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2088)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2096, _2096), dot(_2100, _2100)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2133 = _898.fa_counts.y < 0.5;\n    bool _2140;\n    if (!_2133)\n    {\n        _2140 = _898.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2140 = _2133;\n    }\n    if (_2140)\n    {\n        return;\n    }\n    float3 _2146 = dfdx(world_pos);\n    float3 _2149 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2153 = fa_cluster_texel(param, _898, fa_light_tex, fa_shadow_smp);\n    int _2157 = int(_2153.w);\n    if (_2157 < 1)\n    {\n        return;\n    }\n    int _2167 = int(_898.fa_counts.y + 0.5);\n    int param_1 = _2167;\n    float4 _2171 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2174 = _2171.yz;\n    int _2178 = int(_2171.w);\n    int param_2 = _2167 + 1;\n    float4 _2183 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2184 = _2183.x;\n    int _2190 = int(_898.fa_counts.w + 0.5) - 1;\n    int _2194 = int(_2153.z);\n    float3 _2459;\n    for (int k = 0; k < _2157; k++)\n    {\n        int _2207 = _2194 + k;\n        int param_3 = _2178 + (_2207 >> 2);\n        int _2224 = (_2167 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2207 & 3]) * 7);\n        int param_4 = _2224 + 6;\n        float4 _2229 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2229.w + 0.5) >> _2190) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2224;\n        float4 _2244 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2224 + 1;\n        float4 _2249 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2224 + 2;\n        float4 _2254 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2257 = _2244.xyz;\n        float _2262 = dot(_2257, world_pos) + _2244.w;\n        float3 _2264 = _2249.xyz;\n        float _2269 = dot(_2264, world_pos) + _2249.w;\n        float3 _2271 = _2254.xyz;\n        float _2276 = dot(_2271, world_pos) + _2254.w;\n        bool _2281 = abs(_2262) > 0.5;\n        bool _2289;\n        if (!_2281)\n        {\n            _2289 = abs(_2269) > 0.5;\n        }\n        else\n        {\n            _2289 = _2281;\n        }\n        bool _2297;\n        if (!_2289)\n        {\n            _2297 = abs(_2276) > 0.5;\n        }\n        else\n        {\n            _2297 = _2289;\n        }\n        if (_2297)\n        {\n            continue;\n        }\n        float _2312 = fast::clamp(dot(geo_normal, fast::normalize(_2271)) * _2229.z, 0.0, 1.0);\n        if (_2312 <= 0.0)\n        {\n            continue;\n        }\n        float _2332 = (fast::clamp((0.5 - abs(_2276)) * 10.0, 0.0, 1.0) * _2312) * _2229.x;\n        float2 _2340 = float2(_2262 + 0.5, 0.5 - _2269);\n        float2 _2350 = float2(dot(_2257, _2146), dot(_2264, _2146));\n        float2 _2360 = float2(dot(_2257, _2149), dot(_2264, _2149));\n        int param_8 = _2224 + 5;\n        float4 _2365 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2224 + 3;\n        float4 _2370 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2224 + 4;\n        float4 _2375 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2365.xyz;\n        bool _2385 = _2370.z > _2370.x;\n        if (_2385)\n        {\n            float4 param_11 = _2370;\n            float2 param_12 = _2340;\n            float2 param_13 = _2174;\n            float2 param_14 = _2350;\n            float2 param_15 = _2360;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2184 > 0.5) && (_2184 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2411 = fa_dc_to_linear(param_16);\n                float4 _14575 = tx;\n                _14575.x = _2411.x;\n                _14575.y = _2411.y;\n                _14575.z = _2411.z;\n                tx = _14575;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2332 * tex_a) * _2365.w, 0.0, 1.0)));\n        if (_2375.z > _2375.x)\n        {\n            float4 param_17 = _2375;\n            float2 param_18 = _2340;\n            float2 param_19 = _2174;\n            float2 param_20 = _2350;\n            float2 param_21 = _2360;\n            float4 _2455 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2184 > 1.5)\n            {\n                float3 param_22 = _2455.xyz;\n                float3 _2465 = fa_dc_to_srgb(param_22);\n                _2459 = _2465;\n            }\n            else\n            {\n                _2459 = _2455.xyz;\n            }\n            float3 _2474 = (_2459 * 2.0) - float3(1.0);\n            float2 _2479 = _2474.xy * _2229.y;\n            float3 _2501 = (fast::normalize(_2257) * _2479.x) + (fast::normalize(_2264) * _2479.y);\n            float3 _2504 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2504, fast::normalize((_2504 * fast::max(_2474.z, 0.0500000007450580596923828125)) + (_2501 - (_2504 * dot(_2504, _2501)))), float3(fast::clamp(_2332 * (_2385 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10465 = ix < org.x;\n    bool _10474;\n    if (!_10465)\n    {\n        _10474 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10474 = _10465;\n    }\n    bool _10482;\n    if (!_10474)\n    {\n        _10482 = iz < org.y;\n    }\n    else\n    {\n        _10482 = _10474;\n    }\n    bool _10491;\n    if (!_10482)\n    {\n        _10491 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10491 = _10482;\n    }\n    if (_10491)\n    {\n        return 0.0;\n    }\n    int _10501 = ((ix & 31) * 32) + (iz & 31);\n    int _10506 = base + (_10501 >> 2);\n    float4 _10517 = fa_light_tex.read(uint2(int2(_10506 & 1023, _10506 >> 10)), 0);\n    int _10520 = _10501 & 3;\n    float _10524;\n    if (_10520 == 0)\n    {\n        _10524 = _10517.x;\n    }\n    else\n    {\n        float _10532;\n        if (_10520 == 1)\n        {\n            _10532 = _10517.y;\n        }\n        else\n        {\n            float _10540;\n            if (_10520 == 2)\n            {\n                _10540 = _10517.z;\n            }\n            else\n            {\n                _10540 = _10517.w;\n            }\n            _10532 = _10540;\n        }\n        _10524 = _10532;\n    }\n    return float(y < (_10524 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_898.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _10570 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _10575 = _10570.xz - float2(0.5);\n    float2 _10578 = floor(_10575);\n    float2 _10582 = _10575 - _10578;\n    int _10586 = int(_10578.x);\n    int _10590 = int(_10578.y);\n    int _10594 = int(_898.fa_weather3.x);\n    int2 _10602 = int2(int(_898.fa_weather3.y), int(_898.fa_weather3.z));\n    int param = _10586;\n    int param_1 = _10590;\n    float _10610 = _10570.y;\n    float param_2 = _10610;\n    int param_3 = _10594;\n    int2 param_4 = _10602;\n    int _10618 = _10586 + 1;\n    int param_5 = _10618;\n    int param_6 = _10590;\n    float param_7 = _10610;\n    int param_8 = _10594;\n    int2 param_9 = _10602;\n    int _10632 = _10590 + 1;\n    int param_10 = _10586;\n    int param_11 = _10632;\n    float param_12 = _10610;\n    int param_13 = _10594;\n    int2 param_14 = _10602;\n    int param_15 = _10618;\n    int param_16 = _10632;\n    float param_17 = _10610;\n    int param_18 = _10594;\n    int2 param_19 = _10602;\n    float _10662 = _10582.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _10662), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _10662), _10582.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _898)\n{\n    return _898.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10252 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10262 = _10252 + float3(dot(_10252, _10252.yzx + float3(33.3300018310546875)));\n    return fract((_10262.x + _10262.y) * _10262.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10276 = floor(p);\n    float2 _10279 = fract(p);\n    float2 _10287 = (_10279 * _10279) * (float2(3.0) - (_10279 * 2.0));\n    float2 _10292 = mod(_10276, float2(period));\n    float2 _10299 = mod(_10276 + float2(1.0), float2(period));\n    float2 param = _10292;\n    float2 param_1 = float2(_10299.x, _10292.y);\n    float _10311 = _10287.x;\n    float2 param_2 = float2(_10292.x, _10299.y);\n    float2 param_3 = _10299;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10311), mix(fa_hash21(param_2), fa_hash21(param_3), _10311), _10287.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _898)\n{\n    float _10354 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10354 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10362 = xz * 3.0;\n    float2 _10368 = mod(floor(_10362), float2(3840.0));\n    float2 param = _10368 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10386 = fract(_10362) - float2(0.5);\n    float2 param_1 = _10368 + float2(3.0);\n    float2 param_2 = _10368 + float2(29.0);\n    float2 _10404 = _10386 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10368 + float2(17.0);\n    float _10416 = fract((_898.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10419 = length(_10404);\n    float _10424 = _10419 - (_10416 * 0.3499999940395355224609375);\n    return (_10404 / float2(fast::max(_10419, 9.9999997473787516355514526367188e-05))) * ((sin(_10424 * 70.0) * (((1.0 - _10416) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10424)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10386.x), abs(_10386.y))))) * _10354);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _10678 = fast::clamp(_898.fa_weather.x, 0.0, 1.0);\n    float wet = _10678;\n    float _10682 = fast::clamp(_898.fa_weather.y, 0.0, 1.0);\n    float snow = _10682;\n    float _10686 = fast::clamp(_898.fa_weather.w, 0.0, 1.0);\n    float pud = _10686;\n    if (((_10678 <= 0.0) && (_10682 <= 0.0)) && (_10686 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10704 = 1.0 - fa_shelter(param, _898, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _10706 = wet;\n    float _10707 = _10706 * _10704;\n    wet = _10707;\n    float _10709 = snow;\n    float _10710 = _10709 * _10704;\n    snow = _10710;\n    float _10712 = pud;\n    float _10713 = _10712 * _10704;\n    pud = _10713;\n    if (((_10707 <= 0.0) && (_10710 <= 0.0)) && (_10713 <= 0.0))\n    {\n        return;\n    }\n    float3 _10728 = s.normal;\n    float _10732 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_10728).y);\n    float _10735 = s.metallic;\n    float _10737 = 1.0 - fast::clamp(_10735, 0.0, 1.0);\n    float _10741 = 1.0 - _10732;\n    float _10742 = wet * _10741;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10742) * _10737));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _10742);\n    float _10765 = (0.300000011920928955078125 * _10742) * _10737;\n    if (_10765 > s.clearcoat)\n    {\n        s.clearcoat = _10765;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10778;\n    if (pud > 0.0)\n    {\n        _10778 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10778 = 0.0;\n    }\n    if (_10778 > 0.0)\n    {\n        float2 _10796 = fa_world_pos.xz + fa_weather_origin(_898);\n        float2 param_1 = _10796 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10796 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10829 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10778) * _10741;\n        if (_10829 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10829));\n            float _10844 = fast::clamp(_898.fa_weather2.x, 0.0, 1.0);\n            if (_10844 > 0.0)\n            {\n                float2 param_5 = _10796;\n                float param_6 = _10844;\n                float param_7 = fa_footprint;\n                float2 _10856 = fa_ripples(param_5, param_6, param_7, _898);\n                n += (float3(_10856.x, 0.0, _10856.y) * _10829);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10829));\n            s.metallic *= (1.0 - _10829);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10829);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10829);\n            s.clearcoat = fast::max(s.clearcoat, _10829);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_898.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_10732 * 0.949999988079071044921875));\n    s.metallic *= _10741;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10732);\n    s.clearcoat *= _10741;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _11558 = float(3 << rootLevel);\n    float span = _11558;\n    float3 _11564 = floor(rel / float3(_11558));\n    bool _11567 = any(_11564 < float3(0.0));\n    bool _11575;\n    if (!_11567)\n    {\n        _11575 = any(_11564 >= dims);\n    }\n    else\n    {\n        _11575 = _11567;\n    }\n    if (_11575)\n    {\n        return 0;\n    }\n    int _11595 = int((_11564.x + (dims.x * (_11564.y + (dims.y * _11564.z)))) + 0.5);\n    int param = base + (_11595 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_11595 & 3]);\n    float3 org = _11564 * span;\n    int _11613 = rootLevel + 2;\n    for (int k = 0; (k < _11613) && (code > 0); k++)\n    {\n        float _11626 = span;\n        float _11627 = _11626 * 0.5;\n        span = _11627;\n        float3 _11629 = org;\n        float3 _11634 = step(_11629 + float3(_11627), rel);\n        org = _11629 + (_11634 * _11627);\n        int _11652 = int(((_11634.x + (2.0 * _11634.y)) + (4.0 * _11634.z)) + 0.5);\n        int param_1 = (base + code) + (_11652 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_11652 & 3]);\n    }\n    int _11669;\n    if (code < 0)\n    {\n        _11669 = -code;\n    }\n    else\n    {\n        _11669 = 0;\n    }\n    return _11669;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5677 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5680 = _5677.x;\n    float _5682 = _5677.z;\n    float2 e = float2(_5680, _5682);\n    if (_5677.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5682)) * ((_5680 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5680)) * ((_5682 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _11684 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11692 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11700 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _11704 = fast::max(_11684.w, 9.9999997473787516355514526367188e-05);\n    float3 _11712 = (fa_world_pos - _11684.xyz) / float3(_11704);\n    int _11719 = region + int(_11700.x + 0.5);\n    int param_3 = _11719;\n    float3 param_4 = _11712;\n    float3 param_5 = _11692.xyz;\n    int param_6 = int(_11692.w + 0.5);\n    int _11733 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_11733 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _11747 = _11712 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _11751 = _11719 + _11733;\n    int param_7 = _11751;\n    float4 _11753 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _11757 = _11753.x < 0.0;\n    int _11760;\n    if (_11757)\n    {\n        _11760 = min(int(_11753.y + 0.5), 8);\n    }\n    else\n    {\n        _11760 = 1;\n    }\n    float _11774 = 0.3257350027561187744140625 * n.y;\n    float _11778 = 0.3257350027561187744140625 * n.z;\n    float _11782 = 0.3257350027561187744140625 * n.x;\n    float _11789 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11796 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11805 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11812 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11825 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _11835 = 8 + int(_11700.w);\n    int _11847;\n    float _12003;\n    float _12016;\n    float _12030;\n    for (int i = 0; i < _11760; i++)\n    {\n        if (_11757)\n        {\n            int param_8 = (_11751 + 1) + (i / 4);\n            _11847 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _11847 = _11733;\n        }\n        float4 brick = _11753;\n        if (_11757)\n        {\n            int param_9 = _11719 + _11847;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _11880 = int(brick.x + 0.5);\n        int _11883 = _11880 & 15;\n        float _11887 = float(1 << _11883);\n        bool _11890 = !_11757;\n        bool _11896;\n        if (_11890)\n        {\n            _11896 = (_11880 & 16) != 0;\n        }\n        else\n        {\n            _11896 = _11890;\n        }\n        bool _11900 = (_11880 & 32) != 0;\n        float3 spot = _11712;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_11757)\n        {\n            float3 _11909 = spot;\n            float3 _11918 = fast::clamp(_11909, brick.yzw, brick.yzw + float3(3.0 * _11887));\n            float _11925 = 1.0 - (length(_11909 - _11918) / _11887);\n            within = _11925;\n            spot = _11918;\n            if (!(_11925 > 0.0))\n            {\n                continue;\n            }\n            float _11935 = 1.0 - within;\n            pull = within / fast::max(_11935 * _11935, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _11704 * _11887;\n            info.x = float(_11883);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _11962 = (spot - brick.yzw) / float3(_11887);\n        float3 _11965 = floor(_11962);\n        float3 _11966 = fast::clamp(_11965, float3(0.0), float3(2.0));\n        float3 _11971 = fast::clamp(_11962 - _11966, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _11835; k++)\n        {\n            float _11989 = float(k & 1);\n            float _11993 = float((k >> 1) & 1);\n            float _11997 = float((k >> 2) & 1);\n            if (_11989 > 0.5)\n            {\n                _12003 = _11971.x;\n            }\n            else\n            {\n                _12003 = 1.0 - _11971.x;\n            }\n            if (_11993 > 0.5)\n            {\n                _12016 = _11971.y;\n            }\n            else\n            {\n                _12016 = 1.0 - _11971.y;\n            }\n            if (_11997 > 0.5)\n            {\n                _12030 = _11971.z;\n            }\n            else\n            {\n                _12030 = 1.0 - _11971.z;\n            }\n            float w = (_12003 * _12016) * _12030;\n            float3 _12044 = _11966 + float3(_11989, _11993, _11997);\n            int _12057 = int(((_12044.x + (4.0 * _12044.y)) + (16.0 * _12044.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11719 + _11847) + 1) + (_12057 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _12077 = int(blocks[_12057 & 3]);\n            if (_12077 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12077 < 0))\n            {\n                continue;\n            }\n            float2 _12104 = float2(float(_12077 % 102) * 10.0, 1024.0 + (float(_12077 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_11900)\n            {\n                float2 param_11 = _12104 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _12127 = ((_11747 - (brick.yzw + (_12044 * _11887))) * _11704) - moved;\n            float _12130 = length(_12127);\n            if (_12130 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _12139 = _12127 / float3(_12130);\n                float _12146 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12139, n)) * 0.5);\n                w *= (_12146 * _12146);\n                if (!_11896)\n                {\n                    float3 param_12 = _12139;\n                    float2 param_13 = (_12104 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _12167 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _12174 = fast::min(_12130 / _11700.y, 1.0);\n                    float _12177 = _12167.x;\n                    if (_12174 > _12177)\n                    {\n                        float _12190 = fast::max(_12167.y - (_12177 * _12177), 0.0);\n                        float _12195 = _12174 - _12177;\n                        float _12204 = _12190 / fast::max(_12190 + (_12195 * _12195), 9.9999999600419720025001879548654e-13);\n                        w *= ((_12204 * _12204) * _12204);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _12104 + float2(0.5, 10.5);\n            float4 _12224 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _12104 + float2(1.5, 10.5);\n            float4 _12229 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _12104 + float2(2.5, 10.5);\n            float4 _12234 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _12104 + float2(3.5, 10.5);\n            float4 _12239 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _12104 + float2(4.5, 10.5);\n            float4 _12244 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _12104 + float2(5.5, 10.5);\n            float4 _12249 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _12104 + float2(6.5, 10.5);\n            here += ((((((((((_12224.xyz * 0.2820948064327239990234375) + (float3(_12224.w, _12229.xy) * _11774)) + (float3(_12229.zw, _12234.x) * _11778)) + (_12234.yzw * _11782)) + (_12239.xyz * _11789)) + (float3(_12239.w, _12244.xy) * _11796)) + (float3(_12244.zw, _12249.x) * _11805)) + (_12249.yzw * _11812)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _11825)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12340 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12340 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12340 / total));\n        weights += _12340;\n        if (_11890 || (_12340 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11965, float3(1.0)), 2.0);\n        }\n        if (_11757 && (_12340 > strongest))\n        {\n            strongest = _12340;\n            spacing = _11704 * _11887;\n            info.x = float(_11883);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _11700.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _12414 = !moving;\n    bool _12421;\n    if (_12414)\n    {\n        _12421 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12421 = _12414;\n    }\n    if (_12421)\n    {\n        return;\n    }\n    float4 _12426 = slot;\n    float _12428 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12426;\n    spacing = _12428;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _12437 = left * layer.w;\n    bool _12440 = !(left > 0.001000000047497451305389404296875);\n    bool _12447;\n    if (!_12440)\n    {\n        _12447 = !(_12437 > 0.0);\n    }\n    else\n    {\n        _12447 = _12440;\n    }\n    if (_12447)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12437);\n    left -= _12437;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _12465 = int(_898.fa_gi_px.y + 0.5);\n    int _12470 = int(_898.fa_gi_px.z + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _12470) && (i < 8); i++)\n    {\n        int param = _12465;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12512 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _12512;\n        if (!(_12512.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12470 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6497 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6505 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6508 = int(_6497);\n    int _6511 = int(_6505);\n    float _6521 = _6505 - float(_6511);\n    int _6576 = (_6508 * 9) + _6511;\n    int _6596 = ((_6508 + 1) * 9) + _6511;\n    return mix(mix(_6572[_6576], _6572[_6576 + 1], _6521), mix(_6572[_6596], _6572[_6596 + 1], _6521), _6497 - float(_6508));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _14383 = false;\n    float _14384 = 1.0;\n    float _14385 = 1.0;\n    float _14386 = 1.0;\n    float _14387 = 0.0;\n    float _14388 = 0.0;\n    float _14389 = 0.0;\n    float _14390 = 0.0;\n    float _14392 = 1.0;\n    bool _14393 = false;\n    float3 _14394 = float3(0.0);\n    float _14395 = 1.0;\n    float _14396 = 1.0;\n    float _14397 = 1.0;\n    float _14398 = 0.0;\n    float _14399 = 0.0;\n    float3 _14400 = float3(1.0, 0.0, 0.0);\n    float3 _14401 = float3(0.0, 0.0, 1.0);\n    float _14402 = 1.0;\n    float _14403 = 1.0;\n    bool _14404 = false;\n    float _14405 = 0.0;\n    float3 _14406 = float3(1.0, 0.0, 0.0);\n    float _14407 = 0.0;\n    float _14408 = 0.0;\n    float3 _14409 = float3(1.0);\n    float _14410 = 0.0;\n    float _6655 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6659 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6664 = (_6655 != 1.0) || (_6659 != 1.5);\n    bool _6672;\n    if (!_6664)\n    {\n        _6672 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6672 = _6664;\n    }\n    if (_6672)\n    {\n        float _6680 = (_6659 - 1.0) / (_6659 + 1.0);\n        f0 = mix(fast::min(float3(_6680 * _6680) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6655, s.albedo, float3(metallic));\n        _14384 = mix(_6655, 1.0, metallic);\n        _14383 = true;\n    }\n    float _6707 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6707 > 0.0)\n    {\n        float _6715 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14387 = _6707;\n        _14388 = _6715;\n        float _6722 = _6715 * _6715;\n        _14389 = _6722;\n        _14390 = _6722 * _6722;\n        float _6734 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14392 = _6734;\n        _14385 = 1.0 - (_6707 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6734, 0.0, 1.0), 5.0))));\n        _14383 = true;\n    }\n    float3 _6753 = fast::max(s.sheen_color, float3(0.0));\n    float _6762 = fast::max(_6753.x, fast::max(_6753.y, _6753.z));\n    if (_6762 > 0.0)\n    {\n        float _6770 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14393 = true;\n        _14394 = _6753;\n        _14395 = _6770;\n        _14396 = _6770 * _6770;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6770;\n        float _6787 = fa_sheen_albedo(param, param_1);\n        _14398 = _6787;\n        _14397 = 1.0 - fast::min(_6762 * _6787, 1.0);\n        _14383 = true;\n    }\n    _14386 = _14385 * _14397;\n    float _6806 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6806 != 0.0)\n    {\n        float3 _6821 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6821;\n        if (dot(_6821, _6821) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6837 = t;\n        float3 _6838 = fast::normalize(_6837);\n        t = _6838;\n        float3 _6863 = fast::normalize((_6838 * cos(s.anisotropy_rotation)) + ((cross(n, _6838) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14400 = _6863;\n        _14401 = cross(n, _6863);\n        float _6873 = roughness * roughness;\n        float _6879 = mix(_6873, 1.0, _6806 * _6806);\n        bool _6881 = _6806 > 0.0;\n        _14402 = _6881 ? _6879 : _6873;\n        _14403 = _6881 ? _6873 : _6879;\n        _14399 = _6806;\n        _14383 = true;\n    }\n    float _6898 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6898 > 0.0)\n    {\n        float3 _6913 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6913;\n        if (dot(_6913, _6913) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6928 = t_1;\n        float3 _6929 = fast::normalize(_6928);\n        t_1 = _6929;\n        float3 _6938 = cross(n, _6929) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14406 = fast::normalize((t_1 * s.hair_flow.x) + (_6938 * s.hair_flow.y));\n        }\n        else\n        {\n            _14406 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6938 * sin(s.anisotropy_rotation)));\n        }\n        _14404 = true;\n        _14405 = _6898;\n        _14407 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _14408 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14409 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _14410 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6898;\n        _14383 = true;\n    }\n    return FaLayers{ short(_14383), _14384, _14385, _14386, _14387, _14388, _14389, _14390, i.world_normal, _14392, short(_14393), _14394, _14395, _14396, _14397, _14398, _14399, _14400, _14401, _14402, _14403, short(_14404), _14405, _14406, _14407, _14408, _14409, _14410 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _898, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_898.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5657 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5657;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _898)\n{\n    return 1.0 + (3.0 * fast::clamp(_898.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _898, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6309 = (1.0 - _898.fa_rpa_tile.w) - _898.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6314 = _898.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6309 > 0.0005000000237487256526947021484375)\n    {\n        if (_6314)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _898.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _898, fa_env_smp, fa_probe_atlas) * _6309;\n            }\n        }\n        else\n        {\n            amb = _898.fa_ambient.xyz * _6309;\n        }\n    }\n    bool _6364 = _898.fa_rpa_tile.w > 0.0;\n    if (_6364)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _898.fa_rpa_tile.xy;\n            float param_4 = _898.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _898, fa_env_smp, fa_probe_atlas) * _898.fa_rpa_tile.w);\n        }\n    }\n    bool _6395 = _898.fa_rpb_tile.w > 0.0;\n    if (_6395)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _898.fa_rpb_tile.xy;\n            float param_7 = _898.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _898, fa_env_smp, fa_probe_atlas) * _898.fa_rpb_tile.w);\n        }\n    }\n    if ((_6314 || _6364) || _6395)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_898);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _10944 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _10949 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _10954 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _10959 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _10962 = _10959.z < 0.5;\n    bool _10970;\n    if (!_10962)\n    {\n        _10970 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _10970 = _10962;\n    }\n    if (_10970)\n    {\n        return float3(0.0);\n    }\n    float _10977 = fast::max(_10944.w, 9.9999997473787516355514526367188e-05);\n    float3 _10980 = _10949.xyz;\n    float3 _10984 = _10944.xyz;\n    float3 _10988 = (fa_world_pos - _10984) / float3(_10977);\n    float3 _10997 = fast::min(_10988 + float3(0.5), (_10980 - float3(0.5)) - _10988);\n    float _11006 = fast::min(_10997.x, fast::min(_10997.y, _10997.z));\n    if (!(_11006 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11021 = _10980 - float3(1.0);\n    float3 _11022 = fast::clamp(_10988, float3(0.0), _11021);\n    float3 _11030 = fast::min(floor(_11022), fast::max(_10980 - float3(2.0), float3(0.0)));\n    float3 _11034 = _11022 - _11030;\n    float3 _11045 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10977));\n    int _11050 = int(_10954.y + 0.5);\n    float _11055 = 0.3257350027561187744140625 * n.y;\n    float _11059 = 0.3257350027561187744140625 * n.z;\n    float _11063 = 0.3257350027561187744140625 * n.x;\n    float _11070 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11077 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11086 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11093 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11106 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11113 = 8 + int(_10959.w);\n    float _11140;\n    float _11153;\n    float _11167;\n    for (int k = 0; k < _11113; k++)\n    {\n        float _11126 = float(k & 1);\n        float _11130 = float((k >> 1) & 1);\n        float _11134 = float((k >> 2) & 1);\n        if (_11126 > 0.5)\n        {\n            _11140 = _11034.x;\n        }\n        else\n        {\n            _11140 = 1.0 - _11034.x;\n        }\n        if (_11130 > 0.5)\n        {\n            _11153 = _11034.y;\n        }\n        else\n        {\n            _11153 = 1.0 - _11034.y;\n        }\n        if (_11134 > 0.5)\n        {\n            _11167 = _11034.z;\n        }\n        else\n        {\n            _11167 = 1.0 - _11034.z;\n        }\n        float _11177 = (_11140 * _11153) * _11167;\n        if (!(_11177 > 0.0))\n        {\n            continue;\n        }\n        float3 _11190 = fast::min(_11030 + float3(_11126, _11130, _11134), _11021);\n        int _11210 = int(((_10954.x + _11190.x) + (_10949.x * (_11190.y + (_10949.y * _11190.z)))) + 0.5);\n        float2 _11224 = float2(float(_11210 % _11050) * 10.0, 1024.0 + (float(_11210 / _11050) * 11.0));\n        float2 param_4 = _11224 + float2(9.5, 10.5);\n        float4 _11232 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11235 = _11232.y < 0.5;\n        bool _11244;\n        if (!_11235)\n        {\n            _11244 = _11232.x > _10959.y;\n        }\n        else\n        {\n            _11244 = _11235;\n        }\n        if (_11244)\n        {\n            continue;\n        }\n        float3 _11256 = _11045 - (_10984 + (_11190 * _10977));\n        float _11259 = length(_11256);\n        float3 _11265 = _11256 / float3(fast::max(_11259, 9.9999997473787516355514526367188e-05));\n        float _11275 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11265, n) + 1.0) * 0.5);\n        float w = _11177 * (_11275 * _11275);\n        float3 param_5 = _11265;\n        float2 param_6 = (_11224 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11294 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11301 = _11259 / fast::max(_10954.z, 9.9999997473787516355514526367188e-05);\n        float _11304 = _11294.x;\n        if (_11301 > _11304)\n        {\n            float _11317 = fast::max(_11294.y - (_11304 * _11304), 0.0);\n            float _11322 = _11301 - _11304;\n            float _11331 = _11317 / fast::max(_11317 + (_11322 * _11322), 9.9999999600419720025001879548654e-13);\n            w *= ((_11331 * _11331) * _11331);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11224 + float2(0.5, 10.5);\n        float2 param_8 = _11224 + float2(1.5, 10.5);\n        float2 param_9 = _11224 + float2(2.5, 10.5);\n        float2 param_10 = _11224 + float2(3.5, 10.5);\n        float2 param_11 = _11224 + float2(4.5, 10.5);\n        float2 param_12 = _11224 + float2(5.5, 10.5);\n        float2 param_13 = _11224 + float2(6.5, 10.5);\n        float2 param_14 = _11224 + float2(7.5, 10.5);\n        float2 param_15 = _11224 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11055)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11059)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11063)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11070)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11077)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11086)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11093)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11106)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11006 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11455;\n    if (_898.fa_gi.z > 0.5)\n    {\n        _11455 = _10959.x;\n    }\n    else\n    {\n        _11455 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_10954.w * _11455);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _11475 = _898.fa_stereo_px.x > 0.0;\n    bool _11483;\n    if (_11475)\n    {\n        _11483 = gl_FragCoord.x >= _898.fa_stereo_px.x;\n    }\n    else\n    {\n        _11483 = _11475;\n    }\n    float4 _11484;\n    if (_11483)\n    {\n        _11484 = _898.fa_camera_pos_r;\n    }\n    else\n    {\n        _11484 = _898.fa_camera_pos;\n    }\n    float3 _11496 = fast::normalize(_11484.xyz - fa_world_pos);\n    int _11501 = int(_898.fa_gi.x + 0.5);\n    int _11506 = int(_898.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11506) && (k < 8); k++)\n    {\n        int param = _11501 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11496;\n        float3 _11531 = fa_gi_grid(param, param_1, param_2, param_3, _898, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _11536 = param_3 * left;\n        acc += (_11531 * _11536);\n        left -= _11536;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _12849 = 1.0 - fa_pv_cover;\n    float left = _12849;\n    if ((_898.fa_gi.y > 0.5) && (_12849 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12864 = fa_gi_light(param, param_1, param_2, _898, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _12864;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _898, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_898.fa_gi_px.x > 0.5)\n    {\n        float4 _12905 = float4(fa_world_pos, 1.0);\n        float2 _12924 = float2(dot(_898.fa_ct_vpx, _12905), dot(_898.fa_ct_vpy, _12905)) / float2(fast::max(dot(_898.fa_ct_vpw, _12905), 9.9999997473787516355514526367188e-05));\n        float _12933;\n        if (_898.fa_ct_a.y > 0.5)\n        {\n            _12933 = (_12924.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12933 = 0.5 - (_12924.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_12924.x * 0.5) + 0.5, _12933) * _898.fa_ct_a.zw), int2(0), int2(_898.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_898.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _898.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _898, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_898.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _898, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_898.fa_cl_info.x) + int(_898.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _898, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _898)\n{\n    return li * ((_898.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _898) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8485;\n    if (fa_lm.z > 0.5)\n    {\n        _8485 = 0.0;\n    }\n    else\n    {\n        _8485 = (1.0 - fast::clamp(_898.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8498 = _8485 < 1.0;\n    bool _8504;\n    if (_8498)\n    {\n        int param = li;\n        _8504 = fa_light_baked(param, _898, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _8504 = _8498;\n    }\n    return _8504 ? _8485 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _898) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _898);\n    float3 _8759 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8765;\n    if (fa_light_type(param_2, _898, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8765 = fast::normalize(_8759);\n    }\n    else\n    {\n        _8765 = fast::normalize(_8759 - world_pos);\n    }\n    float3 _8780;\n    if (dot(gn, _8765) < 0.0)\n    {\n        _8780 = -gn;\n    }\n    else\n    {\n        _8780 = gn;\n    }\n    return _8780;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1085 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1098 = (c - (ru * hx)) - p;\n        float3 _1104 = ru * (2.0 * hx);\n        float _1110 = fast::max(dot(_1104, _1104), 9.9999999392252902907785028219223e-09);\n        float _1114 = dot(_1098, _1104);\n        float t = fast::clamp((-_1114) / _1110, 0.0, 1.0);\n        if (_1085)\n        {\n            float _1129 = dot(r, _1104);\n            float _1135 = _1110 - (_1129 * _1129);\n            if (abs(_1135) > (9.9999997473787516355514526367188e-06 * _1110))\n            {\n                t = fast::clamp(((dot(r, _1098) * _1129) - _1114) / _1135, 0.0, 1.0);\n            }\n        }\n        return (p + _1098) + (_1104 * t);\n    }\n    float3 q = p;\n    float _1167 = dot(r, axis);\n    bool _1175;\n    if (_1085)\n    {\n        _1175 = abs(_1167) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1175 = _1085;\n    }\n    if (_1175)\n    {\n        float _1185 = dot(c - p, axis) / _1167;\n        if (_1185 > 0.0)\n        {\n            q = p + (r * _1185);\n        }\n    }\n    float3 _1198 = q - c;\n    float2 xy = float2(dot(_1198, ru), dot(_1198, uu));\n    if (shape > 0.5)\n    {\n        float _1213 = length(xy);\n        if (_1213 > hx)\n        {\n            xy *= (hx / _1213);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _772 = abs(d);\n    float _774 = _772.x;\n    float _776 = _772.y;\n    bool _777 = _774 >= _776;\n    bool _785;\n    if (_777)\n    {\n        _785 = _774 >= _772.z;\n    }\n    else\n    {\n        _785 = _777;\n    }\n    int _786;\n    if (_785)\n    {\n        _786 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _800;\n        if (_776 >= _772.z)\n        {\n            _800 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _800 = (d.z > 0.0) ? 4 : 5;\n        }\n        _786 = _800;\n    }\n    return _786;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1005 = dot(d, right);\n    float _1009 = dot(d, up);\n    float _1020;\n    if (((_1005 * _1005) + (_1009 * _1009)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1020 = precise::atan2(_1009, _1005) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1020 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1020 - floor(_1020)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1251 = fa_light_base(param, _898);\n    bool _1255 = _898.fa_ambient.w > 4.5;\n    int param_1 = _1251;\n    float4 _1259 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1251 + 1;\n    float4 _1264 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1267 = _1264.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1278 = _1255 && (_1267 > 2.5);\n    fa_light_is_area = _1278;\n    bool _1280 = _1267 < 0.5;\n    float3 l;\n    if (_1280)\n    {\n        l = fast::normalize(_1259.xyz);\n        if (_1255)\n        {\n            int param_3 = _1251 + 6;\n            float4 _1294 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1294.z > 0.5)\n            {\n                int param_4 = _1251 + 4;\n                float4 _1304 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1251 + 5;\n                float4 _1309 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1294.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1304.xyz) * _1304.w, (-dot(world_pos, _1309.xyz)) * _1309.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1339 = _1259.xyz;\n        float3 _1341 = _1339 - world_pos;\n        float3 to_light = _1341;\n        float _1344 = length(_1341);\n        float reach = _1344;\n        bool front = true;\n        if (_1278)\n        {\n            int param_8 = _1251 + 7;\n            reach = fast::max(_1344 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1251 + 4;\n            float4 _1368 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1251 + 5;\n            float4 _1373 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1251 + 6;\n            float4 _1378 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1379 = _1378.w;\n            int param_12 = _1251 + 2;\n            float3 _1386 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1388 = _1379 > 1.5;\n            bool _1396;\n            if (!_1388)\n            {\n                _1396 = dot(_1386, to_light) < 0.0;\n            }\n            else\n            {\n                _1396 = _1388;\n            }\n            front = _1396;\n            float3 r = float3(0.0);\n            bool _1402 = _898.fa_stereo_px.x > 0.0;\n            bool _1413;\n            if (_1402)\n            {\n                _1413 = gl_FragCoord.x >= _898.fa_stereo_px.x;\n            }\n            else\n            {\n                _1413 = _1402;\n            }\n            float4 _1414;\n            if (_1413)\n            {\n                _1414 = _898.fa_camera_pos_r;\n            }\n            else\n            {\n                _1414 = _898.fa_camera_pos;\n            }\n            float3 _1427 = _1414.xyz - world_pos;\n            bool _1431 = dot(n, n) > 0.5;\n            bool _1439;\n            if (_1431)\n            {\n                _1439 = dot(_1427, _1427) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1439 = _1431;\n            }\n            if (_1439)\n            {\n                r = reflect(-fast::normalize(_1427), fast::normalize(n));\n            }\n            float3 param_13 = _1339;\n            float3 param_14 = _1386;\n            float3 param_15 = _1368.xyz;\n            float3 param_16 = _1373.xyz;\n            float param_17 = _1368.w;\n            float param_18 = _1373.w;\n            float param_19 = _1379;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1475 = length(to_light);\n        dist = _1475;\n        l = to_light / float3(fast::max(_1475, 9.9999997473787516355514526367188e-05));\n        float _1489 = reach / fast::max(_1259.w, 0.001000000047497451305389404296875);\n        float _1495 = fast::clamp(1.0 - (_1489 * _1489), 0.0, 1.0);\n        float _1497;\n        if (front)\n        {\n            _1497 = _1495 * _1495;\n        }\n        else\n        {\n            _1497 = 0.0;\n        }\n        atten = _1497;\n        bool _1508 = _1267 < 2.5;\n        if ((_1267 > 1.5) && _1508)\n        {\n            int param_22 = _1251 + 2;\n            float4 _1516 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1526 = _1516.w;\n            int param_23 = _1251 + 3;\n            float4 _1531 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1532 = _1531.x;\n            float cos_inner = _1532;\n            if (_1532 > 1.5)\n            {\n                cos_inner = mix(_1526, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1526, cos_inner, dot(-l, fast::normalize(_1516.xyz)));\n        }\n        if (_1255 && (_1267 < 1.5))\n        {\n            int param_24 = _1251 + 6;\n            float4 _1556 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1556.z > 0.5)\n            {\n                float3 _1564 = -to_light;\n                int param_25 = _1251 + 4;\n                int param_26 = _1251 + 5;\n                float3 _1578 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1582 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1591 = float3(dot(_1564, _1578), dot(_1564, _1582), dot(_1564, cross(_1578, _1582)));\n                float3 param_27 = _1591;\n                int _1595 = fa_cube_face(param_27);\n                int param_28 = _1595;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1622 = float2(dot(_1591, cross(param_29, param_30)), dot(_1591, param_30)) / float2(fast::max(dot(_1591, param_29), 9.9999997473787516355514526367188e-05));\n                int _1626 = _1595 / 3;\n                float2 param_31 = _1556.xy + (float2(float(_1595 - (_1626 * 3)), float(_1626)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1622.x), 0.5 - (0.5 * _1622.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1251 + 7;\n            float4 _1656 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1656.z > 0.5)\n            {\n                int param_34 = _1251 + 2;\n                int param_35 = _1251 + 4;\n                int param_36 = _1251 + 5;\n                float2 param_37 = _1656.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1255 && _1508)\n            {\n                int param_42 = _1251 + 6;\n                float4 _1703 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1251 + 7;\n                float4 _1708 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1711 = _1703.z > 0.5;\n                bool _1718;\n                if (!_1711)\n                {\n                    _1718 = _1708.z > 0.5;\n                }\n                else\n                {\n                    _1718 = _1711;\n                }\n                if (_1718)\n                {\n                    int param_44 = _1251 + 2;\n                    float4 _1725 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1729 = fast::normalize(_1725.xyz);\n                    int param_45 = _1251 + 4;\n                    float4 _1734 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1251 + 5;\n                    float4 _1739 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1711)\n                    {\n                        float3 _1747 = -to_light;\n                        float _1754 = _1725.w;\n                        float _1770 = 0.5 / fast::max(dot(_1747, _1729) * (sqrt(fast::max(1.0 - (_1754 * _1754), 0.0)) / fast::max(_1754, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1703.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1747, _1734.xyz) * _1770), 0.5 - (dot(_1747, _1739.xyz) * _1770));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1708.z > 0.5)\n                    {\n                        float2 param_49 = _1708.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1729;\n                        float3 param_52 = _1734.xyz;\n                        float3 param_53 = _1739.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14371 = _1264.xyz * atten;\n    if (_1255)\n    {\n        _14371 *= fa_light_tint;\n    }\n    int _1839;\n    if (_1280)\n    {\n        _1839 = 0;\n    }\n    else\n    {\n        _1839 = ((_1267 > 1.5) && (_1267 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _14371, atten, 1.0, dist, _1839 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2595)\n{\n    float _2583;\n    if (i == 0)\n    {\n        _2583 = _2595.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2601;\n        if (i == 1)\n        {\n            _2601 = _2595.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2609;\n            if (i == 2)\n            {\n                _2609 = _2595.fa_shadow_split.z;\n            }\n            else\n            {\n                _2609 = _2595.fa_shadow_split.w;\n            }\n            _2601 = _2609;\n        }\n        _2583 = _2601;\n    }\n    return _2583;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2595)\n{\n    int param = (int(_2595.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2595)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3052 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2595);\n    int _3055 = entry & 3;\n    float _3058;\n    if (_3055 == 0)\n    {\n        _3058 = _3052.x;\n    }\n    else\n    {\n        float _3066;\n        if (_3055 == 1)\n        {\n            _3066 = _3052.y;\n        }\n        else\n        {\n            float _3074;\n            if (_3055 == 2)\n            {\n                _3074 = _3052.z;\n            }\n            else\n            {\n                _3074 = _3052.w;\n            }\n            _3066 = _3074;\n        }\n        _3058 = _3066;\n    }\n    return _3058;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2595)\n{\n    float _3101 = 0.125 * exp2(float(level0));\n    float _3107 = exp2(float(got - level0));\n    float _3130 = _3101 * _3107;\n    return float4(_2595.fa_vsm_win[got].xy + (floor((page + floor(((_2595.fa_vsm_win[level0].xy - _2595.fa_vsm_win[got].xy) / float2(_3101)) + float2(0.5))) / float2(_3107)) * _3130), _3130, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2595)\n{\n    float _3149 = 0.125 * exp2(float(level0));\n    float2 _3158 = floor((at - _2595.fa_vsm_win[level0].xy) / float2(_3149));\n    float _3160 = _3158.x;\n    bool _3161 = _3160 < 0.0;\n    bool _3168;\n    if (!_3161)\n    {\n        _3168 = _3158.y < 0.0;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    bool _3175;\n    if (!_3168)\n    {\n        _3175 = _3160 >= 64.0;\n    }\n    else\n    {\n        _3175 = _3168;\n    }\n    bool _3182;\n    if (!_3175)\n    {\n        _3182 = _3158.y >= 64.0;\n    }\n    else\n    {\n        _3182 = _3175;\n    }\n    if (_3182)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3198 = (int2(_2595.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3158)) & int2(63);\n    int param = level0;\n    int param_1 = (_3198.y * 64) + _3198.x;\n    float _3210 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2595);\n    if (_3210 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3222 = (int(_3210 + 0.5) >> 14) & 15;\n    if (_3222 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3222;\n        float2 param_4 = _3158;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2595).xyz, _3210);\n    }\n    return float4(_2595.fa_vsm_win[level0].xy + (_3158 * _3149), _3149, _3210);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2595)\n{\n    int _3259 = int(found.w + 0.5);\n    int _3267 = (_3259 & 16383) - 1;\n    int _3273 = int(_2595.fa_vsm_az.w + 0.5);\n    float _3277 = found.z * 0.0078125;\n    float _3282;\n    if (_2595.fa_shadow_bias.y > 0.0)\n    {\n        _3282 = _2595.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3282 = found.z * 0.01171875;\n    }\n    float _3295 = _3282 * b.z;\n    int _3321 = _3267 / _3273;\n    float2 _3332 = float2(float(_3267 - (_3321 * _3273)), float(_3321)) * 136.0;\n    uv = ((_3332 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3295)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2595.fa_vsm_atlas.xy;\n    rect = float4((_3332 + float2(0.5)) / _2595.fa_vsm_atlas.xy, (_3332 + float2(135.5)) / _2595.fa_vsm_atlas.xy);\n    float _3366 = fast::max(_2595.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3371;\n    if (_2595.fa_shadow_bias.x > 0.0)\n    {\n        _3371 = _2595.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3371 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3295)) - _2595.fa_vsm_ax.w) * _2595.fa_vsm_ay.w, 0.0, 1.0) - ((_3371 * (1.0 + (0.5 * b.w))) / _3366), _3277, _3366, ((_3277 * fast::min(b.w, 3.0)) * 0.5) / _3366);\n    fa_vsm_fresh = float(_3259 >> 18);\n    return (_3259 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2595)\n{\n    float _2899 = fast::max(_2595.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2904 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2910 = sqrt(1.0 - (_2904 * _2904));\n    float _2918 = fast::min(_2910 / fast::max(_2904, 0.20000000298023223876953125), 4.0);\n    float _2923;\n    if (_2595.fa_shadow_bias.y > 0.0)\n    {\n        _2923 = _2595.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2923 = 1.5 * _2595.fa_shadow_info[ci].x;\n    }\n    float4 _2948 = _2595.fa_shadow_mat[ci] * float4(world + (n * (_2923 * _2910)), 1.0);\n    rect = _2595.fa_shadow_rect[ci];\n    uv = _2948.xy;\n    z = float4(0.0);\n    float _2956 = _2948.x;\n    bool _2959 = _2956 < rect.x;\n    bool _2968;\n    if (!_2959)\n    {\n        _2968 = _2956 > rect.z;\n    }\n    else\n    {\n        _2968 = _2959;\n    }\n    bool _2977;\n    if (!_2968)\n    {\n        _2977 = _2948.y < rect.y;\n    }\n    else\n    {\n        _2977 = _2968;\n    }\n    bool _2986;\n    if (!_2977)\n    {\n        _2986 = _2948.y > rect.w;\n    }\n    else\n    {\n        _2986 = _2977;\n    }\n    bool _2993;\n    if (!_2986)\n    {\n        _2993 = _2948.z > 1.0;\n    }\n    else\n    {\n        _2993 = _2986;\n    }\n    if (_2993)\n    {\n        return false;\n    }\n    float _3002;\n    if (_2595.fa_shadow_bias.x > 0.0)\n    {\n        _3002 = _2595.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3002 = 1.5 * _2595.fa_shadow_info[ci].x;\n    }\n    z = float4(_2948.z - ((_3002 * (1.0 + (0.5 * _2918))) / _2899), _2595.fa_shadow_info[ci].x, _2899, ((_2595.fa_shadow_info[ci].x * fast::min(_2918, 3.0)) * 0.5) / _2899);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2642 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2646;\n    if (conv.x < 0.5)\n    {\n        _2646 = _2642;\n    }\n    else\n    {\n        _2646 = (conv.y * conv.z) / (conv.z - (_2642 * (conv.z - conv.y)));\n    }\n    return _2646;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _898, thread float4& gl_FragCoord)\n{\n    float _2544;\n    if (gl_FragCoord.x >= _898.fa_stereo_px.x)\n    {\n        _2544 = _898.fa_stereo_px.x;\n    }\n    else\n    {\n        _2544 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2544, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _898, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2595, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2692 = fa_shadow_noise(_898, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2698 = float2(cos(_2692), sin(_2692));\n    float2 dir = _2698;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2707;\n        if (k < 0.0)\n        {\n            _2707 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2707 = k;\n        }\n        float _2730 = fast::clamp((_2707 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2748 = sqrt((float(i) + 0.5) * 0.0625) * _2730;\n            float2 param_3 = uv + (dir * (_2595.fa_shadow_bias.zw * _2748));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2762 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2762 < (zr - (_2748 * plane)))\n            {\n                sum += _2762;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2790 = sum / cnt;\n        float _2800;\n        if (k < 0.0)\n        {\n            _2800 = (-k) / fast::max(_2790, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2800 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2790, 0.0) * unit) * _2800) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2698;\n    }\n    float lit = 0.0;\n    int _2834 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2834; i_1++)\n    {\n        float _2853 = sqrt((float(i_1) + 0.5) / float(_2834)) * radius;\n        float2 param_7 = uv + (dir * (_2595.fa_shadow_bias.zw * _2853));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2853 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2834);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2595, texture2d<float> fa_shadow_tex)\n{\n    if (_898.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4355 = int(_2595.fa_shadow_cfg.x + 0.5);\n    if (_4355 < 1)\n    {\n        return 1.0;\n    }\n    bool _4364 = _2595.fa_shadow_lcfg.y > 0.5;\n    float _4374 = dot(world - _2595.fa_shadow_eye.xyz, _2595.fa_shadow_fwd.xyz);\n    float _4377;\n    if (_4364)\n    {\n        _4377 = _2595.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4355 - 1;\n        _4377 = fa_shadow_split_at(param, _2595);\n    }\n    if (_4374 > _4377)\n    {\n        return 1.0;\n    }\n    int _4399 = int(_2595.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4364)\n    {\n        int _4416 = int(_2595.fa_vsm_sel.w + 0.5);\n        float _4431 = log2(fast::max(((_2595.fa_vsm_sel.x * _4374) + _2595.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2595.fa_vsm_sel.z;\n        int _4436 = clamp(int(floor(_4431)), 0, _4416);\n        own = _4436;\n        if (((_2595.fa_shadow_cfg.y > 0.0) && (_4431 > 0.0)) && (_4436 < _4416))\n        {\n            t = fast::clamp((fract(_4431) - (1.0 - _2595.fa_shadow_cfg.y)) / _2595.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4461 = (_4399 == 2) && (own < _4416);\n        wide = _4461;\n        int _4463;\n        if (_4461)\n        {\n            _4463 = min((own + 2), _4416);\n        }\n        else\n        {\n            _4463 = own;\n        }\n        m = _4463;\n        end = _4416 + 1;\n        tries = _4416 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4479 = _4355 > 1;\n        bool _4486;\n        if (_4479)\n        {\n            _4486 = _4374 > _2595.fa_shadow_split.x;\n        }\n        else\n        {\n            _4486 = _4479;\n        }\n        if (_4486)\n        {\n            m = 1;\n        }\n        bool _4490 = _4355 > 2;\n        bool _4497;\n        if (_4490)\n        {\n            _4497 = _4374 > _2595.fa_shadow_split.y;\n        }\n        else\n        {\n            _4497 = _4490;\n        }\n        if (_4497)\n        {\n            m = 2;\n        }\n        bool _4501 = _4355 > 3;\n        bool _4508;\n        if (_4501)\n        {\n            _4508 = _4374 > _2595.fa_shadow_split.z;\n        }\n        else\n        {\n            _4508 = _4501;\n        }\n        if (_4508)\n        {\n            m = 3;\n        }\n        int _4512 = min(_4355, 4);\n        end = _4512;\n        tries = _4512;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4364)\n    {\n        pa = float4(dot(world, _2595.fa_vsm_ax.xyz), dot(world, _2595.fa_vsm_ay.xyz), dot(n, _2595.fa_vsm_ax.xyz), dot(n, _2595.fa_vsm_ay.xyz));\n        float _4548 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4554 = sqrt(1.0 - (_4548 * _4548));\n        pb = float4(dot(world, _2595.fa_vsm_az.xyz), dot(n, _2595.fa_vsm_az.xyz), _4554, fast::min(_4554 / fast::max(_4548, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4647;\n    int _4718;\n    float _4746;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4364)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4601 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2595);\n            float _4603 = _4601.w;\n            bool _4604 = _4603 >= 0.0;\n            has = _4604;\n            none = (_4603 > (-1.5)) && (!_4604);\n            if (_4604)\n            {\n                float4 param_3 = _4601;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4624 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2595);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4624;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4640 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2595);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4640;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4647 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4647 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4399;\n            float param_25 = _2595.fa_shadow_cfg.w;\n            float param_26 = _4647;\n            float _4689 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _898, fa_shadow_smp, gl_FragCoord, _2595, fa_shadow_tex);\n            v = _4689;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4718 = end;\n            }\n            else\n            {\n                _4718 = m + 1;\n            }\n            m = _4718;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4364)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2595.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4746 = fa_shadow_split_at(param_27, _2595);\n                }\n                else\n                {\n                    _4746 = _2595.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4765 = _2595.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2595) - _4746, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4374 - (fa_shadow_split_at(param_29, _2595) - _4765)) / _4765, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4364)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4364)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4814 = fast::max(_2595.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2595.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4374 - (_2595.fa_shadow_split.x - _4814)) / _4814, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4835;\n        if ((found + 1) < _4355)\n        {\n            _4835 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4835 = 1.0;\n        }\n        s = mix(s, _4835, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2595, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _5007 = _898.fa_ct_b.y > 0.5;\n    bool _5013;\n    if (_5007)\n    {\n        _5013 = _898.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5013 = _5007;\n    }\n    if (_5013)\n    {\n        float _5027 = dot(_898.fa_ct_fwd.xyz, fa_world_pos) + _898.fa_ct_fwd.w;\n        float4 _5035 = float4(fa_world_pos, 1.0);\n        float _5041 = dot(_898.fa_ct_vpw, _5035);\n        if (_5041 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5060 = float2(dot(_898.fa_ct_vpx, _5035), dot(_898.fa_ct_vpy, _5035)) / float2(_5041);\n            float _5065 = (_5060.x * 0.5) + 0.5;\n            float _5069;\n            if (_898.fa_ct_a.y > 0.5)\n            {\n                _5069 = (_5060.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5069 = 0.5 - (_5060.y * 0.5);\n            }\n            bool _5085 = _5065 >= 0.0;\n            bool _5091;\n            if (_5085)\n            {\n                _5091 = _5065 < 1.0;\n            }\n            else\n            {\n                _5091 = _5085;\n            }\n            bool _5097;\n            if (_5091)\n            {\n                _5097 = _5069 >= 0.0;\n            }\n            else\n            {\n                _5097 = _5091;\n            }\n            bool _5103;\n            if (_5097)\n            {\n                _5103 = _5069 < 1.0;\n            }\n            else\n            {\n                _5103 = _5097;\n            }\n            if (_5103)\n            {\n                float4 _5128 = fa_screen_tex.read(uint2(clamp(int2(float2(_5065, _5069) * _898.fa_ct_a.zw), int2(0), int2(_898.fa_ct_a.zw) - int2(1))), 0);\n                bool _5131 = _5128.w > 0.5;\n                bool _5147;\n                if (_5131)\n                {\n                    _5147 = abs(_5027 - _5128.x) <= (((0.00200000009499490261077880859375 * _5027) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5147 = _5131;\n                }\n                if (_5147)\n                {\n                    rt_hit = true;\n                    rt_vis = _5128.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5154 = !rt_hit;\n    bool _5161;\n    if (!_5154)\n    {\n        _5161 = _898.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5161 = _5154;\n    }\n    if (_5161)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5170 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _898, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2595, fa_shadow_tex);\n        sun = _5170;\n    }\n    if (rt_hit)\n    {\n        float _5177;\n        if (_898.fa_ct_b.z > 0.5)\n        {\n            _5177 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5177 = rt_vis;\n        }\n        return _5177;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5200 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5203 = _5200.w > 0.5;\n    bool _5213;\n    if (_5203)\n    {\n        _5213 = abs(d - _5200.x) <= tol;\n    }\n    else\n    {\n        _5213 = _5203;\n    }\n    if (_5213)\n    {\n        best = fast::min(best, mod(floor(_5200.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2595)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3430 = int(face.y + 0.5);\n    int _3441 = 32 >> _3430;\n    int _3444 = 32 >> ((want < _3430) ? _3430 : want);\n    int n = _3444;\n    float2 _3456 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3468 = int2(fast::clamp(floor(_3456 * float(_3444)), float2(0.0), float2(float(_3444 - 1))));\n    int2 page = _3468;\n    int _3486 = (((((_3441 * _3441) - (_3444 * _3444)) * 4) / 3) + (_3468.y * _3444)) + _3468.x;\n    int param = int(face.x + 0.5) + (_3486 >> 2);\n    float4 _3496 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3499 = _3486 & 3;\n    float _3503;\n    if (_3499 == 0)\n    {\n        _3503 = _3496.x;\n    }\n    else\n    {\n        float _3511;\n        if (_3499 == 1)\n        {\n            _3511 = _3496.y;\n        }\n        else\n        {\n            float _3519;\n            if (_3499 == 2)\n            {\n                _3519 = _3496.z;\n            }\n            else\n            {\n                _3519 = _3496.w;\n            }\n            _3511 = _3519;\n        }\n        _3503 = _3511;\n    }\n    if (_3503 < 0.5)\n    {\n        return -1;\n    }\n    int _3538 = int(_3503 + 0.5);\n    int _3542 = (_3538 >> 14) & 15;\n    int _3544 = 32 >> _3542;\n    n = _3544;\n    float _3547 = float(_3544);\n    page = int2(fast::clamp(floor(_3456 * _3547), float2(0.0), float2(float(_3544 - 1))));\n    int _3559 = (_3538 & 16383) - 1;\n    int _3564 = int(_2595.fa_vsm_az.w + 0.5);\n    float _3575 = ((2.0 * face.z) * q.z) / (_3547 * 128.0);\n    float _3580;\n    if (biases.y > 0.0)\n    {\n        _3580 = biases.y;\n    }\n    else\n    {\n        _3580 = 1.5 * _3575;\n    }\n    float3 _3594 = q + (dq * _3580);\n    float _3602 = _3594.z;\n    int _3622 = _3559 / _3564;\n    float2 _3632 = float2(float(_3559 - (_3622 * _3564)), float(_3622)) * 136.0;\n    uv = ((_3632 + float2(4.0)) + fast::clamp(((((_3594.xy / float2((2.0 * face.z) * fast::max(_3602, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2595.fa_vsm_atlas.xy;\n    rect = float4((_3632 + float2(0.5)) / _2595.fa_vsm_atlas.xy, (_3632 + float2(135.5)) / _2595.fa_vsm_atlas.xy);\n    float _3662;\n    if (biases.x > 0.0)\n    {\n        _3662 = biases.x;\n    }\n    else\n    {\n        _3662 = 1.5 * _3575;\n    }\n    z = float4(_3602 - (_3662 * (1.0 + (0.5 * biases.z))), _3575, (_3575 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3538 >> 18);\n    return _3542;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2595, texture2d<float> fa_shadow_tex)\n{\n    bool _3696 = _898.fa_pbr.z < 0.5;\n    bool _3703;\n    if (!_3696)\n    {\n        _3703 = _2595.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3703 = _3696;\n    }\n    if (_3703)\n    {\n        return 1.0;\n    }\n    int param = (int(_2595.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3716 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3717 = _3716.x;\n    if (_3717 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3726 = int(_3717 + 0.5);\n    int param_1 = _3726;\n    float4 _3730 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3726 + 1;\n    float4 _3735 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3738 = _3730.y;\n    if (_3738 > 0.0)\n    {\n        float _3755 = 1.0 - smoothstep(0.75 * _3738, _3738, length(world - _2595.fa_shadow_eye.xyz));\n        fade = _3755;\n        if (_3755 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3763 = _3730.x;\n    bool _3764 = _3763 > 2.5;\n    int face = 0;\n    bool _3768 = _3763 > 3.5;\n    bool _3780;\n    if (!_3768)\n    {\n        bool _3773 = !_3764;\n        bool _3779;\n        if (_3773)\n        {\n            _3779 = _3763 > 1.5;\n        }\n        else\n        {\n            _3779 = _3773;\n        }\n        _3780 = _3779;\n    }\n    else\n    {\n        _3780 = _3768;\n    }\n    if (_3780)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3794 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3800 = sqrt(1.0 - (_3794 * _3794));\n    int _3805 = int(_3730.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3764)\n    {\n        int param_4 = _3726 + 2;\n        float4 _3824 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3726 + 3) + face;\n        float4 _3831 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3831.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3842 = world - lpos;\n        float3 axis;\n        if (_3768)\n        {\n            int param_6 = face;\n            float3 param_7 = _3842;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3800;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3726 + 4;\n            float3 _3872 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3726 + 5;\n            float3 _3878 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3726 + 6;\n            float3 _3884 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3842, _3872), dot(_3842, _3878), dot(_3842, _3884));\n            float3 _3904 = float3(dot(n, _3872), dot(n, _3878), dot(n, _3884));\n            axis = _3904;\n            dq = _3904 * _3800;\n        }\n        planes = _3824.xy;\n        bool _3914 = q.z < _3824.x;\n        bool _3923;\n        if (!_3914)\n        {\n            _3923 = q.z > planes.y;\n        }\n        else\n        {\n            _3923 = _3914;\n        }\n        bool _3936;\n        if (!_3923)\n        {\n            _3936 = abs(q.x) > (_3824.w * q.z);\n        }\n        else\n        {\n            _3936 = _3923;\n        }\n        bool _3949;\n        if (!_3936)\n        {\n            _3949 = abs(q.y) > (_3824.w * q.z);\n        }\n        else\n        {\n            _3949 = _3936;\n        }\n        if (_3949)\n        {\n            return 1.0;\n        }\n        float _3956 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3735.xy, fast::min(sqrt(1.0 - (_3956 * _3956)) / fast::max(abs(dot(n, _3842)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3831.xy, _3824.w, 0.0);\n        int _4029 = clamp(int(floor(log2(fast::max(fast::max((_2595.fa_vsm_sel.x * dot(world - _2595.fa_shadow_eye.xyz, _2595.fa_shadow_fwd.xyz)) + _2595.fa_vsm_sel.y, 0.0) / fast::max(_3824.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3735.z)), int(_3831.z + 0.5), 5);\n        own = _4029;\n        bool _4034 = (_3805 == 2) && (_4029 < 5);\n        wide = _4034;\n        tries = _4034 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4043 = (_3726 + 2) + (face * 6);\n        int param_15 = _4043;\n        int param_16 = _4043 + 1;\n        int param_17 = _4043 + 3;\n        float4 _4057 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4043 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4043 + 5;\n        float4 _4066 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4078 = _4066.x * fast::max(dot(_4057, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4095 = fast::clamp(dot(n, _4057.xyz), -1.0, 1.0);\n        float _4114 = fast::min(sqrt(1.0 - (_4095 * _4095)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4057, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4117 = _3735.y;\n        float _4119;\n        if (_4117 > 0.0)\n        {\n            _4119 = _4117;\n        }\n        else\n        {\n            _4119 = 1.5 * _4078;\n        }\n        float4 _4139 = float4(world + (n * (_4119 * _3800)), 1.0);\n        float _4143 = dot(_4057, _4139);\n        if (_4143 < _4066.y)\n        {\n            return 1.0;\n        }\n        float2 _4160 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4139), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4139)) / float2(_4143);\n        uv = _4160;\n        bool _4165 = _4160.x < rect.x;\n        bool _4174;\n        if (!_4165)\n        {\n            _4174 = uv.x > rect.z;\n        }\n        else\n        {\n            _4174 = _4165;\n        }\n        bool _4183;\n        if (!_4174)\n        {\n            _4183 = uv.y < rect.y;\n        }\n        else\n        {\n            _4183 = _4174;\n        }\n        bool _4192;\n        if (!_4183)\n        {\n            _4192 = uv.y > rect.w;\n        }\n        else\n        {\n            _4192 = _4183;\n        }\n        if (_4192)\n        {\n            return 1.0;\n        }\n        float _4198 = _3735.x;\n        float _4200;\n        if (_4198 > 0.0)\n        {\n            _4200 = _4198;\n        }\n        else\n        {\n            _4200 = 1.5 * _4078;\n        }\n        z = float4(_4143 - (_4200 * (1.0 + (0.5 * _4114))), _4078, (_4078 * fast::min(_4114, 3.0)) * 0.5, 0.0);\n        planes = _4066.yz;\n    }\n    float s = -1.0;\n    int _4240;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4272;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3764)\n        {\n            if (wide)\n            {\n                _4240 = min((own + 2), 5);\n            }\n            else\n            {\n                _4240 = own;\n            }\n            int param_20 = _4240;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4261 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2595);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4261;\n            if (_4261 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4272 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4272 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3805;\n        float param_37 = _3730.w;\n        float param_38 = _4272;\n        float _4315 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _898, fa_shadow_smp, gl_FragCoord, _2595, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4315 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4315;\n        if (_3764)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4335;\n    if (s < 0.0)\n    {\n        _4335 = 1.0;\n    }\n    else\n    {\n        _4335 = mix(1.0, s, fade);\n    }\n    return _4335;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2595, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5233 = _898.fa_ct_b.w > 0.5;\n    bool _5239;\n    if (_5233)\n    {\n        _5239 = _898.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5239 = _5233;\n    }\n    bool _5245;\n    if (_5239)\n    {\n        _5245 = _2595.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5245 = _5239;\n    }\n    if (_5245)\n    {\n        int param = (int(_2595.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5257 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5258 = _5257.z;\n        if (_5258 > 0.5)\n        {\n            traced = true;\n            float _5271 = dot(_898.fa_ct_fwd.xyz, world) + _898.fa_ct_fwd.w;\n            float _5277 = ((0.00200000009499490261077880859375 * _5271) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5283 = float4(world, 1.0);\n            float _5288 = dot(_898.fa_ct_vpw, _5283);\n            if (_5288 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5305 = float2(dot(_898.fa_ct_vpx, _5283), dot(_898.fa_ct_vpy, _5283)) / float2(_5288);\n                float _5310 = (_5305.x * 0.5) + 0.5;\n                float _5314;\n                if (_898.fa_ct_a.y > 0.5)\n                {\n                    _5314 = (_5305.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5314 = 0.5 - (_5305.y * 0.5);\n                }\n                bool _5330 = _5310 >= 0.0;\n                bool _5336;\n                if (_5330)\n                {\n                    _5336 = _5310 < 1.0;\n                }\n                else\n                {\n                    _5336 = _5330;\n                }\n                bool _5342;\n                if (_5336)\n                {\n                    _5342 = _5314 >= 0.0;\n                }\n                else\n                {\n                    _5342 = _5336;\n                }\n                bool _5348;\n                if (_5342)\n                {\n                    _5348 = _5314 < 1.0;\n                }\n                else\n                {\n                    _5348 = _5342;\n                }\n                if (_5348)\n                {\n                    int2 _5355 = int2(_898.fa_ct_a.zw);\n                    int2 _5366 = clamp(int2(float2(_5310, _5314) * _898.fa_ct_a.zw), int2(0), _5355 - int2(1));\n                    float _5370;\n                    if (_5258 < 1.5)\n                    {\n                        _5370 = 1.0;\n                    }\n                    else\n                    {\n                        _5370 = (_5258 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5385 = fa_screen_tex.read(uint2(_5366), 0);\n                    bool _5388 = _5385.w > 0.5;\n                    bool _5398;\n                    if (_5388)\n                    {\n                        _5398 = abs(_5271 - _5385.x) <= _5277;\n                    }\n                    else\n                    {\n                        _5398 = _5388;\n                    }\n                    if (_5398)\n                    {\n                        best = mod(floor(_5385.z / _5370), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5366 + int2(-1);\n                        int2 param_2 = _5355;\n                        float param_3 = _5271;\n                        float param_4 = _5277;\n                        float param_5 = _5370;\n                        float param_6 = best;\n                        float _5423 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5423;\n                        int2 param_7 = _5366 + int2(0, -1);\n                        int2 param_8 = _5355;\n                        float param_9 = _5271;\n                        float param_10 = _5277;\n                        float param_11 = _5370;\n                        float param_12 = _5423;\n                        float _5438 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5438;\n                        int2 param_13 = _5366 + int2(1, -1);\n                        int2 param_14 = _5355;\n                        float param_15 = _5271;\n                        float param_16 = _5277;\n                        float param_17 = _5370;\n                        float param_18 = _5438;\n                        float _5453 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5453;\n                        int2 param_19 = _5366 + int2(-1, 0);\n                        int2 param_20 = _5355;\n                        float param_21 = _5271;\n                        float param_22 = _5277;\n                        float param_23 = _5370;\n                        float param_24 = _5453;\n                        float _5468 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5468;\n                        int2 param_25 = _5366 + int2(1, 0);\n                        int2 param_26 = _5355;\n                        float param_27 = _5271;\n                        float param_28 = _5277;\n                        float param_29 = _5370;\n                        float param_30 = _5468;\n                        float _5483 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5483;\n                        int2 param_31 = _5366 + int2(-1, 1);\n                        int2 param_32 = _5355;\n                        float param_33 = _5271;\n                        float param_34 = _5277;\n                        float param_35 = _5370;\n                        float param_36 = _5483;\n                        float _5498 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5498;\n                        int2 param_37 = _5366 + int2(0, 1);\n                        int2 param_38 = _5355;\n                        float param_39 = _5271;\n                        float param_40 = _5277;\n                        float param_41 = _5370;\n                        float param_42 = _5498;\n                        float _5513 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5513;\n                        int2 param_43 = _5366 + int2(1);\n                        int2 param_44 = _5355;\n                        float param_45 = _5271;\n                        float param_46 = _5277;\n                        float param_47 = _5370;\n                        float param_48 = _5513;\n                        float _5528 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5528;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5531 = !traced;\n    bool _5538;\n    if (!_5531)\n    {\n        _5538 = _898.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5538 = _5531;\n    }\n    if (_5538)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5551 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _898, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2595, fa_shadow_tex);\n        m = _5551;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2595, texture2d<float> fa_screen_tex)\n{\n    bool _7683 = _898.fa_ct_a.x < 0.5;\n    bool _7690;\n    if (!_7683)\n    {\n        _7690 = _2595.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7690 = _7683;\n    }\n    if (_7690)\n    {\n        return 1.0;\n    }\n    int param = (int(_2595.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7703 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7704 = _7703.y;\n    float len = _7704;\n    if (_7704 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7714 = _898.fa_stereo_px.x > 0.0;\n    bool _7722;\n    if (_7714)\n    {\n        _7722 = gl_FragCoord.x >= _898.fa_stereo_px.x;\n    }\n    else\n    {\n        _7722 = _7714;\n    }\n    float4 _7723;\n    if (_7722)\n    {\n        _7723 = _898.fa_camera_pos_r;\n    }\n    else\n    {\n        _7723 = _898.fa_camera_pos;\n    }\n    float _7734 = length(world - _7723.xyz);\n    float _7743 = 1.0 - smoothstep(0.5 * _898.fa_ct_b.x, _898.fa_ct_b.x, _7734);\n    if (_7743 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7749 = len;\n    float _7752 = fast::min(_7749, 0.89999997615814208984375 * dist);\n    len = _7752;\n    float _7757 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7734);\n    float _7762 = _7757 + (0.5 * _7752);\n    float3 _7768 = world + (gn * _7757);\n    float _7770 = fa_shadow_noise(_898, gl_FragCoord);\n    float occ = 0.0;\n    float _7831;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7785 = (float(k) + _7770) * 0.083333335816860198974609375;\n        float3 _7793 = _7768 + (l * (_7785 * len));\n        float4 _7799 = float4(_7793, 1.0);\n        float _7804 = dot(_898.fa_ct_vpw, _7799);\n        if (_7804 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7822 = float2(dot(_898.fa_ct_vpx, _7799), dot(_898.fa_ct_vpy, _7799)) / float2(_7804);\n        float _7826 = _7822.x * 0.5;\n        float _7827 = _7826 + 0.5;\n        if (_898.fa_ct_a.y > 0.5)\n        {\n            _7831 = (_7822.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7831 = 0.5 - (_7822.y * 0.5);\n        }\n        bool _7847 = _7827 < 0.0;\n        bool _7854;\n        if (!_7847)\n        {\n            _7854 = _7827 >= 1.0;\n        }\n        else\n        {\n            _7854 = _7847;\n        }\n        bool _7861;\n        if (!_7854)\n        {\n            _7861 = _7831 < 0.0;\n        }\n        else\n        {\n            _7861 = _7854;\n        }\n        bool _7868;\n        if (!_7861)\n        {\n            _7868 = _7831 >= 1.0;\n        }\n        else\n        {\n            _7868 = _7861;\n        }\n        if (_7868)\n        {\n            break;\n        }\n        float4 _7892 = fa_screen_tex.read(uint2(clamp(int2(float2(_7827, _7831) * _898.fa_ct_a.zw), int2(0), int2(_898.fa_ct_a.zw) - int2(1))), 0);\n        if (_7892.w < 0.5)\n        {\n            continue;\n        }\n        float _7910 = (dot(_898.fa_ct_fwd.xyz, _7793) + _898.fa_ct_fwd.w) - _7892.x;\n        if ((_7910 > _7757) && (_7910 < _7762))\n        {\n            occ = fast::max(occ, (1.0 - (_7785 * _7785)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7827, 0.5 - _7826), fast::min(_7831, 1.0 - _7831))));\n        }\n    }\n    return 1.0 - (occ * _7743);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2595, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8571 = fa_baked_keep(param, fa_pv_cover, _898, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8571 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _898, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8597 = fa_light_sample_n(param_2, param_3, param_4, _898, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _14454 = _8597.color;\n    float _14455 = _8597.attenuation;\n    float _14456 = _8597.shadow;\n    bool _8601 = shadow_always || fa_light_is_area;\n    bool _8608;\n    if (!_8601)\n    {\n        _8608 = _2595.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8608 = _8601;\n    }\n    bool _8617;\n    if (!_8608)\n    {\n        _8617 = dot(seen, _8597.direction) > 0.0;\n    }\n    else\n    {\n        _8617 = _8608;\n    }\n    bool _8626;\n    if (!_8617)\n    {\n        _8626 = dot(coat, _8597.direction) > 0.0;\n    }\n    else\n    {\n        _8626 = _8617;\n    }\n    bool _8633;\n    if (_8626)\n    {\n        _8633 = _8597.type == 0;\n    }\n    else\n    {\n        _8633 = _8626;\n    }\n    if (_8633 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8597.direction;\n        float _8644 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _898, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2595, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _14456 = _8644;\n        _14454 *= _8644;\n    }\n    else\n    {\n        bool _8659;\n        if (_8626)\n        {\n            _8659 = _8597.type != 0;\n        }\n        else\n        {\n            _8659 = _8626;\n        }\n        bool _8665;\n        if (_8659)\n        {\n            _8665 = _14455 > 0.0;\n        }\n        else\n        {\n            _8665 = _8659;\n        }\n        if (_8665)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _898);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8597.direction;\n            float _8684 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _898, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2595, fa_shadow_tex, fa_screen_tex);\n            _14456 = _8684;\n            _14454 *= _8684;\n        }\n    }\n    bool _8698;\n    if (_8626)\n    {\n        _8698 = _898.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8698 = _8626;\n    }\n    bool _8704;\n    if (_8698)\n    {\n        _8704 = _14455 > 0.0;\n    }\n    else\n    {\n        _8704 = _8698;\n    }\n    if (_8704)\n    {\n        float _8711;\n        if (_8597.type == 0)\n        {\n            _8711 = 1000000000.0;\n        }\n        else\n        {\n            _8711 = _8597._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8597.direction;\n        float param_18 = _8711;\n        float _8729 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _898, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2595, fa_screen_tex);\n        _14456 *= _8729;\n        _14454 *= _8729;\n    }\n    float _8742 = _14455;\n    float _8743 = _8742 * _8571;\n    _14455 = _8743;\n    float3 _8747 = _14454;\n    float3 _8748 = _8747 * _8571;\n    _14454 = _8748;\n    return LightSample{ _8597.direction, _8748, _8743, _14456, _8597._distance, _8597.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8819 = v - (n * dot(v, n));\n    float3 t = _8819;\n    float _8823 = dot(_8819, _8819);\n    float l2 = _8823;\n    if (_8823 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8833;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8833 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8833 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8833;\n        l2 = dot(_8833, _8833);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9220;\n    if ((j == 0) || (j == 7))\n    {\n        _9220 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9230;\n        if ((j == 3) || (j == 4))\n        {\n            _9230 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9230 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9220 = _9230;\n    }\n    float _9251;\n    if ((j == 1) || (j == 2))\n    {\n        _9251 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9260;\n        if ((j == 5) || (j == 6))\n        {\n            _9260 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9260 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9251 = _9260;\n    }\n    return (pc + (ex * _9220)) + (ey * _9251);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8868 = dot(a, a);\n    float _8872 = dot(b, b);\n    if ((_8868 < 1.0000000195414813782625560981111e-24) || (_8872 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8886 = a * rsqrt(_8868);\n    float3 _8891 = b * rsqrt(_8872);\n    float _8895 = dot(_8886, _8891);\n    float _8898 = abs(_8895);\n    float g = (((((((((((0.0416471660137176513671875 * _8898) - 0.1924748718738555908203125) * _8898) + 0.4179156124591827392578125) * _8898) - 0.616057217121124267578125) * _8898) + 0.777722418308258056640625) * _8898) - 0.999542415142059326171875) * _8898) + 1.570791721343994140625;\n    if (_8895 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8895 * _8895), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8886, _8891) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8955 = a.z > 0.0;\n    bool _8959 = b.z > 0.0;\n    if (_8955 && _8959)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8955 != _8959)\n        {\n            float3 _8994 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8994.z = 0.0;\n            if (_8955)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8994;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8994;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _8994;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8994;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9043 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9069 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9095 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9121 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9043;\n    float3 param_1 = _9069;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9069;\n    float3 param_7 = _9095;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9095;\n    float3 param_13 = _9121;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9121;\n    float3 param_19 = _9043;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9289 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9307;\n    for (int k = 0; k < (2 * _9289); k++)\n    {\n        bool _9304 = k >= _9289;\n        if (_9304)\n        {\n            _9307 = k - _9289;\n        }\n        else\n        {\n            _9307 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9289 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9353 = 2 * _9307;\n            int param_4 = _9353 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9353 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9353 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9304));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9401 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9304)\n        {\n            float2 _14778 = sum;\n            _14778.y = _14778.y + _9401;\n            sum = _14778;\n        }\n        else\n        {\n            float2 _14781 = sum;\n            _14781.x = _14781.x + _9401;\n            sum = _14781;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9425 = fa_light_base(param, _898);\n    int param_1 = _9425;\n    int param_2 = _9425 + 1;\n    int param_3 = _9425 + 2;\n    int param_4 = _9425 + 4;\n    float4 _9447 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9425 + 5;\n    float4 _9452 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9425 + 6;\n    float4 _9457 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9458 = _9457.w;\n    float3 _9463 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9465 = _9458 < 1.5;\n    bool _9472;\n    if (_9465)\n    {\n        _9472 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9463) >= 0.0;\n    }\n    else\n    {\n        _9472 = _9465;\n    }\n    if (_9472)\n    {\n        return float3(0.0);\n    }\n    bool _9481 = (_9458 > 0.5) && _9465;\n    float _9485 = _9481 ? 1.0539000034332275390625 : 1.0;\n    float3 _9488 = _9447.xyz;\n    float _9490 = _9447.w;\n    float3 _9496 = _9452.xyz;\n    float _9498 = _9452.w;\n    float3 up = _9496 * (_9498 * _9485);\n    float _9504;\n    if (_9481)\n    {\n        _9504 = (3.1415927410125732421875 * _9490) * _9490;\n    }\n    else\n    {\n        _9504 = (4.0 * _9490) * _9498;\n    }\n    if (_9458 > 1.5)\n    {\n        float3 _9530 = cross(_9488, -_9463);\n        float3 perp = _9530;\n        float _9534 = dot(_9530, _9530);\n        float3 _9537;\n        if (_9534 > 1.0000000133514319600180897396058e-10)\n        {\n            _9537 = perp * rsqrt(_9534);\n        }\n        else\n        {\n            _9537 = _9496;\n        }\n        perp = _9537;\n        up = _9537 * _9498;\n    }\n    float _9558 = fast::max(_9504, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9568 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9568;\n    float3 param_10 = n;\n    float3 param_11 = _9463;\n    float3 param_12 = _9568;\n    float3 param_13 = n;\n    float3 param_14 = _9488 * (_9490 * _9485);\n    float3 param_15 = _9568;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9599 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9599;\n    float2 param_21 = _9599 + float2(64.0, 0.0);\n    float4 _9609 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9458;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9621 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9621.x) + (((f0 * _9609.x) + ((float3(f90) - f0) * _9609.y)) * _9621.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9463, _9463)) + _9558) / _9558) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _898) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7294 = 1.0 / alpha;\n    return ((2.0 + _7294) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7294)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7329 = fast::max(dot(L.nc, l), 0.0);\n    float _7335 = fast::max(dot(L.nc, h), 0.0);\n    float _7344 = ((_7335 * _7335) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7344) * _7344)) * (0.5 / fast::max(mix((2.0 * _7329) * L.coat_ndv, _7329 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7329)) * _7329;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _898, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9658;\n    if (bool(L.sheen_on))\n    {\n        _9658 = L.sheen_scale;\n    }\n    else\n    {\n        _9658 = 1.0;\n    }\n    float3 result = base * (L.keep * _9658);\n    float3 _9671 = fast::normalize(l + v);\n    int param = li;\n    float3 _9682 = fa_light_rgb(param, _898, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9691 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9671), 0.0);\n        float param_3 = _9691;\n        float param_4 = ndv;\n        result += ((L.sheen * _9682) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9691)) * _9691) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9671;\n        float param_8 = fast::max(dot(v, _9671), 0.0);\n        result += (_9682 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7197 = tdh / at;\n    float _7201 = bdh / ab;\n    float _7213 = ((_7197 * _7197) + (_7201 * _7201)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7213) * _7213);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7397 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7401 = fast::max(_7397 * 0.25, 1.0);\n    float _7423 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7427 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7423) * powr(sqrt(fast::max(1.0 - (_7423 * _7423), 0.0)), _7397)) * (_7397 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7427) * powr(sqrt(fast::max(1.0 - (_7427 * _7427), 0.0)), _7401)) * (_7401 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7474 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7487 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7553 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7553) * _7553);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7487 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7474);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7487;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7487 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7474, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7474));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6461 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6464 = _6461.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6464 * _6464, exp2((-9.27999973297119140625) * ndv)) * _6464) + _6461.y)) + _6461.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5896 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5903 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5910 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5916 = dot(bx.xyz, d);\n    float _5920 = dot(by.xyz, d);\n    float _5924 = dot(bz.xyz, d);\n    float _5930;\n    if (_5916 > 9.9999999747524270787835121154785e-07)\n    {\n        _5930 = (1.0 - _5896) / _5916;\n    }\n    else\n    {\n        float _5944;\n        if (_5916 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5944 = ((-1.0) - _5896) / _5916;\n        }\n        else\n        {\n            _5944 = 1000000015047466219876688855040.0;\n        }\n        _5930 = _5944;\n    }\n    float tx = _5930;\n    float _5961;\n    if (_5920 > 9.9999999747524270787835121154785e-07)\n    {\n        _5961 = (1.0 - _5903) / _5920;\n    }\n    else\n    {\n        float _5974;\n        if (_5920 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5974 = ((-1.0) - _5903) / _5920;\n        }\n        else\n        {\n            _5974 = 1000000015047466219876688855040.0;\n        }\n        _5961 = _5974;\n    }\n    float ty = _5961;\n    float _5990;\n    if (_5924 > 9.9999999747524270787835121154785e-07)\n    {\n        _5990 = (1.0 - _5910) / _5924;\n    }\n    else\n    {\n        float _6003;\n        if (_5924 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6003 = ((-1.0) - _5910) / _5924;\n        }\n        else\n        {\n            _6003 = 1000000015047466219876688855040.0;\n        }\n        _5990 = _6003;\n    }\n    float _6015 = tx;\n    float _6018 = (_6015 > 0.0) ? _6015 : 1000000015047466219876688855040.0;\n    tx = _6018;\n    float _6019 = ty;\n    float _6022 = (_6019 > 0.0) ? _6019 : 1000000015047466219876688855040.0;\n    ty = _6022;\n    float _6032 = fast::min(_6018, fast::min(_6022, (_5990 > 0.0) ? _5990 : 1000000015047466219876688855040.0));\n    if (_6032 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6048 = (fa_world_pos + (d * _6032)) - posw.xyz;\n    float3 _6053;\n    if (dot(_6048, _6048) > 1.0000000133514319600180897396058e-10)\n    {\n        _6053 = fast::normalize(_6048);\n    }\n    else\n    {\n        _6053 = d;\n    }\n    return _6053;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5729;\n    if (lv == 0)\n    {\n        _5729 = 0.0;\n    }\n    else\n    {\n        _5729 = res + 2.0;\n    }\n    float _5739;\n    if (lv == 0)\n    {\n        _5739 = 0.0;\n    }\n    else\n    {\n        _5739 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5729, _5739)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5785;\n    if (res > 64.5)\n    {\n        _5785 = 5.0;\n    }\n    else\n    {\n        _5785 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5800 = fast::clamp(rough, 0.0, 1.0) * (_5785 - 1.0);\n    int _5807 = int(fast::min(floor(_5800), _5785 - 2.0));\n    float _5812 = _5800 - float(_5807);\n    float3 param = d;\n    float2 _5816 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5807;\n    float2 param_4 = _5816;\n    float3 _5826 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5812 < 0.00200000009499490261077880859375)\n    {\n        return _5826;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5807 + 1;\n    float2 param_8 = _5816;\n    return mix(_5826, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5812));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _898, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6079 = (1.0 - _898.fa_rpa_tile.w) - _898.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6083 = _6079 > 0.0005000000237487256526947021484375;\n    bool _6089;\n    if (_6083)\n    {\n        _6089 = _898.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6089 = _6083;\n    }\n    if (_6089)\n    {\n        float _6095 = rough * rough;\n        float _6124 = 0.60000002384185791015625 * _6095;\n        outc = mix(mix(_898.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_898.fa_env_horizon.xyz, _898.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6095)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6124, 0.0500000007450580596923828125 + _6124, d.y))), ((_898.fa_env_sky.xyz + _898.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6095 * 0.60000002384185791015625)) * _6079;\n    }\n    float4 _6188;\n    float4 _6209;\n    float4 _6223;\n    float4 _6237;\n    float4 _6251;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _898.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6079;\n        bool _6178;\n        if (_6083)\n        {\n            _6178 = _898.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6178 = _6083;\n        }\n        bool run = _6178;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6188 = _898.fa_rpa_tile;\n            }\n            else\n            {\n                _6188 = _898.fa_rpb_tile;\n            }\n            origin = _6188.xy;\n            res = _6188.z;\n            wgt = _6188.w;\n            run = _6188.w > 0.0;\n            if (t == 1)\n            {\n                _6209 = _898.fa_rpa_pos;\n            }\n            else\n            {\n                _6209 = _898.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6223 = _898.fa_rpa_bx;\n            }\n            else\n            {\n                _6223 = _898.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6237 = _898.fa_rpa_by;\n            }\n            else\n            {\n                _6237 = _898.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6251 = _898.fa_rpa_bz;\n            }\n            else\n            {\n                _6251 = _898.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6209;\n                float4 param_2 = _6223;\n                float4 param_3 = _6237;\n                float4 param_4 = _6251;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_898);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _898, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7017 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7017, _7017) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7017), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7045;\n            if (L.aniso >= 0.0)\n            {\n                _7045 = L.b;\n            }\n            else\n            {\n                _7045 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7045, v), _7045), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7076 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7076.x) + (float3(L.f90) * _7076.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7146 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7146.x) + _7146.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _898, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _898, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _12746 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_12746 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _898, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _12746);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _898)\n{\n    return fast::max(floor(_898.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _898)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _898).y;\n    }\n    return float2(_898.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _898, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8013 = fa_xm_size(param, _898);\n    int param_1 = k;\n    float2 _8017 = fa_xm_origin(param_1, _898);\n    float2 _8023 = (uv * _8013) - float2(0.5);\n    float2 _8026 = fract(_8023);\n    float2 _8029 = floor(_8023);\n    float2 param_2 = _8013;\n    float2 param_3 = _8017;\n    float2 param_4 = _8029;\n    float2 param_5 = _8013;\n    float2 param_6 = _8017;\n    float2 param_7 = _8029 + float2(1.0, 0.0);\n    float2 param_8 = _8013;\n    float2 param_9 = _8017;\n    float2 param_10 = _8029 + float2(0.0, 1.0);\n    float2 param_11 = _8013;\n    float2 param_12 = _8017;\n    float2 param_13 = _8029 + float2(1.0);\n    float3 _8071 = float3(_8026.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8071), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8071), float3(_8026.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _898, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8090 = fast::max(_898.fa_tr_b.w - 1.0, 0.0);\n    float _8094 = fast::clamp(lod, 0.0, _8090);\n    int _8098 = int(floor(_8094));\n    int param = _8098;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _898, fa_shadow_smp, fa_screen_tex);\n    float _8108 = float(_8098);\n    float _8109 = _8094 - _8108;\n    bool _8111 = _8109 > 0.001000000047497451305389404296875;\n    bool _8118;\n    if (_8111)\n    {\n        _8118 = _8108 < _8090;\n    }\n    else\n    {\n        _8118 = _8111;\n    }\n    if (_8118)\n    {\n        int param_2 = _8098 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _898, fa_shadow_smp, fa_screen_tex), float3(_8109));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _898, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8144 = fa_env_brdf(param, param_1);\n    float3 _8168 = ((float3(1.0) - fast::clamp((f0 * _8144.x) + (float3(f90) * _8144.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8168;\n    float _8174 = fast::max(s.thickness, 0.0);\n    bool _8179 = _8174 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8179)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8174);\n    }\n    bool _8204 = _898.fa_tr_a.w > 1.5;\n    bool _8210;\n    if (_8204)\n    {\n        _8210 = _898.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8210 = _8204;\n    }\n    bool _8217;\n    if (!_8210)\n    {\n        _8217 = _898.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8217 = _8210;\n    }\n    if (_8217)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8232 = float4(fa_world_pos, 1.0);\n    float _8237 = dot(_898.fa_ct_vpw, _8232);\n    float2 uv0 = float2(0.5);\n    if (_8237 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8255 = float2(dot(_898.fa_ct_vpx, _8232), dot(_898.fa_ct_vpy, _8232)) / float2(_8237);\n        float _8263;\n        if (_898.fa_ct_a.y > 0.5)\n        {\n            _8263 = (_8255.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8263 = 0.5 - (_8255.y * 0.5);\n        }\n        uv0 = float2((_8255.x * 0.5) + 0.5, _8263);\n    }\n    if (_898.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8284 = fa_xm_size(param_2, _898);\n        float2 _8292 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8284);\n        if (fa_screen_tex.read(uint2(int2(_8292)), 0).w > 0.5)\n        {\n            int _8312 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8335 = abs(dx) > _8312;\n                    bool _8343;\n                    if (!_8335)\n                    {\n                        _8343 = abs(dy) > _8312;\n                    }\n                    else\n                    {\n                        _8343 = _8335;\n                    }\n                    if (_8343)\n                    {\n                        continue;\n                    }\n                    float4 _8364 = fa_screen_tex.read(uint2(int2(fast::clamp(_8292 + float2(float(dx), float(dy)), float2(0.0), _8284 - float2(1.0)))), 0);\n                    if (_8364.w > 0.5)\n                    {\n                        acc += _8364.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8168 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8179)\n    {\n        float4 _8412 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8174), 1.0);\n        float _8417 = dot(_898.fa_ct_vpw, _8412);\n        uv = float2(0.5);\n        if (_8417 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8434 = float2(dot(_898.fa_ct_vpx, _8412), dot(_898.fa_ct_vpy, _8412)) / float2(_8417);\n            float _8442;\n            if (_898.fa_ct_a.y > 0.5)\n            {\n                _8442 = (_8434.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8442 = 0.5 - (_8434.y * 0.5);\n            }\n            uv = float2((_8434.x * 0.5) + 0.5, _8442);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_898.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _898, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2595)\n{\n    if (_2595.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2595.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4879 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4882;\n            if (_4879 == 0)\n            {\n                _4882 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4890;\n                if (_4879 == 1)\n                {\n                    _4890 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4898;\n                    if (_4879 == 2)\n                    {\n                        _4898 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4906;\n                        if (_4879 == 3)\n                        {\n                            _4906 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4906 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4879 == 4));\n                        }\n                        _4898 = _4906;\n                    }\n                    _4890 = _4898;\n                }\n                _4882 = _4890;\n            }\n            paint = mix(_4882, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4938 = int(_2595.fa_shadow_cfg.x + 0.5);\n    float _4948 = dot(world - _2595.fa_shadow_eye.xyz, _2595.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4951 = _4938 > 0;\n    bool _4960;\n    if (_4951)\n    {\n        int param = _4938 - 1;\n        _4960 = _4948 <= fa_shadow_split_at(param, _2595);\n    }\n    else\n    {\n        _4960 = _4951;\n    }\n    if (_4960)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4964 = _4938 > 1;\n        bool _4971;\n        if (_4964)\n        {\n            _4971 = _4948 > _2595.fa_shadow_split.x;\n        }\n        else\n        {\n            _4971 = _4964;\n        }\n        if (_4971)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4975 = _4938 > 2;\n        bool _4982;\n        if (_4975)\n        {\n            _4982 = _4948 > _2595.fa_shadow_split.y;\n        }\n        else\n        {\n            _4982 = _4975;\n        }\n        if (_4982)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4986 = _4938 > 3;\n        bool _4993;\n        if (_4986)\n        {\n            _4993 = _4948 > _2595.fa_shadow_split.z;\n        }\n        else\n        {\n            _4993 = _4986;\n        }\n        if (_4993)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _898)\n{\n    if (_898.fa_gi_px.w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _12798 = int(fa_pv_info.x + 0.5);\n    float3 _12802;\n    if (_12798 == 0)\n    {\n        _12802 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _12809;\n        if (_12798 == 1)\n        {\n            _12809 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _12809 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_12798 == 2));\n        }\n        _12802 = _12809;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _12802 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _9829 = int2(frag) & int2(3);\n    int _9832 = _9829.x;\n    int _9835 = _9829.y;\n    int _9836 = _9835 & 1;\n    int _9849 = _9835 >> 1;\n    return (float((4 * ((2 * ((_9832 & 1) ^ _9836)) + _9836)) + ((2 * ((_9832 >> 1) ^ _9849)) + _9849)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _898, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _9872 = _898.fa_retro.z > 0.5;\n    if (_9872)\n    {\n        float3 param = c;\n        float3 _9877 = fa_linear_to_srgb(param);\n        c = _9877;\n    }\n    float _9882 = exp2(_898.fa_retro.x) - 1.0;\n    float _9887;\n    if (_898.fa_retro.y > 0.5)\n    {\n        float _9897;\n        if (gl_FragCoord.x >= _898.fa_stereo_px.x)\n        {\n            _9897 = _898.fa_stereo_px.x;\n        }\n        else\n        {\n            _9897 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9897, 0.0);\n        _9887 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9887 = 0.5;\n    }\n    c = floor((c * _9882) + float3(_9887)) / float3(_9882);\n    if (_9872)\n    {\n        float3 param_2 = c;\n        float3 _9927 = fa_srgb_to_linear(param_2);\n        c = _9927;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _898 [[buffer(1)]], constant fa_shadows& _2595 [[buffer(7)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13975 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13975 = -_13975;\n    }\n    float2 param = in.fa_uv;\n    float2 _13051 = fa_retro_uv(param, _898, gl_FragCoord);\n    bool _13058 = _898.fa_stereo_px.x > 0.0;\n    bool _13066;\n    if (_13058)\n    {\n        _13066 = gl_FragCoord.x >= _898.fa_stereo_px.x;\n    }\n    else\n    {\n        _13066 = _13058;\n    }\n    float4 _13067;\n    if (_13066)\n    {\n        _13067 = _898.fa_camera_pos_r;\n    }\n    else\n    {\n        _13067 = _898.fa_camera_pos;\n    }\n    float3 _13079 = fast::normalize(_13067.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _898, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13975, in.fa_world_tangent, _13051, in.fa_vertex_color, _13079, short(gl_FrontFacing) };\n    Surface _13087 = fa_standard_surface(param_2, _898, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _14006 = _13087.albedo;\n    float _14007 = _13087.alpha;\n    float3 _14008 = _13087.normal;\n    float _14009 = _13087.metallic;\n    float _14010 = _13087.roughness;\n    float _14011 = _13087.occlusion;\n    float3 _14012 = _13087.emission;\n    float _14013 = _13087.clearcoat;\n    float _14014 = _13087.clearcoat_roughness;\n    float3 _14015 = _13087.sheen_color;\n    float _14016 = _13087.sheen_roughness;\n    float _14017 = _13087.anisotropy;\n    float _14018 = _13087.anisotropy_rotation;\n    float _14019 = _13087.specular;\n    float _14020 = _13087.ior;\n    float3 _14021 = _13087.specular_color;\n    float _14022 = _13087.transmission;\n    float _14023 = _13087.thickness;\n    float3 _14024 = _13087.attenuation_color;\n    float _14025 = _13087.attenuation_distance;\n    float _14026 = _13087.hair;\n    float _14027 = _13087.hair_shift;\n    float _14028 = _13087.hair_secondary_shift;\n    float3 _14029 = _13087.hair_secondary_color;\n    float _14030 = _13087.hair_wrap;\n    float2 _14031 = _13087.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13975, in.fa_world_tangent, _13051, in.fa_vertex_color, _13079, short(gl_FrontFacing) };\n    Surface param_4 = _13087;\n    surface(param_3, param_4, points);\n    _14006 = param_4.albedo;\n    _14007 = param_4.alpha;\n    _14008 = param_4.normal;\n    _14009 = param_4.metallic;\n    _14010 = param_4.roughness;\n    _14011 = param_4.occlusion;\n    _14012 = param_4.emission;\n    _14013 = param_4.clearcoat;\n    _14014 = param_4.clearcoat_roughness;\n    _14015 = param_4.sheen_color;\n    _14016 = param_4.sheen_roughness;\n    _14017 = param_4.anisotropy;\n    _14018 = param_4.anisotropy_rotation;\n    _14019 = param_4.specular;\n    _14020 = param_4.ior;\n    _14021 = param_4.specular_color;\n    _14022 = param_4.transmission;\n    _14023 = param_4.thickness;\n    _14024 = param_4.attenuation_color;\n    _14025 = param_4.attenuation_distance;\n    _14026 = param_4.hair;\n    _14027 = param_4.hair_shift;\n    _14028 = param_4.hair_secondary_shift;\n    _14029 = param_4.hair_secondary_color;\n    _14030 = param_4.hair_wrap;\n    _14031 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _13975;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _898, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _14006 = param_7;\n    _14008 = param_8;\n    if (_898.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022, _14023, _14024, _14025, _14026, _14027, _14028, _14029, _14030, _14031 };\n        float3 param_10 = _13975;\n        fa_apply_weather(param_9, param_10, fa_footprint, _898, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _14006 = param_9.albedo;\n        _14007 = param_9.alpha;\n        _14008 = param_9.normal;\n        _14009 = param_9.metallic;\n        _14010 = param_9.roughness;\n        _14011 = param_9.occlusion;\n        _14012 = param_9.emission;\n        _14013 = param_9.clearcoat;\n        _14014 = param_9.clearcoat_roughness;\n        _14015 = param_9.sheen_color;\n        _14016 = param_9.sheen_roughness;\n        _14017 = param_9.anisotropy;\n        _14018 = param_9.anisotropy_rotation;\n        _14019 = param_9.specular;\n        _14020 = param_9.ior;\n        _14021 = param_9.specular_color;\n        _14022 = param_9.transmission;\n        _14023 = param_9.thickness;\n        _14024 = param_9.attenuation_color;\n        _14025 = param_9.attenuation_distance;\n        _14026 = param_9.hair;\n        _14027 = param_9.hair_shift;\n        _14028 = param_9.hair_secondary_shift;\n        _14029 = param_9.hair_secondary_color;\n        _14030 = param_9.hair_wrap;\n        _14031 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_898.fa_emissive.w > 0.5)\n    {\n        result = _14006;\n    }\n    else\n    {\n        float3 _13139 = fast::normalize(_14008);\n        bool _13145 = _898.fa_gi_px.z > 0.5;\n        bool _13151;\n        if (_13145)\n        {\n            _13151 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13151 = _13145;\n        }\n        if (_13151)\n        {\n            float3 param_11 = _13139;\n            float3 param_12 = _13079;\n            fa_pv_apply(param_11, param_12, fa_pv_light, fa_pv_cover, fa_pv_info, _898, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _13162 = fast::clamp(_14009, 0.0, 1.0);\n        float _13166 = fast::clamp(_14010, 0.0500000007450580596923828125, 1.0);\n        float _13170 = _13166 * _13166;\n        float _13174 = _13170 * _13170;\n        float _13179 = fast::max(dot(_13139, _13079), 9.9999997473787516355514526367188e-05);\n        float _13185 = 1.0 - _13162;\n        float _13186 = fast::clamp(_14022, 0.0, 1.0) * _13185;\n        float3 _13195 = (_14006 * _13185) * (1.0 - _13186);\n        float3 _13202 = mix(float3(0.039999999105930328369140625), _14006, float3(_13162));\n        float3 f0 = _13202;\n        SurfaceInput param_13 = SurfaceInput{ in.fa_world_pos, _13975, in.fa_world_tangent, _13051, in.fa_vertex_color, _13079, short(gl_FrontFacing) };\n        Surface param_14 = Surface{ _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022, _14023, _14024, _14025, _14026, _14027, _14028, _14029, _14030, _14031 };\n        float3 param_15 = _13139;\n        float3 param_16 = _13079;\n        float param_17 = _13162;\n        float param_18 = _13166;\n        float3 param_19 = _13202;\n        FaLayers _13218 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _13139;\n        float3 lit = (fa_indirect_diffuse(param_20, fa_pv_light, fa_pv_cover, _898, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _13195) * _14011;\n        if (_13218.on)\n        {\n            lit *= _13218.base_scale;\n        }\n        int _13240 = fa_cl_ndir + fa_cl_local;\n        float3 _13293;\n        float _13364;\n        for (int ln = 0; ln < _13240; ln++)\n        {\n            int param_21 = ln;\n            int _13253 = fa_cl_light(param_21, _898, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_22 = _13253;\n            if (fa_baked_keep(param_22, fa_pv_cover, _898, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _13975;\n            bool _13266 = _898.fa_leaf_a.x > 0.0;\n            bool _13273;\n            if (_13266)\n            {\n                int param_23 = _13253;\n                _13273 = fa_light_type(param_23, _898, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _13273 = _13266;\n            }\n            if (_13273)\n            {\n                int param_24 = _13253;\n                float3 param_25 = in.fa_world_pos;\n                float3 param_26 = _13975;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26, _898, fa_light_tex, fa_shadow_smp);\n            }\n            bool _13292;\n            if (_13218.on)\n            {\n                _13292 = _13218.coat > 0.0;\n            }\n            else\n            {\n                _13292 = _13218.on;\n            }\n            if (_13292)\n            {\n                _13293 = _13218.nc;\n            }\n            else\n            {\n                _13293 = _13139;\n            }\n            bool _13313;\n            if (!_13266)\n            {\n                _13313 = _13218.on && _13218.hair_on;\n            }\n            else\n            {\n                _13313 = _13266;\n            }\n            int param_27 = _13253;\n            float3 param_28 = in.fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _13139;\n            float3 param_31 = _13293;\n            bool param_32 = _13313;\n            LightSample _13328 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _898, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2595, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _13335 = dot(_13139, _13328.direction);\n            float _13336 = fast::max(_13335, 0.0);\n            float _13342 = _13328.attenuation * _13328.shadow;\n            float3 _13347 = fast::normalize(_13328.direction + _13079);\n            float _13352 = fast::max(dot(_13139, _13347), 0.0);\n            float _13357 = fast::max(dot(_13079, _13347), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_13218.on)\n                {\n                    _13364 = _13218.f90;\n                }\n                else\n                {\n                    _13364 = 1.0;\n                }\n                int param_33 = _13253;\n                float3 param_34 = in.fa_world_pos;\n                float3 param_35 = _13139;\n                float3 param_36 = _13079;\n                float3 param_37 = _13195;\n                float3 param_38 = f0;\n                float param_39 = _13364;\n                float param_40 = _13166;\n                float param_41 = _13179;\n                float param_42 = _13342;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, _898, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_13218.on)\n                {\n                    FaLayers param_43 = _13218;\n                    float3 param_44 = area;\n                    int param_45 = _13253;\n                    float3 param_46 = _13139;\n                    float3 param_47 = _13079;\n                    float3 param_48 = _13328.direction;\n                    float param_49 = _13179;\n                    float param_50 = _13342;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, _898, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_13218.on)\n                {\n                    FaLayers param_51 = _13218;\n                    float3 param_52 = _13195;\n                    float3 param_53 = f0;\n                    float3 param_54 = _13139;\n                    float3 param_55 = _13079;\n                    float3 param_56 = _13328.direction;\n                    float3 param_57 = _13347;\n                    float param_58 = _13336;\n                    float param_59 = _13179;\n                    float param_60 = _13352;\n                    float param_61 = _13357;\n                    float param_62 = _13170;\n                    float param_63 = _13174;\n                    int param_64 = _13253;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64, _898, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _13342));\n                }\n                else\n                {\n                    float _13466 = ((_13352 * _13352) * (_13174 - 1.0)) + 1.0;\n                    int param_65 = _13253;\n                    lit += (((_13195 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _13357, 5.0))) * (((_13174 / ((3.1415927410125732421875 * _13466) * _13466)) * (0.5 / fast::max(mix((2.0 * _13336) * _13179, _13336 + _13179, _13170), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13336))) * (fa_light_rgb(param_65, _898, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_13336 * _13342));\n                }\n            }\n            if (_13266 && (!fa_light_is_area))\n            {\n                float _13534 = fast::clamp(-_13335, 0.0, 1.0);\n                if (_13534 > 0.0)\n                {\n                    int param_66 = _13253;\n                    lit += (((_13195 * _898.fa_leaf_b.xyz) * (fa_light_rgb(param_66, _898, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_13342 * _13534) * powr(fast::clamp(dot(_13079, -_13328.direction), 9.9999997473787516355514526367188e-05, 1.0), _898.fa_leaf_a.y)) * _898.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_67 = _13218;\n        float3 param_68 = _13139;\n        float3 param_69 = _13079;\n        float3 param_70 = f0;\n        float param_71 = _13166;\n        float param_72 = _14011;\n        float3 param_73 = _13139;\n        float param_74 = _13166;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72, _898, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_73, param_74, fa_pv_light, fa_pv_cover, _898, fa_env_smp, fa_probe_atlas));\n        if (_13186 > 0.0)\n        {\n            float _13601;\n            if (_13218.on)\n            {\n                _13601 = _13218.f90;\n            }\n            else\n            {\n                _13601 = 1.0;\n            }\n            float _13609;\n            if (_13218.on)\n            {\n                _13609 = _13218.base_scale;\n            }\n            else\n            {\n                _13609 = 1.0;\n            }\n            Surface param_75 = Surface{ _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022, _14023, _14024, _14025, _14026, _14027, _14028, _14029, _14030, _14031 };\n            float3 param_76 = _13139;\n            float3 param_77 = _13079;\n            float param_78 = _13166;\n            float3 param_79 = f0;\n            float param_80 = _13601;\n            float param_81 = _13609;\n            float param_82 = _13186;\n            float param_83 = fa_tr_blend;\n            float3 _13633 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83, _898, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_83;\n            lit += _13633;\n        }\n        result = lit;\n    }\n    float3 _13640 = result;\n    float3 _13641 = _13640 + _14012;\n    result = _13641;\n    float3 param_84 = _13641;\n    float3 param_85 = in.fa_world_pos;\n    float3 _13647 = fa_shadow_debug(param_84, param_85, fa_vsm_level, fa_vsm_fresh, _2595);\n    result = _13647;\n    float3 param_86 = _13647;\n    result = fa_pv_debug(param_86, fa_pv_cover, fa_pv_info, _898);\n    bool _13653 = _898.fa_fog.w > 0.0;\n    bool _13660;\n    if (!_13653)\n    {\n        _13660 = _898.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _13660 = _13653;\n    }\n    if (_13660)\n    {\n        bool _13676;\n        if (_13058)\n        {\n            _13676 = gl_FragCoord.x >= _898.fa_stereo_px.x;\n        }\n        else\n        {\n            _13676 = _13058;\n        }\n        float4 _13677;\n        if (_13676)\n        {\n            _13677 = _898.fa_camera_pos_r;\n        }\n        else\n        {\n            _13677 = _898.fa_camera_pos;\n        }\n        float3 _13687 = in.fa_world_pos - _13677.xyz;\n        float _13693 = dot(_13687, _898.fa_fog_c.xyz);\n        bool _13697 = _898.fa_fog_c.w > 0.5;\n        float _13698;\n        if (_13697)\n        {\n            _13698 = _13693;\n        }\n        else\n        {\n            _13698 = length(_13687);\n        }\n        float _13710 = _13698 - _898.fa_fog_b.x;\n        if (_13710 > 0.0)\n        {\n            float _13719 = _898.fa_fog.w * _13710;\n            float tau = _13719 * _13719;\n            if (_898.fa_fog_b.y > 0.0)\n            {\n                float _13735;\n                if (_13697)\n                {\n                    _13735 = in.fa_world_pos.y - (_898.fa_fog_c.y * _13693);\n                }\n                else\n                {\n                    bool _13755;\n                    if (_13058)\n                    {\n                        _13755 = gl_FragCoord.x >= _898.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13755 = _13058;\n                    }\n                    float4 _13756;\n                    if (_13755)\n                    {\n                        _13756 = _898.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13756 = _898.fa_camera_pos;\n                    }\n                    _13735 = _13756.y;\n                }\n                float _13775 = mix(_13735, in.fa_world_pos.y, fast::clamp(_898.fa_fog_b.x / _13698, 0.0, 1.0));\n                float _13779 = in.fa_world_pos.y - _13775;\n                float _13784 = _13775 - _898.fa_fog_b.z;\n                float _13789 = in.fa_world_pos.y - _898.fa_fog_b.z;\n                bool _13792 = _13784 <= 0.0;\n                bool _13793 = !_13792;\n                bool _13799;\n                if (_13793)\n                {\n                    _13799 = _898.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13799 = _13792;\n                }\n                float _13800;\n                if (_13799)\n                {\n                    _13800 = _898.fa_fog_b.y;\n                }\n                else\n                {\n                    _13800 = _898.fa_fog_b.y * exp(-fast::min(_898.fa_fog_b.w * _13784, 80.0));\n                }\n                bool _13827;\n                if (_13793)\n                {\n                    _13827 = _898.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13827 = _13792;\n                }\n                float _13828;\n                if (_13827)\n                {\n                    _13828 = _898.fa_fog_b.y * _13784;\n                }\n                else\n                {\n                    _13828 = (_898.fa_fog_b.y * (1.0 - exp(-fast::min(_898.fa_fog_b.w * _13784, 80.0)))) / _898.fa_fog_b.w;\n                }\n                bool _13853 = _13789 <= 0.0;\n                bool _13860;\n                if (!_13853)\n                {\n                    _13860 = _898.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13860 = _13853;\n                }\n                float _13861;\n                if (_13860)\n                {\n                    _13861 = _898.fa_fog_b.y * _13789;\n                }\n                else\n                {\n                    _13861 = (_898.fa_fog_b.y * (1.0 - exp(-fast::min(_898.fa_fog_b.w * _13789, 80.0)))) / _898.fa_fog_b.w;\n                }\n                float _13888;\n                if (abs(_13779) < 0.001000000047497451305389404296875)\n                {\n                    _13888 = _13800;\n                }\n                else\n                {\n                    _13888 = (_13861 - _13828) / _13779;\n                }\n                tau += (_13710 * fast::max(_13888, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_898.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_13698 - _898.fa_retro_b.x) / fast::max(_898.fa_retro_b.y - _898.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _898.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13941 = 1.0 - fa_tr_blend;\n        result /= float3(_13941);\n        _14007 *= _13941;\n    }\n    if (_898.fa_retro.x > 0.0)\n    {\n        float3 param_87 = result;\n        float3 _13958 = fa_retro_depth(param_87, _898, gl_FragCoord);\n        result = _13958;\n    }\n    out.fa_frag_color = float4(result, _14007);\n    return out;\n}\n\n",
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
            "inst_name": "_898",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2595",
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
            "inst_name": "_898",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2595",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_898",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2595",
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
            "inst_name": "_898",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2595",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct points_item\n{\n    float4 pos;\n    float4 tint;\n};\n\nstruct fa_points_buf\n{\n    points_item data[1];\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _221, thread float4& gl_FragCoord)\n{\n    float2 _226;\n    if (_221.fa_retro_b.z > 0.5)\n    {\n        _226 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _204 = fa_linear_to_srgb(param);\n        c = _204;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _213 = fa_srgb_to_linear(param_1);\n            c = _213;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _72;\n    if (bool(i.front_facing))\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = fast::normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = fast::normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (bool(i.front_facing))\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _221, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w));\n    float param = _221.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _279 = fa_tex_fix(param_2, param_3);\n    float4 _994 = base_t;\n    _994.x = _279.x;\n    _994.y = _279.y;\n    _994.z = _279.z;\n    base_t = _994;\n    float4 _294 = (_994 * _221.fa_base_color) * i.vertex_color;\n    float3 _937 = i.world_normal;\n    float2 _960 = float2(0.0);\n    if (_221.fa_maps.z > 0.5)\n    {\n        float param_4 = _221.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _332 = fa_tex_fix(param_6, param_7);\n        float3 m = (_332 * 2.0) - float3(1.0);\n        bool _340 = _221.fa_layers_f.w > 0.5;\n        bool _347;\n        if (_340)\n        {\n            _347 = _221.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _347 = _340;\n        }\n        if (_347)\n        {\n            _960 = m.xy;\n        }\n        else\n        {\n            float3 _356 = m;\n            float2 _358 = _356.xy * _221.fa_maps.x;\n            float3 _1002 = _356;\n            _1002.x = _358.x;\n            _1002.y = _358.y;\n            m = _1002;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1002;\n            _937 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w));\n    float param_10 = _221.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _389 = fa_tex_fix(param_12, param_13);\n    float4 _1005 = mrt;\n    _1005.x = _389.x;\n    _1005.y = _389.y;\n    _1005.z = _389.z;\n    mrt = _1005;\n    float4 _421 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w));\n    float param_14 = _221.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _421.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _433 = fa_tex_fix(param_16, param_17);\n    float param_18 = _221.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _465 = fa_tex_fix(param_20, param_21);\n    float _942 = _221.fa_layers_a.x;\n    float _943 = _221.fa_layers_a.y;\n    float _946 = _221.fa_layers_a.z;\n    float _945 = _221.fa_layers_b.w;\n    float _948 = _221.fa_layers_c.x;\n    if (_221.fa_layers_c.z > 0.5)\n    {\n        if (mod(_221.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _942 *= _433.y;\n            _943 *= _433.z;\n            _945 *= _421.w;\n        }\n        if (_221.fa_layers_c.z > 1.5)\n        {\n            _946 *= mrt.x;\n            _948 *= mrt.w;\n        }\n    }\n    return Surface{ _294.xyz, _294.w, _937, fast::clamp(_221.fa_pbr.x * _389.z, 0.0, 1.0), fast::clamp(_221.fa_pbr.y * _389.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_221.fa_maps.y * (_433.x - 1.0)), _221.fa_emissive.xyz + (_221.fa_model_emissive.xyz * _465), _942, _943, _221.fa_layers_b.xyz, _945, _946, _221.fa_layers_a.w, _948, _221.fa_layers_c.y, _221.fa_layers_d.xyz, _221.fa_tr_a.x, _221.fa_tr_a.y, _221.fa_tr_b.xyz, _221.fa_tr_a.z, _221.fa_layers_e.x, _221.fa_layers_e.y, _221.fa_layers_e.z, _221.fa_layers_f.xyz, _221.fa_layers_e.w, _960 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, const device fa_points_buf& points)\n{\n    s.emission += (i.vertex_color.xyz * ((device float*)&points.data[0].tint)[3u]);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _221 [[buffer(1)]], const device fa_points_buf& points [[buffer(8)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _808 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _808 = -_808;\n    }\n    float2 param = in.fa_uv;\n    float2 _635 = fa_retro_uv(param, _221, gl_FragCoord);\n    bool _643 = _221.fa_stereo_px.x > 0.0;\n    bool _651;\n    if (_643)\n    {\n        _651 = gl_FragCoord.x >= _221.fa_stereo_px.x;\n    }\n    else\n    {\n        _651 = _643;\n    }\n    float4 _652;\n    if (_651)\n    {\n        _652 = _221.fa_camera_pos_r;\n    }\n    else\n    {\n        _652 = _221.fa_camera_pos;\n    }\n    float3 _665 = fast::normalize(_652.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _808, in.fa_world_tangent, _635, in.fa_vertex_color, _665, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _808, in.fa_world_tangent, _635, in.fa_vertex_color, _665, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _221, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, points);\n    float3 _680 = fast::normalize(param_3.normal);\n    float3 _695 = fast::normalize(float3(dot(in.fa_pre_r0, _680), dot(in.fa_pre_r1, _680), dot(in.fa_pre_r2, _680)));\n    float _707 = _695.z;\n    float2 e = _695.xy / float2((abs(_695.x) + abs(_695.y)) + abs(_707));\n    if (_707 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _750 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _757;\n    if (_750)\n    {\n        _757 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _757 = _750;\n    }\n    if (_757)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_221",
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
            "inst_name": "_221",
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
            "inst_name": "_221",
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
            "inst_name": "_221",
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
