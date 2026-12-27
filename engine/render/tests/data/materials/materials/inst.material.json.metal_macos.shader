{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b905a5df33e4165df76674856bcec640dee05d5177f84db61daaef16bda1a039",
  "slang": "metal_macos",
  "params": [
    "boost"
  ],
  "textures": [],
  "instanced": [
    {
      "name": "raise",
      "vec4": 0,
      "offset": 0,
      "components": 1
    },
    {
      "name": "tint",
      "vec4": 1,
      "offset": 0,
      "components": 4
    }
  ],
  "instanceVec4": 2,
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _182 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_182 >> 16) & 255), float((_182 >> 8) & 255), float(_182 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _73)\n{\n    float3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _246 = (dot(model[0].xyz, _242) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _246, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _246), texcoord0 * _73.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _73, thread uint& gl_InstanceIndex)\n{\n    bool _82 = _73.fa_stereo.x > 0.5;\n    bool _92;\n    if (_82)\n    {\n        _92 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _92 = _82;\n    }\n    float4x4 _94;\n    if (_92)\n    {\n        _94 = _73.fa_view_proj_r;\n    }\n    else\n    {\n        _94 = _73.fa_view_proj;\n    }\n    return _94;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _73)\n{\n    bool _111 = _73.fa_retro.x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        float2 _131 = float2(_73.fa_retro.x * _73.fa_retro.y, _73.fa_retro.x) * 0.5;\n        float4 _132 = p;\n        float _135 = p.w;\n        float _146 = p.w;\n        float2 _147 = (floor(((_132.xy / float2(_135)) * _131) + float2(0.5)) / _131) * _146;\n        p.x = _147.x;\n        p.y = _147.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _73)\n{\n    float2 _159;\n    if (_73.fa_retro.z > 0.5)\n    {\n        _159 = uv * p.w;\n    }\n    else\n    {\n        _159 = uv;\n    }\n    return _159;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _73, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _331 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _73);\n    float2 _518 = _331.uv;\n    VertexData param_6 = _331;\n    vertex0(param_6, raise);\n    _518 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _360 = fa_view_proj_eye(_73, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _360;\n    float4 param_7 = _360;\n    float4 _363 = fa_retro_snap(param_7, _73);\n    clip = _363;\n    float2 param_8 = _518;\n    float4 param_9 = _363;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _73);\n    float inside = 1.0;\n    if (_73.fa_stereo.x > 0.5)\n    {\n        float _382 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _540 = clip;\n        inside = _540.w + (_382 * _540.x);\n        _540.x = (0.5 * _540.x) + ((0.5 * _382) * _540.w);\n        clip = _540;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _73 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _73, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _5123 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _731, thread float4& gl_FragCoord)\n{\n    float2 _8346;\n    if (_731.fa_retro_b.z > 0.5)\n    {\n        _8346 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8346 = uv;\n    }\n    return _8346;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1689 = _731.fa_cl_info.x < 0.0;\n    bool _1696;\n    if (!_1689)\n    {\n        _1696 = _731.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1696 = _1689;\n    }\n    bool _1704;\n    if (!_1696)\n    {\n        _1704 = _731.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1704 = _1696;\n    }\n    bool _1711;\n    if (!_1704)\n    {\n        _1711 = _731.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1711 = _1704;\n    }\n    bool _1718;\n    if (!_1711)\n    {\n        _1718 = _731.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1718 = _1711;\n    }\n    if (_1718)\n    {\n        return float4(0.0);\n    }\n    float4 _1728 = float4(world_pos, 1.0);\n    float _1734 = dot(_731.fa_cl_vpw, _1728);\n    if (!(_1734 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1756 = float2(dot(_731.fa_cl_vpx, _1728), dot(_731.fa_cl_vpy, _1728)) / float2(_1734);\n    int _1760 = int(_731.fa_cl_grid.x);\n    int _1764 = int(_731.fa_cl_grid.y);\n    int param = (int(_731.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_731.fa_cl_fwd.xyz, world_pos) + _731.fa_cl_fwd.w, _731.fa_cl_grid.w) / _731.fa_cl_grid.w) * _731.fa_cl_grid.z)), 0, int(_731.fa_cl_info.y) - 1) * _1764) + clamp(int(floor(((_1756.y * 0.5) + 0.5) * _731.fa_cl_grid.y)), 0, _1764 - 1)) * _1760)) + clamp(int(floor(((_1756.x * 0.5) + 0.5) * _731.fa_cl_grid.x)), 0, _1760 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1840 = fa_cluster_texel(param, _731, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1840.x), int(_1840.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7069 = dot(_731.fa_ct_fwd.xyz, world_pos) + _731.fa_ct_fwd.w;\n    float _7072 = fwidth(_7069);\n    bool _7075 = _731.fa_ct_b.y > 0.5;\n    bool _7082;\n    if (!_7075)\n    {\n        _7082 = _731.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7082 = _7075;\n    }\n    if (_7082)\n    {\n        fa_rt_slope = fast::min(1.5 * _7072, 0.100000001490116119384765625 * _7069);\n    }\n    fa_cl_ndir = int(_731.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7098 = fa_cluster_lookup(param, _731, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7098.x;\n    fa_cl_local = _7098.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8330 = fa_linear_to_srgb(param);\n        c = _8330;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8338 = fa_srgb_to_linear(param_1);\n            c = _8338;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _615;\n    if (bool(i.front_facing))\n    {\n        _615 = i.world_normal;\n    }\n    else\n    {\n        _615 = -i.world_normal;\n    }\n    float3 _639 = fast::normalize(i.world_tangent.xyz - (_615 * dot(_615, i.world_tangent.xyz)));\n    float3 _666 = fast::normalize(((_639 * m.x) + ((cross(_615, _639) * i.world_tangent.w) * m.y)) + (_615 * m.z));\n    float3 _669;\n    if (bool(i.front_facing))\n    {\n        _669 = _666;\n    }\n    else\n    {\n        _669 = -_666;\n    }\n    return _669;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _731, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_731.fa_env_horizon.w));\n    float param = _731.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8492 = fa_tex_fix(param_2, param_3);\n    float4 _11914 = base_t;\n    _11914.x = _8492.x;\n    _11914.y = _8492.y;\n    _11914.z = _8492.z;\n    base_t = _11914;\n    float4 _8506 = (_11914 * _731.fa_base_color) * i.vertex_color;\n    float3 _11636 = i.world_normal;\n    float2 _11659 = float2(0.0);\n    if (_731.fa_maps.z > 0.5)\n    {\n        float param_4 = _731.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_731.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8541 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8541 * 2.0) - float3(1.0);\n        bool _8548 = _731.fa_layers_f.w > 0.5;\n        bool _8555;\n        if (_8548)\n        {\n            _8555 = _731.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8555 = _8548;\n        }\n        if (_8555)\n        {\n            _11659 = m.xy;\n        }\n        else\n        {\n            float3 _8564 = m;\n            float2 _8566 = _8564.xy * _731.fa_maps.x;\n            float3 _11922 = _8564;\n            _11922.x = _8566.x;\n            _11922.y = _8566.y;\n            m = _11922;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11922;\n            _11636 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_731.fa_env_horizon.w));\n    float param_10 = _731.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8596 = fa_tex_fix(param_12, param_13);\n    float4 _11925 = mrt;\n    _11925.x = _8596.x;\n    _11925.y = _8596.y;\n    _11925.z = _8596.z;\n    mrt = _11925;\n    float4 _8626 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_731.fa_env_horizon.w));\n    float param_14 = _731.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8626.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8637 = fa_tex_fix(param_16, param_17);\n    float param_18 = _731.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_731.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8669 = fa_tex_fix(param_20, param_21);\n    float _11641 = _731.fa_layers_a.x;\n    float _11642 = _731.fa_layers_a.y;\n    float _11645 = _731.fa_layers_a.z;\n    float _11644 = _731.fa_layers_b.w;\n    float _11647 = _731.fa_layers_c.x;\n    if (_731.fa_layers_c.z > 0.5)\n    {\n        if (mod(_731.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11641 *= _8637.y;\n            _11642 *= _8637.z;\n            _11644 *= _8626.w;\n        }\n        if (_731.fa_layers_c.z > 1.5)\n        {\n            _11645 *= mrt.x;\n            _11647 *= mrt.w;\n        }\n    }\n    return Surface{ _8506.xyz, _8506.w, _11636, fast::clamp(_731.fa_pbr.x * _8596.z, 0.0, 1.0), fast::clamp(_731.fa_pbr.y * _8596.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_731.fa_maps.y * (_8637.x - 1.0)), _731.fa_emissive.xyz + (_731.fa_model_emissive.xyz * _8669), _11641, _11642, _731.fa_layers_b.xyz, _11644, _11645, _731.fa_layers_a.w, _11647, _731.fa_layers_c.y, _731.fa_layers_d.xyz, _731.fa_tr_a.x, _731.fa_tr_a.y, _731.fa_tr_b.xyz, _731.fa_tr_a.z, _731.fa_layers_e.x, _731.fa_layers_e.y, _731.fa_layers_e.z, _731.fa_layers_f.xyz, _731.fa_layers_e.w, _11659 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _8278)\n{\n    s.emission += ((tint.xyz * tint.w) * _8278.boost);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1920 = rect.zw - rect.xy;\n    float2 _1924 = _1920 * atlas;\n    float2 _1928 = ddx * _1924;\n    float2 _1932 = ddy * _1924;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1920)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1928, _1928), dot(_1932, _1932)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1965 = _731.fa_counts.y < 0.5;\n    bool _1972;\n    if (!_1965)\n    {\n        _1972 = _731.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1972 = _1965;\n    }\n    if (_1972)\n    {\n        return;\n    }\n    float3 _1978 = dfdx(world_pos);\n    float3 _1981 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1985 = fa_cluster_texel(param, _731, fa_light_tex, fa_shadow_smp);\n    int _1989 = int(_1985.w);\n    if (_1989 < 1)\n    {\n        return;\n    }\n    int _1999 = int(_731.fa_counts.y + 0.5);\n    int param_1 = _1999;\n    float4 _2003 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2006 = _2003.yz;\n    int _2010 = int(_2003.w);\n    int param_2 = _1999 + 1;\n    float4 _2015 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2016 = _2015.x;\n    int _2022 = int(_731.fa_counts.w + 0.5) - 1;\n    int _2026 = int(_1985.z);\n    float3 _2291;\n    for (int k = 0; k < _1989; k++)\n    {\n        int _2039 = _2026 + k;\n        int param_3 = _2010 + (_2039 >> 2);\n        int _2056 = (_1999 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2039 & 3]) * 7);\n        int param_4 = _2056 + 6;\n        float4 _2061 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2061.w + 0.5) >> _2022) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2056;\n        float4 _2076 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2056 + 1;\n        float4 _2081 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2056 + 2;\n        float4 _2086 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2089 = _2076.xyz;\n        float _2094 = dot(_2089, world_pos) + _2076.w;\n        float3 _2096 = _2081.xyz;\n        float _2101 = dot(_2096, world_pos) + _2081.w;\n        float3 _2103 = _2086.xyz;\n        float _2108 = dot(_2103, world_pos) + _2086.w;\n        bool _2113 = abs(_2094) > 0.5;\n        bool _2121;\n        if (!_2113)\n        {\n            _2121 = abs(_2101) > 0.5;\n        }\n        else\n        {\n            _2121 = _2113;\n        }\n        bool _2129;\n        if (!_2121)\n        {\n            _2129 = abs(_2108) > 0.5;\n        }\n        else\n        {\n            _2129 = _2121;\n        }\n        if (_2129)\n        {\n            continue;\n        }\n        float _2144 = fast::clamp(dot(geo_normal, fast::normalize(_2103)) * _2061.z, 0.0, 1.0);\n        if (_2144 <= 0.0)\n        {\n            continue;\n        }\n        float _2164 = (fast::clamp((0.5 - abs(_2108)) * 10.0, 0.0, 1.0) * _2144) * _2061.x;\n        float2 _2172 = float2(_2094 + 0.5, 0.5 - _2101);\n        float2 _2182 = float2(dot(_2089, _1978), dot(_2096, _1978));\n        float2 _2192 = float2(dot(_2089, _1981), dot(_2096, _1981));\n        int param_8 = _2056 + 5;\n        float4 _2197 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2056 + 3;\n        float4 _2202 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2056 + 4;\n        float4 _2207 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2197.xyz;\n        bool _2217 = _2202.z > _2202.x;\n        if (_2217)\n        {\n            float4 param_11 = _2202;\n            float2 param_12 = _2172;\n            float2 param_13 = _2006;\n            float2 param_14 = _2182;\n            float2 param_15 = _2192;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2016 > 0.5) && (_2016 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2243 = fa_dc_to_linear(param_16);\n                float4 _11737 = tx;\n                _11737.x = _2243.x;\n                _11737.y = _2243.y;\n                _11737.z = _2243.z;\n                tx = _11737;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2164 * tex_a) * _2197.w, 0.0, 1.0)));\n        if (_2207.z > _2207.x)\n        {\n            float4 param_17 = _2207;\n            float2 param_18 = _2172;\n            float2 param_19 = _2006;\n            float2 param_20 = _2182;\n            float2 param_21 = _2192;\n            float4 _2287 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2016 > 1.5)\n            {\n                float3 param_22 = _2287.xyz;\n                float3 _2297 = fa_dc_to_srgb(param_22);\n                _2291 = _2297;\n            }\n            else\n            {\n                _2291 = _2287.xyz;\n            }\n            float3 _2306 = (_2291 * 2.0) - float3(1.0);\n            float2 _2311 = _2306.xy * _2061.y;\n            float3 _2333 = (fast::normalize(_2089) * _2311.x) + (fast::normalize(_2096) * _2311.y);\n            float3 _2336 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2336, fast::normalize((_2336 * fast::max(_2306.z, 0.0500000007450580596923828125)) + (_2333 - (_2336 * dot(_2336, _2333)))), float3(fast::clamp(_2164 * (_2217 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8998 = ix < org.x;\n    bool _9007;\n    if (!_8998)\n    {\n        _9007 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9007 = _8998;\n    }\n    bool _9015;\n    if (!_9007)\n    {\n        _9015 = iz < org.y;\n    }\n    else\n    {\n        _9015 = _9007;\n    }\n    bool _9024;\n    if (!_9015)\n    {\n        _9024 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9024 = _9015;\n    }\n    if (_9024)\n    {\n        return 0.0;\n    }\n    int _9034 = ((ix & 31) * 32) + (iz & 31);\n    int _9039 = base + (_9034 >> 2);\n    float4 _9050 = fa_light_tex.read(uint2(int2(_9039 & 1023, _9039 >> 10)), 0);\n    int _9053 = _9034 & 3;\n    float _9057;\n    if (_9053 == 0)\n    {\n        _9057 = _9050.x;\n    }\n    else\n    {\n        float _9065;\n        if (_9053 == 1)\n        {\n            _9065 = _9050.y;\n        }\n        else\n        {\n            float _9073;\n            if (_9053 == 2)\n            {\n                _9073 = _9050.z;\n            }\n            else\n            {\n                _9073 = _9050.w;\n            }\n            _9065 = _9073;\n        }\n        _9057 = _9065;\n    }\n    return float(y < (_9057 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_731.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9103 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9108 = _9103.xz - float2(0.5);\n    float2 _9111 = floor(_9108);\n    float2 _9115 = _9108 - _9111;\n    int _9119 = int(_9111.x);\n    int _9123 = int(_9111.y);\n    int _9127 = int(_731.fa_weather3.x);\n    int2 _9135 = int2(int(_731.fa_weather3.y), int(_731.fa_weather3.z));\n    int param = _9119;\n    int param_1 = _9123;\n    float _9143 = _9103.y;\n    float param_2 = _9143;\n    int param_3 = _9127;\n    int2 param_4 = _9135;\n    int _9151 = _9119 + 1;\n    int param_5 = _9151;\n    int param_6 = _9123;\n    float param_7 = _9143;\n    int param_8 = _9127;\n    int2 param_9 = _9135;\n    int _9165 = _9123 + 1;\n    int param_10 = _9119;\n    int param_11 = _9165;\n    float param_12 = _9143;\n    int param_13 = _9127;\n    int2 param_14 = _9135;\n    int param_15 = _9151;\n    int param_16 = _9165;\n    float param_17 = _9143;\n    int param_18 = _9127;\n    int2 param_19 = _9135;\n    float _9195 = _9115.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9195), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9195), _9115.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _731)\n{\n    return _731.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8785 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8795 = _8785 + float3(dot(_8785, _8785.yzx + float3(33.3300018310546875)));\n    return fract((_8795.x + _8795.y) * _8795.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8809 = floor(p);\n    float2 _8812 = fract(p);\n    float2 _8820 = (_8812 * _8812) * (float2(3.0) - (_8812 * 2.0));\n    float2 _8825 = mod(_8809, float2(period));\n    float2 _8832 = mod(_8809 + float2(1.0), float2(period));\n    float2 param = _8825;\n    float2 param_1 = float2(_8832.x, _8825.y);\n    float _8844 = _8820.x;\n    float2 param_2 = float2(_8825.x, _8832.y);\n    float2 param_3 = _8832;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8844), mix(fa_hash21(param_2), fa_hash21(param_3), _8844), _8820.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _731)\n{\n    float _8887 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8887 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8895 = xz * 3.0;\n    float2 _8901 = mod(floor(_8895), float2(3840.0));\n    float2 param = _8901 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8919 = fract(_8895) - float2(0.5);\n    float2 param_1 = _8901 + float2(3.0);\n    float2 param_2 = _8901 + float2(29.0);\n    float2 _8937 = _8919 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8901 + float2(17.0);\n    float _8949 = fract((_731.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8952 = length(_8937);\n    float _8957 = _8952 - (_8949 * 0.3499999940395355224609375);\n    return (_8937 / float2(fast::max(_8952, 9.9999997473787516355514526367188e-05))) * ((sin(_8957 * 70.0) * (((1.0 - _8949) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8957)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8919.x), abs(_8919.y))))) * _8887);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9211 = fast::clamp(_731.fa_weather.x, 0.0, 1.0);\n    float wet = _9211;\n    float _9215 = fast::clamp(_731.fa_weather.y, 0.0, 1.0);\n    float snow = _9215;\n    float _9219 = fast::clamp(_731.fa_weather.w, 0.0, 1.0);\n    float pud = _9219;\n    if (((_9211 <= 0.0) && (_9215 <= 0.0)) && (_9219 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9237 = 1.0 - fa_shelter(param, _731, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9239 = wet;\n    float _9240 = _9239 * _9237;\n    wet = _9240;\n    float _9242 = snow;\n    float _9243 = _9242 * _9237;\n    snow = _9243;\n    float _9245 = pud;\n    float _9246 = _9245 * _9237;\n    pud = _9246;\n    if (((_9240 <= 0.0) && (_9243 <= 0.0)) && (_9246 <= 0.0))\n    {\n        return;\n    }\n    float3 _9261 = s.normal;\n    float _9265 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9261).y);\n    float _9268 = s.metallic;\n    float _9270 = 1.0 - fast::clamp(_9268, 0.0, 1.0);\n    float _9274 = 1.0 - _9265;\n    float _9275 = wet * _9274;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9275) * _9270));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9275);\n    float _9298 = (0.300000011920928955078125 * _9275) * _9270;\n    if (_9298 > s.clearcoat)\n    {\n        s.clearcoat = _9298;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9311;\n    if (pud > 0.0)\n    {\n        _9311 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9311 = 0.0;\n    }\n    if (_9311 > 0.0)\n    {\n        float2 _9329 = fa_world_pos.xz + fa_weather_origin(_731);\n        float2 param_1 = _9329 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9329 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9362 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9311) * _9274;\n        if (_9362 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9362));\n            float _9377 = fast::clamp(_731.fa_weather2.x, 0.0, 1.0);\n            if (_9377 > 0.0)\n            {\n                float2 param_5 = _9329;\n                float param_6 = _9377;\n                float param_7 = fa_footprint;\n                float2 _9389 = fa_ripples(param_5, param_6, param_7, _731);\n                n += (float3(_9389.x, 0.0, _9389.y) * _9362);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9362));\n            s.metallic *= (1.0 - _9362);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9362);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9362);\n            s.clearcoat = fast::max(s.clearcoat, _9362);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_731.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9265 * 0.949999988079071044921875));\n    s.metallic *= _9274;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9265);\n    s.clearcoat *= _9274;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _5048 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5056 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5059 = int(_5048);\n    int _5062 = int(_5056);\n    float _5072 = _5056 - float(_5062);\n    int _5127 = (_5059 * 9) + _5062;\n    int _5147 = ((_5059 + 1) * 9) + _5062;\n    return mix(mix(_5123[_5127], _5123[_5127 + 1], _5072), mix(_5123[_5147], _5123[_5147 + 1], _5072), _5048 - float(_5059));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11545 = false;\n    float _11546 = 1.0;\n    float _11547 = 1.0;\n    float _11548 = 1.0;\n    float _11549 = 0.0;\n    float _11550 = 0.0;\n    float _11551 = 0.0;\n    float _11552 = 0.0;\n    float _11554 = 1.0;\n    bool _11555 = false;\n    float3 _11556 = float3(0.0);\n    float _11557 = 1.0;\n    float _11558 = 1.0;\n    float _11559 = 1.0;\n    float _11560 = 0.0;\n    float _11561 = 0.0;\n    float3 _11562 = float3(1.0, 0.0, 0.0);\n    float3 _11563 = float3(0.0, 0.0, 1.0);\n    float _11564 = 1.0;\n    float _11565 = 1.0;\n    bool _11566 = false;\n    float _11567 = 0.0;\n    float3 _11568 = float3(1.0, 0.0, 0.0);\n    float _11569 = 0.0;\n    float _11570 = 0.0;\n    float3 _11571 = float3(1.0);\n    float _11572 = 0.0;\n    float _5207 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5211 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5216 = (_5207 != 1.0) || (_5211 != 1.5);\n    bool _5225;\n    if (!_5216)\n    {\n        _5225 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5225 = _5216;\n    }\n    if (_5225)\n    {\n        float _5233 = (_5211 - 1.0) / (_5211 + 1.0);\n        f0 = mix(fast::min(float3(_5233 * _5233) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5207, s.albedo, float3(metallic));\n        _11546 = mix(_5207, 1.0, metallic);\n        _11545 = true;\n    }\n    float _5260 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5260 > 0.0)\n    {\n        float _5268 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11549 = _5260;\n        _11550 = _5268;\n        float _5275 = _5268 * _5268;\n        _11551 = _5275;\n        _11552 = _5275 * _5275;\n        float _5287 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11554 = _5287;\n        _11547 = 1.0 - (_5260 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5287, 0.0, 1.0), 5.0))));\n        _11545 = true;\n    }\n    float3 _5306 = fast::max(s.sheen_color, float3(0.0));\n    float _5315 = fast::max(_5306.x, fast::max(_5306.y, _5306.z));\n    if (_5315 > 0.0)\n    {\n        float _5323 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11555 = true;\n        _11556 = _5306;\n        _11557 = _5323;\n        _11558 = _5323 * _5323;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5323;\n        float _5340 = fa_sheen_albedo(param, param_1);\n        _11560 = _5340;\n        _11559 = 1.0 - fast::min(_5315 * _5340, 1.0);\n        _11545 = true;\n    }\n    _11548 = _11547 * _11559;\n    float _5359 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5359 != 0.0)\n    {\n        float3 _5374 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5374;\n        if (dot(_5374, _5374) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5390 = t;\n        float3 _5391 = fast::normalize(_5390);\n        t = _5391;\n        float3 _5416 = fast::normalize((_5391 * cos(s.anisotropy_rotation)) + ((cross(n, _5391) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11562 = _5416;\n        _11563 = cross(n, _5416);\n        float _5426 = roughness * roughness;\n        float _5432 = mix(_5426, 1.0, _5359 * _5359);\n        bool _5434 = _5359 > 0.0;\n        _11564 = _5434 ? _5432 : _5426;\n        _11565 = _5434 ? _5426 : _5432;\n        _11561 = _5359;\n        _11545 = true;\n    }\n    float _5451 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5451 > 0.0)\n    {\n        float3 _5466 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5466;\n        if (dot(_5466, _5466) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5481 = t_1;\n        float3 _5482 = fast::normalize(_5481);\n        t_1 = _5482;\n        float3 _5491 = cross(n, _5482) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11568 = fast::normalize((t_1 * s.hair_flow.x) + (_5491 * s.hair_flow.y));\n        }\n        else\n        {\n            _11568 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5491 * sin(s.anisotropy_rotation)));\n        }\n        _11566 = true;\n        _11567 = _5451;\n        _11569 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11570 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11571 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11572 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5451;\n        _11545 = true;\n    }\n    return FaLayers{ short(_11545), _11546, _11547, _11548, _11549, _11550, _11551, _11552, i.world_normal, _11554, short(_11555), _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, short(_11566), _11567, _11568, _11569, _11570, _11571, _11572 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _731, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_731.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4203 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4203;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _731)\n{\n    return 1.0 + (3.0 * fast::clamp(_731.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _731, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4859 = (1.0 - _731.fa_rpa_tile.w) - _731.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4864 = _731.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4859 > 0.0005000000237487256526947021484375)\n    {\n        if (_4864)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _731.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _731, fa_env_smp, fa_probe_atlas) * _4859;\n            }\n        }\n        else\n        {\n            amb = _731.fa_ambient.xyz * _4859;\n        }\n    }\n    bool _4915 = _731.fa_rpa_tile.w > 0.0;\n    if (_4915)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _731.fa_rpa_tile.xy;\n            float param_4 = _731.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _731, fa_env_smp, fa_probe_atlas) * _731.fa_rpa_tile.w);\n        }\n    }\n    bool _4946 = _731.fa_rpb_tile.w > 0.0;\n    if (_4946)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _731.fa_rpb_tile.xy;\n            float param_7 = _731.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _731, fa_env_smp, fa_probe_atlas) * _731.fa_rpb_tile.w);\n        }\n    }\n    if ((_4864 || _4915) || _4946)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_731);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4223 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4226 = _4223.x;\n    float _4228 = _4223.z;\n    float2 e = float2(_4226, _4228);\n    if (_4223.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4228)) * ((_4226 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4226)) * ((_4228 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9478 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9483 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9488 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9493 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9496 = _9493.z < 0.5;\n    bool _9504;\n    if (!_9496)\n    {\n        _9504 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9504 = _9496;\n    }\n    if (_9504)\n    {\n        return float3(0.0);\n    }\n    float _9511 = fast::max(_9478.w, 9.9999997473787516355514526367188e-05);\n    float3 _9514 = _9483.xyz;\n    float3 _9518 = _9478.xyz;\n    float3 _9522 = (fa_world_pos - _9518) / float3(_9511);\n    float3 _9531 = fast::min(_9522 + float3(0.5), (_9514 - float3(0.5)) - _9522);\n    float _9540 = fast::min(_9531.x, fast::min(_9531.y, _9531.z));\n    if (!(_9540 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9555 = _9514 - float3(1.0);\n    float3 _9556 = fast::clamp(_9522, float3(0.0), _9555);\n    float3 _9564 = fast::min(floor(_9556), fast::max(_9514 - float3(2.0), float3(0.0)));\n    float3 _9568 = _9556 - _9564;\n    float3 _9579 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9511));\n    int _9584 = int(_9488.y + 0.5);\n    float _9589 = 0.3257350027561187744140625 * n.y;\n    float _9593 = 0.3257350027561187744140625 * n.z;\n    float _9597 = 0.3257350027561187744140625 * n.x;\n    float _9604 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9611 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9620 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9627 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9640 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9647 = 8 + int(_9493.w);\n    float _9674;\n    float _9687;\n    float _9701;\n    for (int k = 0; k < _9647; k++)\n    {\n        float _9660 = float(k & 1);\n        float _9664 = float((k >> 1) & 1);\n        float _9668 = float((k >> 2) & 1);\n        if (_9660 > 0.5)\n        {\n            _9674 = _9568.x;\n        }\n        else\n        {\n            _9674 = 1.0 - _9568.x;\n        }\n        if (_9664 > 0.5)\n        {\n            _9687 = _9568.y;\n        }\n        else\n        {\n            _9687 = 1.0 - _9568.y;\n        }\n        if (_9668 > 0.5)\n        {\n            _9701 = _9568.z;\n        }\n        else\n        {\n            _9701 = 1.0 - _9568.z;\n        }\n        float _9711 = (_9674 * _9687) * _9701;\n        if (!(_9711 > 0.0))\n        {\n            continue;\n        }\n        float3 _9724 = fast::min(_9564 + float3(_9660, _9664, _9668), _9555);\n        int _9744 = int(((_9488.x + _9724.x) + (_9483.x * (_9724.y + (_9483.y * _9724.z)))) + 0.5);\n        float2 _9759 = float2(float(_9744 % _9584) * 10.0, 1024.0 + (float(_9744 / _9584) * 11.0));\n        float2 param_4 = _9759 + float2(9.5, 10.5);\n        float4 _9767 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9770 = _9767.y < 0.5;\n        bool _9779;\n        if (!_9770)\n        {\n            _9779 = _9767.x > _9493.y;\n        }\n        else\n        {\n            _9779 = _9770;\n        }\n        if (_9779)\n        {\n            continue;\n        }\n        float3 _9791 = _9579 - (_9518 + (_9724 * _9511));\n        float _9794 = length(_9791);\n        float3 _9800 = _9791 / float3(fast::max(_9794, 9.9999997473787516355514526367188e-05));\n        float _9810 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9800, n) + 1.0) * 0.5);\n        float w = _9711 * (_9810 * _9810);\n        float3 param_5 = _9800;\n        float2 param_6 = (_9759 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9829 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9836 = _9794 / fast::max(_9488.z, 9.9999997473787516355514526367188e-05);\n        float _9839 = _9829.x;\n        if (_9836 > _9839)\n        {\n            float _9852 = fast::max(_9829.y - (_9839 * _9839), 0.0);\n            float _9857 = _9836 - _9839;\n            float _9866 = _9852 / fast::max(_9852 + (_9857 * _9857), 9.9999999600419720025001879548654e-13);\n            w *= ((_9866 * _9866) * _9866);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9759 + float2(0.5, 10.5);\n        float2 param_8 = _9759 + float2(1.5, 10.5);\n        float2 param_9 = _9759 + float2(2.5, 10.5);\n        float2 param_10 = _9759 + float2(3.5, 10.5);\n        float2 param_11 = _9759 + float2(4.5, 10.5);\n        float2 param_12 = _9759 + float2(5.5, 10.5);\n        float2 param_13 = _9759 + float2(6.5, 10.5);\n        float2 param_14 = _9759 + float2(7.5, 10.5);\n        float2 param_15 = _9759 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9589)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9593)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9597)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9604)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9611)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9620)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9627)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9640)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9540 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9990;\n    if (_731.fa_gi.z > 0.5)\n    {\n        _9990 = _9493.x;\n    }\n    else\n    {\n        _9990 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9488.w * _9990);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _10011 = _731.fa_stereo_px.x > 0.0;\n    bool _10019;\n    if (_10011)\n    {\n        _10019 = gl_FragCoord.x >= _731.fa_stereo_px.x;\n    }\n    else\n    {\n        _10019 = _10011;\n    }\n    float4 _10020;\n    if (_10019)\n    {\n        _10020 = _731.fa_camera_pos_r;\n    }\n    else\n    {\n        _10020 = _731.fa_camera_pos;\n    }\n    float3 _10032 = fast::normalize(_10020.xyz - fa_world_pos);\n    int _10037 = int(_731.fa_gi.x + 0.5);\n    int _10042 = int(_731.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10042) && (k < 8); k++)\n    {\n        int param = _10037 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10032;\n        float3 _10067 = fa_gi_grid(param, param_1, param_2, param_3, _731, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _10072 = param_3 * left;\n        acc += (_10067 * _10072);\n        left -= _10072;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_731.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10101 = fa_gi_light(param, param_1, _731, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _10101;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _731, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_731.fa_gi_px.x > 0.5)\n    {\n        float4 _10143 = float4(fa_world_pos, 1.0);\n        float2 _10162 = float2(dot(_731.fa_ct_vpx, _10143), dot(_731.fa_ct_vpy, _10143)) / float2(fast::max(dot(_731.fa_ct_vpw, _10143), 9.9999997473787516355514526367188e-05));\n        float _10171;\n        if (_731.fa_ct_a.y > 0.5)\n        {\n            _10171 = (_10162.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10171 = 0.5 - (_10162.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_10162.x * 0.5) + 0.5, _10171) * _731.fa_ct_a.zw), int2(0), int2(_731.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_731.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _731.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _731, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_731.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _731, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_731.fa_cl_info.x) + int(_731.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _731, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _731)\n{\n    return li * ((_731.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _731) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _7039;\n    if (fa_lm.z > 0.5)\n    {\n        _7039 = 0.0;\n    }\n    else\n    {\n        _7039 = 1.0 - fast::clamp(_731.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _7050 = _7039 < 1.0;\n    bool _7056;\n    if (_7050)\n    {\n        int param = li;\n        _7056 = fa_light_baked(param, _731, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _7056 = _7050;\n    }\n    return _7056 ? _7039 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _731) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _731);\n    float3 _7278 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _7284;\n    if (fa_light_type(param_2, _731, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _7284 = fast::normalize(_7278);\n    }\n    else\n    {\n        _7284 = fast::normalize(_7278 - world_pos);\n    }\n    float3 _7299;\n    if (dot(gn, _7284) < 0.0)\n    {\n        _7299 = -gn;\n    }\n    else\n    {\n        _7299 = gn;\n    }\n    return _7299;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _917 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _930 = (c - (ru * hx)) - p;\n        float3 _936 = ru * (2.0 * hx);\n        float _942 = fast::max(dot(_936, _936), 9.9999999392252902907785028219223e-09);\n        float _946 = dot(_930, _936);\n        float t = fast::clamp((-_946) / _942, 0.0, 1.0);\n        if (_917)\n        {\n            float _961 = dot(r, _936);\n            float _967 = _942 - (_961 * _961);\n            if (abs(_967) > (9.9999997473787516355514526367188e-06 * _942))\n            {\n                t = fast::clamp(((dot(r, _930) * _961) - _946) / _967, 0.0, 1.0);\n            }\n        }\n        return (p + _930) + (_936 * t);\n    }\n    float3 q = p;\n    float _999 = dot(r, axis);\n    bool _1007;\n    if (_917)\n    {\n        _1007 = abs(_999) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1007 = _917;\n    }\n    if (_1007)\n    {\n        float _1017 = dot(c - p, axis) / _999;\n        if (_1017 > 0.0)\n        {\n            q = p + (r * _1017);\n        }\n    }\n    float3 _1030 = q - c;\n    float2 xy = float2(dot(_1030, ru), dot(_1030, uu));\n    if (shape > 0.5)\n    {\n        float _1045 = length(xy);\n        if (_1045 > hx)\n        {\n            xy *= (hx / _1045);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _681 = abs(d);\n    float _683 = _681.x;\n    float _685 = _681.y;\n    bool _686 = _683 >= _685;\n    bool _694;\n    if (_686)\n    {\n        _694 = _683 >= _681.z;\n    }\n    else\n    {\n        _694 = _686;\n    }\n    int _695;\n    if (_694)\n    {\n        _695 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _708;\n        if (_685 >= _681.z)\n        {\n            _708 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _708 = (d.z > 0.0) ? 4 : 5;\n        }\n        _695 = _708;\n    }\n    return _695;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _837 = dot(d, right);\n    float _841 = dot(d, up);\n    float _852;\n    if (((_837 * _837) + (_841 * _841)) > 1.0000000133514319600180897396058e-10)\n    {\n        _852 = precise::atan2(_841, _837) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _852 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_852 - floor(_852)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1083 = fa_light_base(param, _731);\n    bool _1087 = _731.fa_ambient.w > 4.5;\n    int param_1 = _1083;\n    float4 _1091 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1083 + 1;\n    float4 _1096 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1099 = _1096.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1109 = _1087 && (_1099 > 2.5);\n    fa_light_is_area = _1109;\n    bool _1111 = _1099 < 0.5;\n    float3 l;\n    if (_1111)\n    {\n        l = fast::normalize(_1091.xyz);\n        if (_1087)\n        {\n            int param_3 = _1083 + 6;\n            float4 _1125 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1125.z > 0.5)\n            {\n                int param_4 = _1083 + 4;\n                float4 _1135 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1083 + 5;\n                float4 _1140 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1125.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1135.xyz) * _1135.w, (-dot(world_pos, _1140.xyz)) * _1140.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1170 = _1091.xyz;\n        float3 _1172 = _1170 - world_pos;\n        float3 to_light = _1172;\n        float _1175 = length(_1172);\n        float reach = _1175;\n        bool front = true;\n        if (_1109)\n        {\n            int param_8 = _1083 + 7;\n            reach = fast::max(_1175 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1083 + 4;\n            float4 _1199 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1083 + 5;\n            float4 _1204 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1083 + 6;\n            float4 _1209 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1210 = _1209.w;\n            int param_12 = _1083 + 2;\n            float3 _1217 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1219 = _1210 > 1.5;\n            bool _1227;\n            if (!_1219)\n            {\n                _1227 = dot(_1217, to_light) < 0.0;\n            }\n            else\n            {\n                _1227 = _1219;\n            }\n            front = _1227;\n            float3 r = float3(0.0);\n            bool _1234 = _731.fa_stereo_px.x > 0.0;\n            bool _1245;\n            if (_1234)\n            {\n                _1245 = gl_FragCoord.x >= _731.fa_stereo_px.x;\n            }\n            else\n            {\n                _1245 = _1234;\n            }\n            float4 _1246;\n            if (_1245)\n            {\n                _1246 = _731.fa_camera_pos_r;\n            }\n            else\n            {\n                _1246 = _731.fa_camera_pos;\n            }\n            float3 _1259 = _1246.xyz - world_pos;\n            bool _1263 = dot(n, n) > 0.5;\n            bool _1271;\n            if (_1263)\n            {\n                _1271 = dot(_1259, _1259) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1271 = _1263;\n            }\n            if (_1271)\n            {\n                r = reflect(-fast::normalize(_1259), fast::normalize(n));\n            }\n            float3 param_13 = _1170;\n            float3 param_14 = _1217;\n            float3 param_15 = _1199.xyz;\n            float3 param_16 = _1204.xyz;\n            float param_17 = _1199.w;\n            float param_18 = _1204.w;\n            float param_19 = _1210;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1307 = length(to_light);\n        dist = _1307;\n        l = to_light / float3(fast::max(_1307, 9.9999997473787516355514526367188e-05));\n        float _1321 = reach / fast::max(_1091.w, 0.001000000047497451305389404296875);\n        float _1327 = fast::clamp(1.0 - (_1321 * _1321), 0.0, 1.0);\n        float _1329;\n        if (front)\n        {\n            _1329 = _1327 * _1327;\n        }\n        else\n        {\n            _1329 = 0.0;\n        }\n        atten = _1329;\n        bool _1340 = _1099 < 2.5;\n        if ((_1099 > 1.5) && _1340)\n        {\n            int param_22 = _1083 + 2;\n            float4 _1348 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1358 = _1348.w;\n            int param_23 = _1083 + 3;\n            float4 _1363 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1364 = _1363.x;\n            float cos_inner = _1364;\n            if (_1364 > 1.5)\n            {\n                cos_inner = mix(_1358, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1358, cos_inner, dot(-l, fast::normalize(_1348.xyz)));\n        }\n        if (_1087 && (_1099 < 1.5))\n        {\n            int param_24 = _1083 + 6;\n            float4 _1388 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1388.z > 0.5)\n            {\n                float3 _1396 = -to_light;\n                int param_25 = _1083 + 4;\n                int param_26 = _1083 + 5;\n                float3 _1410 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1414 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1423 = float3(dot(_1396, _1410), dot(_1396, _1414), dot(_1396, cross(_1410, _1414)));\n                float3 param_27 = _1423;\n                int _1427 = fa_cube_face(param_27);\n                int param_28 = _1427;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1454 = float2(dot(_1423, cross(param_29, param_30)), dot(_1423, param_30)) / float2(fast::max(dot(_1423, param_29), 9.9999997473787516355514526367188e-05));\n                int _1458 = _1427 / 3;\n                float2 param_31 = _1388.xy + (float2(float(_1427 - (_1458 * 3)), float(_1458)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1454.x), 0.5 - (0.5 * _1454.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1083 + 7;\n            float4 _1488 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1488.z > 0.5)\n            {\n                int param_34 = _1083 + 2;\n                int param_35 = _1083 + 4;\n                int param_36 = _1083 + 5;\n                float2 param_37 = _1488.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1087 && _1340)\n            {\n                int param_42 = _1083 + 6;\n                float4 _1535 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1083 + 7;\n                float4 _1540 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1543 = _1535.z > 0.5;\n                bool _1550;\n                if (!_1543)\n                {\n                    _1550 = _1540.z > 0.5;\n                }\n                else\n                {\n                    _1550 = _1543;\n                }\n                if (_1550)\n                {\n                    int param_44 = _1083 + 2;\n                    float4 _1557 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1561 = fast::normalize(_1557.xyz);\n                    int param_45 = _1083 + 4;\n                    float4 _1566 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1083 + 5;\n                    float4 _1571 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1543)\n                    {\n                        float3 _1579 = -to_light;\n                        float _1586 = _1557.w;\n                        float _1602 = 0.5 / fast::max(dot(_1579, _1561) * (sqrt(fast::max(1.0 - (_1586 * _1586), 0.0)) / fast::max(_1586, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1535.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1579, _1566.xyz) * _1602), 0.5 - (dot(_1579, _1571.xyz) * _1602));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1540.z > 0.5)\n                    {\n                        float2 param_49 = _1540.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1561;\n                        float3 param_52 = _1566.xyz;\n                        float3 param_53 = _1571.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11533 = _1096.xyz * atten;\n    if (_1087)\n    {\n        _11533 *= fa_light_tint;\n    }\n    int _1671;\n    if (_1111)\n    {\n        _1671 = 0;\n    }\n    else\n    {\n        _1671 = ((_1099 > 1.5) && (_1099 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11533, atten, 1.0, dist, _1671 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2425)\n{\n    float _2415;\n    if (i == 0)\n    {\n        _2415 = _2425.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2431;\n        if (i == 1)\n        {\n            _2431 = _2425.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2439;\n            if (i == 2)\n            {\n                _2439 = _2425.fa_shadow_split.z;\n            }\n            else\n            {\n                _2439 = _2425.fa_shadow_split.w;\n            }\n            _2431 = _2439;\n        }\n        _2415 = _2431;\n    }\n    return _2415;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2472 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2476;\n    if (conv.x < 0.5)\n    {\n        _2476 = _2472;\n    }\n    else\n    {\n        _2476 = (conv.y * conv.z) / (conv.z - (_2472 * (conv.z - conv.y)));\n    }\n    return _2476;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _731, thread float4& gl_FragCoord)\n{\n    float _2376;\n    if (gl_FragCoord.x >= _731.fa_stereo_px.x)\n    {\n        _2376 = _731.fa_stereo_px.x;\n    }\n    else\n    {\n        _2376 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2376, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _731, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2425, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2522 = fa_shadow_noise(_731, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2528 = float2(cos(_2522), sin(_2522));\n    float2 dir = _2528;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2537;\n        if (k < 0.0)\n        {\n            _2537 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2537 = k;\n        }\n        float _2556 = fast::clamp((_2537 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2575 = sqrt((float(i) + 0.5) * 0.0625) * _2556;\n            float2 param_3 = uv + (dir * (_2425.fa_shadow_bias.zw * _2575));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2589 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2589 < (zr - (_2575 * plane)))\n            {\n                sum += _2589;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2617 = sum / cnt;\n        float _2627;\n        if (k < 0.0)\n        {\n            _2627 = (-k) / fast::max(_2617, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2627 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2617, 0.0) * unit) * _2627) / texel_m, 1.5, 16.0);\n        dir = _2528;\n    }\n    float lit = 0.0;\n    int _2653 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2653; i_1++)\n    {\n        float _2672 = sqrt((float(i_1) + 0.5) / float(_2653)) * radius;\n        float2 param_7 = uv + (dir * (_2425.fa_shadow_bias.zw * _2672));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2672 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2653);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _731, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2425, texture2d<float> fa_shadow_tex)\n{\n    float _2718 = fast::max(_2425.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2723 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2729 = sqrt(1.0 - (_2723 * _2723));\n    float _2737 = fast::min(_2729 / fast::max(_2723, 0.20000000298023223876953125), 4.0);\n    float _2742;\n    if (_2425.fa_shadow_bias.y > 0.0)\n    {\n        _2742 = _2425.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2742 = 1.5 * _2425.fa_shadow_info[ci].x;\n    }\n    float4 _2767 = _2425.fa_shadow_mat[ci] * float4(world + (n * (_2742 * _2729)), 1.0);\n    float _2774 = _2767.x;\n    bool _2777 = _2774 < _2425.fa_shadow_rect[ci].x;\n    bool _2786;\n    if (!_2777)\n    {\n        _2786 = _2774 > _2425.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2786 = _2777;\n    }\n    bool _2795;\n    if (!_2786)\n    {\n        _2795 = _2767.y < _2425.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2795 = _2786;\n    }\n    bool _2804;\n    if (!_2795)\n    {\n        _2804 = _2767.y > _2425.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2804 = _2795;\n    }\n    bool _2811;\n    if (!_2804)\n    {\n        _2811 = _2767.z > 1.0;\n    }\n    else\n    {\n        _2811 = _2804;\n    }\n    if (_2811)\n    {\n        return -1.0;\n    }\n    float _2819;\n    if (_2425.fa_shadow_bias.x > 0.0)\n    {\n        _2819 = _2425.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2819 = 1.5 * _2425.fa_shadow_info[ci].x;\n    }\n    float2 param = _2767.xy;\n    float4 param_1 = _2425.fa_shadow_rect[ci];\n    float param_2 = _2767.z - ((_2819 * (1.0 + (0.5 * _2737))) / _2718);\n    float param_3 = _2425.fa_shadow_info[ci].x;\n    float param_4 = _2718;\n    float param_5 = _2718 * 0.25;\n    float param_6 = ((_2425.fa_shadow_info[ci].x * fast::min(_2737, 3.0)) * 0.5) / _2718;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2425.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2425.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _731, fa_shadow_smp, gl_FragCoord, _2425, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _731, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2425, texture2d<float> fa_shadow_tex)\n{\n    if (_731.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3197 = int(_2425.fa_shadow_cfg.x + 0.5);\n    if (_3197 < 1)\n    {\n        return 1.0;\n    }\n    float _3212 = dot(world - _2425.fa_shadow_eye.xyz, _2425.fa_shadow_fwd.xyz);\n    int param = _3197 - 1;\n    if (_3212 > fa_shadow_split_at(param, _2425))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3224 = _3197 > 1;\n    bool _3231;\n    if (_3224)\n    {\n        _3231 = _3212 > _2425.fa_shadow_split.x;\n    }\n    else\n    {\n        _3231 = _3224;\n    }\n    if (_3231)\n    {\n        ci = 1;\n    }\n    bool _3235 = _3197 > 2;\n    bool _3242;\n    if (_3235)\n    {\n        _3242 = _3212 > _2425.fa_shadow_split.y;\n    }\n    else\n    {\n        _3242 = _3235;\n    }\n    if (_3242)\n    {\n        ci = 2;\n    }\n    bool _3246 = _3197 > 3;\n    bool _3253;\n    if (_3246)\n    {\n        _3253 = _3212 > _2425.fa_shadow_split.z;\n    }\n    else\n    {\n        _3253 = _3246;\n    }\n    if (_3253)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3264 = min(_3197, 4);\n    float _3305;\n    for (int c = ci; c < _3264; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3284 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _731, fa_shadow_smp, gl_FragCoord, _2425, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3284;\n            break;\n        }\n        if (_3284 < 0.0)\n        {\n            continue;\n        }\n        s = _3284;\n        ci = c;\n        if (_2425.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3305 = fa_shadow_split_at(param_5, _2425);\n            }\n            else\n            {\n                _3305 = _2425.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3324 = _2425.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2425) - _3305, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3212 - (fa_shadow_split_at(param_7, _2425) - _3324)) / _3324, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3356;\n        if ((ci + 1) < _3197)\n        {\n            _3356 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3356 = 1.0;\n        }\n        s = mix(s, _3356, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _731, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2425, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _3482 = _731.fa_ct_b.y > 0.5;\n    bool _3488;\n    if (_3482)\n    {\n        _3488 = _731.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3488 = _3482;\n    }\n    if (_3488)\n    {\n        float _3502 = dot(_731.fa_ct_fwd.xyz, fa_world_pos) + _731.fa_ct_fwd.w;\n        float4 _3510 = float4(fa_world_pos, 1.0);\n        float _3516 = dot(_731.fa_ct_vpw, _3510);\n        if (_3516 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3535 = float2(dot(_731.fa_ct_vpx, _3510), dot(_731.fa_ct_vpy, _3510)) / float2(_3516);\n            float _3540 = (_3535.x * 0.5) + 0.5;\n            float _3544;\n            if (_731.fa_ct_a.y > 0.5)\n            {\n                _3544 = (_3535.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3544 = 0.5 - (_3535.y * 0.5);\n            }\n            bool _3560 = _3540 >= 0.0;\n            bool _3566;\n            if (_3560)\n            {\n                _3566 = _3540 < 1.0;\n            }\n            else\n            {\n                _3566 = _3560;\n            }\n            bool _3572;\n            if (_3566)\n            {\n                _3572 = _3544 >= 0.0;\n            }\n            else\n            {\n                _3572 = _3566;\n            }\n            bool _3578;\n            if (_3572)\n            {\n                _3578 = _3544 < 1.0;\n            }\n            else\n            {\n                _3578 = _3572;\n            }\n            if (_3578)\n            {\n                int2 _3594 = clamp(int2(float2(_3540, _3544) * _731.fa_ct_a.zw), int2(0), int2(_731.fa_ct_a.zw) - int2(1));\n                float4 _3602 = fa_screen_tex.read(uint2(_3594), 0);\n                bool _3605 = _3602.w > 0.5;\n                bool _3621;\n                if (_3605)\n                {\n                    _3621 = abs(_3502 - _3602.x) <= (((0.00200000009499490261077880859375 * _3502) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3621 = _3605;\n                }\n                if (_3621)\n                {\n                    rt_hit = true;\n                    rt_vis = _3602.y;\n                    if (_731.fa_ct_b.y > 1.5)\n                    {\n                        float4 _3641 = fa_screen_tex.read(uint2((_3594 + int2(int(_731.fa_ct_a.z), 0))), 0);\n                        float _3642 = _3641.x;\n                        if (_3642 < 16777214.0)\n                        {\n                            float param = _3642;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3655 = _731.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _3655)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3, _731, fa_shadow_smp, gl_FragCoord, _2425, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3673;\n        if (_3655)\n        {\n            _3673 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3673 = rt_vis;\n        }\n        return _3673;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _3691 = clamp(p, int2(0), size - int2(1));\n    float4 _3698 = fa_screen_tex.read(uint2(_3691), 0);\n    bool _3701 = _3698.w > 0.5;\n    bool _3711;\n    if (_3701)\n    {\n        _3711 = abs(d - _3698.x) <= tol;\n    }\n    else\n    {\n        _3711 = _3701;\n    }\n    if (_3711)\n    {\n        best = fast::min(best, mod(floor(_3698.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3691;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2425, texture2d<float> fa_shadow_tex)\n{\n    bool _2877 = _731.fa_pbr.z < 0.5;\n    bool _2884;\n    if (!_2877)\n    {\n        _2884 = _2425.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2884 = _2877;\n    }\n    if (_2884)\n    {\n        return 1.0;\n    }\n    int param = (int(_2425.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2897 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2898 = _2897.x;\n    if (_2898 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2907 = int(_2898 + 0.5);\n    int param_1 = _2907;\n    float4 _2911 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2907 + 1;\n    float4 _2916 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2919 = _2911.y;\n    if (_2919 > 0.0)\n    {\n        float _2936 = 1.0 - smoothstep(0.75 * _2919, _2919, length(world - _2425.fa_shadow_eye.xyz));\n        fade = _2936;\n        if (_2936 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2911.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2960 = (_2907 + 2) + (face * 6);\n    int param_4 = _2960;\n    int param_5 = _2960 + 1;\n    int param_6 = _2960 + 3;\n    float4 _2974 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2960 + 4;\n    float4 _2979 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2960 + 5;\n    float4 _2984 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2996 = _2984.x * fast::max(dot(_2974, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3001 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3024 = fast::clamp(dot(n, _2974.xyz), -1.0, 1.0);\n    float _3043 = fast::min(sqrt(1.0 - (_3024 * _3024)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2974, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3046 = _2916.y;\n    float _3048;\n    if (_3046 > 0.0)\n    {\n        _3048 = _3046;\n    }\n    else\n    {\n        _3048 = 1.5 * _2996;\n    }\n    float4 _3068 = float4(world + (n * (_3048 * sqrt(1.0 - (_3001 * _3001)))), 1.0);\n    float _3072 = dot(_2974, _3068);\n    float _3075 = _2984.y;\n    if (_3072 < _3075)\n    {\n        return 1.0;\n    }\n    float2 _3090 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3068), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3068)) / float2(_3072);\n    float _3092 = _3090.x;\n    bool _3095 = _3092 < _2979.x;\n    bool _3104;\n    if (!_3095)\n    {\n        _3104 = _3092 > _2979.z;\n    }\n    else\n    {\n        _3104 = _3095;\n    }\n    bool _3113;\n    if (!_3104)\n    {\n        _3113 = _3090.y < _2979.y;\n    }\n    else\n    {\n        _3113 = _3104;\n    }\n    bool _3122;\n    if (!_3113)\n    {\n        _3122 = _3090.y > _2979.w;\n    }\n    else\n    {\n        _3122 = _3113;\n    }\n    if (_3122)\n    {\n        return 1.0;\n    }\n    float _3128 = _2916.x;\n    float _3130;\n    if (_3128 > 0.0)\n    {\n        _3130 = _3128;\n    }\n    else\n    {\n        _3130 = 1.5 * _2996;\n    }\n    float2 param_9 = _3090;\n    float4 param_10 = _2979;\n    float param_11 = _3072 - (_3130 * (1.0 + (0.5 * _3043)));\n    float param_12 = _2996;\n    float param_13 = 1.0;\n    float param_14 = _2984.z * 0.25;\n    float param_15 = (_2996 * fast::min(_3043, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3075, _2984.z);\n    int param_17 = int(_2911.z + 0.5);\n    float param_18 = _2911.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _731, fa_shadow_smp, gl_FragCoord, _2425, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2425, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _3731 = _731.fa_ct_b.w > 0.5;\n    bool _3737;\n    if (_3731)\n    {\n        _3737 = _731.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3737 = _3731;\n    }\n    bool _3743;\n    if (_3737)\n    {\n        _3743 = _2425.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3743 = _3737;\n    }\n    if (_3743)\n    {\n        int param = (int(_2425.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3755 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3756 = _3755.z;\n        if (_3756 > 0.5)\n        {\n            traced = true;\n            float _3769 = dot(_731.fa_ct_fwd.xyz, world) + _731.fa_ct_fwd.w;\n            float _3775 = ((0.00200000009499490261077880859375 * _3769) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3781 = float4(world, 1.0);\n            float _3786 = dot(_731.fa_ct_vpw, _3781);\n            if (_3786 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3803 = float2(dot(_731.fa_ct_vpx, _3781), dot(_731.fa_ct_vpy, _3781)) / float2(_3786);\n                float _3808 = (_3803.x * 0.5) + 0.5;\n                float _3812;\n                if (_731.fa_ct_a.y > 0.5)\n                {\n                    _3812 = (_3803.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3812 = 0.5 - (_3803.y * 0.5);\n                }\n                bool _3828 = _3808 >= 0.0;\n                bool _3834;\n                if (_3828)\n                {\n                    _3834 = _3808 < 1.0;\n                }\n                else\n                {\n                    _3834 = _3828;\n                }\n                bool _3840;\n                if (_3834)\n                {\n                    _3840 = _3812 >= 0.0;\n                }\n                else\n                {\n                    _3840 = _3834;\n                }\n                bool _3846;\n                if (_3840)\n                {\n                    _3846 = _3812 < 1.0;\n                }\n                else\n                {\n                    _3846 = _3840;\n                }\n                if (_3846)\n                {\n                    int2 _3853 = int2(_731.fa_ct_a.zw);\n                    int2 _3864 = clamp(int2(float2(_3808, _3812) * _731.fa_ct_a.zw), int2(0), _3853 - int2(1));\n                    bool _3867 = _3756 < 1.5;\n                    float _3868;\n                    if (_3867)\n                    {\n                        _3868 = 1.0;\n                    }\n                    else\n                    {\n                        _3868 = (_3756 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3882 = fa_screen_tex.read(uint2(_3864), 0);\n                    bool _3885 = _3882.w > 0.5;\n                    bool _3895;\n                    if (_3885)\n                    {\n                        _3895 = abs(_3769 - _3882.x) <= _3775;\n                    }\n                    else\n                    {\n                        _3895 = _3885;\n                    }\n                    if (_3895)\n                    {\n                        best = mod(floor(_3882.z / _3868), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _3864;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3864 + int2(-1);\n                        int2 param_2 = _3853;\n                        float param_3 = _3769;\n                        float param_4 = _3775;\n                        float param_5 = _3868;\n                        float param_6 = best;\n                        float _3922 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3922;\n                        int2 param_7 = _3864 + int2(0, -1);\n                        int2 param_8 = _3853;\n                        float param_9 = _3769;\n                        float param_10 = _3775;\n                        float param_11 = _3868;\n                        float param_12 = _3922;\n                        float _3937 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3937;\n                        int2 param_13 = _3864 + int2(1, -1);\n                        int2 param_14 = _3853;\n                        float param_15 = _3769;\n                        float param_16 = _3775;\n                        float param_17 = _3868;\n                        float param_18 = _3937;\n                        float _3952 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3952;\n                        int2 param_19 = _3864 + int2(-1, 0);\n                        int2 param_20 = _3853;\n                        float param_21 = _3769;\n                        float param_22 = _3775;\n                        float param_23 = _3868;\n                        float param_24 = _3952;\n                        float _3967 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3967;\n                        int2 param_25 = _3864 + int2(1, 0);\n                        int2 param_26 = _3853;\n                        float param_27 = _3769;\n                        float param_28 = _3775;\n                        float param_29 = _3868;\n                        float param_30 = _3967;\n                        float _3982 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3982;\n                        int2 param_31 = _3864 + int2(-1, 1);\n                        int2 param_32 = _3853;\n                        float param_33 = _3769;\n                        float param_34 = _3775;\n                        float param_35 = _3868;\n                        float param_36 = _3982;\n                        float _3997 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3997;\n                        int2 param_37 = _3864 + int2(0, 1);\n                        int2 param_38 = _3853;\n                        float param_39 = _3769;\n                        float param_40 = _3775;\n                        float param_41 = _3868;\n                        float param_42 = _3997;\n                        float _4012 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4012;\n                        int2 param_43 = _3864 + int2(1);\n                        int2 param_44 = _3853;\n                        float param_45 = _3769;\n                        float param_46 = _3775;\n                        float param_47 = _3868;\n                        float param_48 = _4012;\n                        float _4027 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4027;\n                    }\n                    if ((_731.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _4046 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_3853.x, 0))), 0);\n                        float _4050;\n                        if (_3867)\n                        {\n                            _4050 = _4046.y;\n                        }\n                        else\n                        {\n                            float _4058;\n                            if (_3756 < 2.5)\n                            {\n                                _4058 = _4046.z;\n                            }\n                            else\n                            {\n                                _4058 = _4046.w;\n                            }\n                            _4050 = _4058;\n                        }\n                        if (_4050 < 16777214.0)\n                        {\n                            float param_49 = _4050;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4077 = !traced;\n    bool _4084;\n    if (!_4077)\n    {\n        _4084 = _731.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4084 = _4077;\n    }\n    if (_4084)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, _731, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2425, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2425, texture2d<float> fa_screen_tex)\n{\n    bool _6236 = _731.fa_ct_a.x < 0.5;\n    bool _6243;\n    if (!_6236)\n    {\n        _6243 = _2425.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6243 = _6236;\n    }\n    if (_6243)\n    {\n        return 1.0;\n    }\n    int param = (int(_2425.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6256 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6257 = _6256.y;\n    float len = _6257;\n    if (_6257 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6267 = _731.fa_stereo_px.x > 0.0;\n    bool _6275;\n    if (_6267)\n    {\n        _6275 = gl_FragCoord.x >= _731.fa_stereo_px.x;\n    }\n    else\n    {\n        _6275 = _6267;\n    }\n    float4 _6276;\n    if (_6275)\n    {\n        _6276 = _731.fa_camera_pos_r;\n    }\n    else\n    {\n        _6276 = _731.fa_camera_pos;\n    }\n    float _6287 = length(world - _6276.xyz);\n    float _6296 = 1.0 - smoothstep(0.5 * _731.fa_ct_b.x, _731.fa_ct_b.x, _6287);\n    if (_6296 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6302 = len;\n    float _6305 = fast::min(_6302, 0.89999997615814208984375 * dist);\n    len = _6305;\n    float _6310 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6287);\n    float _6315 = _6310 + (0.5 * _6305);\n    float3 _6321 = world + (gn * _6310);\n    float _6323 = fa_shadow_noise(_731, gl_FragCoord);\n    float occ = 0.0;\n    float _6384;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6338 = (float(k) + _6323) * 0.083333335816860198974609375;\n        float3 _6346 = _6321 + (l * (_6338 * len));\n        float4 _6352 = float4(_6346, 1.0);\n        float _6357 = dot(_731.fa_ct_vpw, _6352);\n        if (_6357 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6375 = float2(dot(_731.fa_ct_vpx, _6352), dot(_731.fa_ct_vpy, _6352)) / float2(_6357);\n        float _6379 = _6375.x * 0.5;\n        float _6380 = _6379 + 0.5;\n        if (_731.fa_ct_a.y > 0.5)\n        {\n            _6384 = (_6375.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6384 = 0.5 - (_6375.y * 0.5);\n        }\n        bool _6400 = _6380 < 0.0;\n        bool _6407;\n        if (!_6400)\n        {\n            _6407 = _6380 >= 1.0;\n        }\n        else\n        {\n            _6407 = _6400;\n        }\n        bool _6414;\n        if (!_6407)\n        {\n            _6414 = _6384 < 0.0;\n        }\n        else\n        {\n            _6414 = _6407;\n        }\n        bool _6421;\n        if (!_6414)\n        {\n            _6421 = _6384 >= 1.0;\n        }\n        else\n        {\n            _6421 = _6414;\n        }\n        if (_6421)\n        {\n            break;\n        }\n        float4 _6445 = fa_screen_tex.read(uint2(clamp(int2(float2(_6380, _6384) * _731.fa_ct_a.zw), int2(0), int2(_731.fa_ct_a.zw) - int2(1))), 0);\n        if (_6445.w < 0.5)\n        {\n            continue;\n        }\n        float _6463 = (dot(_731.fa_ct_fwd.xyz, _6346) + _731.fa_ct_fwd.w) - _6445.x;\n        if ((_6463 > _6310) && (_6463 < _6315))\n        {\n            occ = fast::max(occ, (1.0 - (_6338 * _6338)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6380, 0.5 - _6379), fast::min(_6384, 1.0 - _6384))));\n        }\n    }\n    return 1.0 - (occ * _6296);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2425, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7124 = fa_baked_keep(param, _731, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7124 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _731, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7150 = fa_light_sample_n(param_2, param_3, param_4, _731, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _11616 = _7150.color;\n    float _11617 = _7150.attenuation;\n    float _11618 = _7150.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _7153 = _7150.type == 0;\n    if (_7153 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7150.direction;\n        float _7164 = fa_shadow_factor(param_5, param_6, fa_rt_slope, fa_rt_tint, _731, fa_shadow_smp, gl_FragCoord, _2425, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11618 = _7164;\n        _11616 = (_11616 * _7164) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7177 = _7150.type != 0;\n        bool _7183;\n        if (_7177)\n        {\n            _7183 = _11617 > 0.0;\n        }\n        else\n        {\n            _7183 = _7177;\n        }\n        if (_7183)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _731);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7150.direction;\n            float _7202 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _731, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2425, fa_shadow_tex, fa_screen_tex);\n            _11618 = _7202;\n            _11616 = (_11616 * _7202) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7217 = _731.fa_ct_a.x > 0.5;\n    bool _7223;\n    if (_7217)\n    {\n        _7223 = _11617 > 0.0;\n    }\n    else\n    {\n        _7223 = _7217;\n    }\n    if (_7223)\n    {\n        float _7230;\n        if (_7153)\n        {\n            _7230 = 1000000000.0;\n        }\n        else\n        {\n            _7230 = _7150._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7150.direction;\n        float param_18 = _7230;\n        float _7248 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _731, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2425, fa_screen_tex);\n        _11618 *= _7248;\n        _11616 *= _7248;\n    }\n    float _7261 = _11617;\n    float _7262 = _7261 * _7124;\n    _11617 = _7262;\n    float3 _7266 = _11616;\n    float3 _7267 = _7266 * _7124;\n    _11616 = _7267;\n    return LightSample{ _7150.direction, _7267, _7262, _11618, _7150._distance, _7150.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7338 = v - (n * dot(v, n));\n    float3 t = _7338;\n    float _7342 = dot(_7338, _7338);\n    float l2 = _7342;\n    if (_7342 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7352;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7352 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7352 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7352;\n        l2 = dot(_7352, _7352);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7739;\n    if ((j == 0) || (j == 7))\n    {\n        _7739 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7749;\n        if ((j == 3) || (j == 4))\n        {\n            _7749 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7749 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7739 = _7749;\n    }\n    float _7770;\n    if ((j == 1) || (j == 2))\n    {\n        _7770 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7779;\n        if ((j == 5) || (j == 6))\n        {\n            _7779 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7779 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7770 = _7779;\n    }\n    return (pc + (ex * _7739)) + (ey * _7770);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7387 = dot(a, a);\n    float _7391 = dot(b, b);\n    if ((_7387 < 1.0000000195414813782625560981111e-24) || (_7391 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7405 = a * rsqrt(_7387);\n    float3 _7410 = b * rsqrt(_7391);\n    float _7414 = dot(_7405, _7410);\n    float _7417 = abs(_7414);\n    float g = (((((((((((0.0416471660137176513671875 * _7417) - 0.1924748718738555908203125) * _7417) + 0.4179156124591827392578125) * _7417) - 0.616057217121124267578125) * _7417) + 0.777722418308258056640625) * _7417) - 0.999542415142059326171875) * _7417) + 1.570791721343994140625;\n    if (_7414 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7414 * _7414), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7405, _7410) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7474 = a.z > 0.0;\n    bool _7478 = b.z > 0.0;\n    if (_7474 && _7478)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7474 != _7478)\n        {\n            float3 _7513 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7513.z = 0.0;\n            if (_7474)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7513;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7513;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7513;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7513;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7562 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7588 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7614 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7640 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7562;\n    float3 param_1 = _7588;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7588;\n    float3 param_7 = _7614;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7614;\n    float3 param_13 = _7640;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7640;\n    float3 param_19 = _7562;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7808 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7826;\n    for (int k = 0; k < (2 * _7808); k++)\n    {\n        bool _7823 = k >= _7808;\n        if (_7823)\n        {\n            _7826 = k - _7808;\n        }\n        else\n        {\n            _7826 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7808 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7872 = 2 * _7826;\n            int param_4 = _7872 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7872 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7872 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7823));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7920 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7823)\n        {\n            float2 _11891 = sum;\n            _11891.y = _11891.y + _7920;\n            sum = _11891;\n        }\n        else\n        {\n            float2 _11894 = sum;\n            _11894.x = _11894.x + _7920;\n            sum = _11894;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7944 = fa_light_base(param, _731);\n    int param_1 = _7944;\n    int param_2 = _7944 + 1;\n    int param_3 = _7944 + 2;\n    int param_4 = _7944 + 4;\n    float4 _7966 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7944 + 5;\n    float4 _7971 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7944 + 6;\n    float4 _7976 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7977 = _7976.w;\n    float3 _7982 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7984 = _7977 < 1.5;\n    bool _7991;\n    if (_7984)\n    {\n        _7991 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7982) >= 0.0;\n    }\n    else\n    {\n        _7991 = _7984;\n    }\n    if (_7991)\n    {\n        return float3(0.0);\n    }\n    bool _8000 = (_7977 > 0.5) && _7984;\n    float _8004 = _8000 ? 1.0539000034332275390625 : 1.0;\n    float3 _8007 = _7966.xyz;\n    float _8009 = _7966.w;\n    float3 _8015 = _7971.xyz;\n    float _8017 = _7971.w;\n    float3 up = _8015 * (_8017 * _8004);\n    float _8023;\n    if (_8000)\n    {\n        _8023 = (3.1415927410125732421875 * _8009) * _8009;\n    }\n    else\n    {\n        _8023 = (4.0 * _8009) * _8017;\n    }\n    if (_7977 > 1.5)\n    {\n        float3 _8049 = cross(_8007, -_7982);\n        float3 perp = _8049;\n        float _8053 = dot(_8049, _8049);\n        float3 _8056;\n        if (_8053 > 1.0000000133514319600180897396058e-10)\n        {\n            _8056 = perp * rsqrt(_8053);\n        }\n        else\n        {\n            _8056 = _8015;\n        }\n        perp = _8056;\n        up = _8056 * _8017;\n    }\n    float _8077 = fast::max(_8023, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8087 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8087;\n    float3 param_10 = n;\n    float3 param_11 = _7982;\n    float3 param_12 = _8087;\n    float3 param_13 = n;\n    float3 param_14 = _8007 * (_8009 * _8004);\n    float3 param_15 = _8087;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8118 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _8118;\n    float2 param_21 = _8118 + float2(64.0, 0.0);\n    float4 _8128 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7977;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8140 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8140.x) + (((f0 * _8128.x) + ((float3(f90) - f0) * _8128.y)) * _8140.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7982, _7982)) + _8077) / _8077) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _731) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5847 = 1.0 / alpha;\n    return ((2.0 + _5847) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5847)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5882 = fast::max(dot(L.nc, l), 0.0);\n    float _5888 = fast::max(dot(L.nc, h), 0.0);\n    float _5897 = ((_5888 * _5888) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5897) * _5897)) * (0.5 / fast::max(mix((2.0 * _5882) * L.coat_ndv, _5882 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5882)) * _5882;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _731, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8177;\n    if (bool(L.sheen_on))\n    {\n        _8177 = L.sheen_scale;\n    }\n    else\n    {\n        _8177 = 1.0;\n    }\n    float3 result = base * (L.keep * _8177);\n    float3 _8190 = fast::normalize(l + v);\n    int param = li;\n    float3 _8201 = fa_light_rgb(param, _731, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8210 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8190), 0.0);\n        float param_3 = _8210;\n        float param_4 = ndv;\n        result += ((L.sheen * _8201) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8210)) * _8210) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8190;\n        float param_8 = fast::max(dot(v, _8190), 0.0);\n        result += (_8201 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5750 = tdh / at;\n    float _5754 = bdh / ab;\n    float _5766 = ((_5750 * _5750) + (_5754 * _5754)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5766) * _5766);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5950 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5954 = fast::max(_5950 * 0.25, 1.0);\n    float _5976 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5980 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5976) * powr(sqrt(fast::max(1.0 - (_5976 * _5976), 0.0)), _5950)) * (_5950 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5980) * powr(sqrt(fast::max(1.0 - (_5980 * _5980), 0.0)), _5954)) * (_5954 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _6027 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _6040 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6106 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6106) * _6106);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_6040 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6027);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6040;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6040 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6027, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6027));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _5012 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5015 = _5012.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_5015 * _5015, exp2((-9.27999973297119140625) * ndv)) * _5015) + _5012.y)) + _5012.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4443 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4450 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4457 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4463 = dot(bx.xyz, d);\n    float _4467 = dot(by.xyz, d);\n    float _4471 = dot(bz.xyz, d);\n    float _4477;\n    if (_4463 > 9.9999999747524270787835121154785e-07)\n    {\n        _4477 = (1.0 - _4443) / _4463;\n    }\n    else\n    {\n        float _4491;\n        if (_4463 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4491 = ((-1.0) - _4443) / _4463;\n        }\n        else\n        {\n            _4491 = 1000000015047466219876688855040.0;\n        }\n        _4477 = _4491;\n    }\n    float tx = _4477;\n    float _4508;\n    if (_4467 > 9.9999999747524270787835121154785e-07)\n    {\n        _4508 = (1.0 - _4450) / _4467;\n    }\n    else\n    {\n        float _4521;\n        if (_4467 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4521 = ((-1.0) - _4450) / _4467;\n        }\n        else\n        {\n            _4521 = 1000000015047466219876688855040.0;\n        }\n        _4508 = _4521;\n    }\n    float ty = _4508;\n    float _4537;\n    if (_4471 > 9.9999999747524270787835121154785e-07)\n    {\n        _4537 = (1.0 - _4457) / _4471;\n    }\n    else\n    {\n        float _4550;\n        if (_4471 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4550 = ((-1.0) - _4457) / _4471;\n        }\n        else\n        {\n            _4550 = 1000000015047466219876688855040.0;\n        }\n        _4537 = _4550;\n    }\n    float _4562 = tx;\n    float _4565 = (_4562 > 0.0) ? _4562 : 1000000015047466219876688855040.0;\n    tx = _4565;\n    float _4566 = ty;\n    float _4569 = (_4566 > 0.0) ? _4566 : 1000000015047466219876688855040.0;\n    ty = _4569;\n    float _4579 = fast::min(_4565, fast::min(_4569, (_4537 > 0.0) ? _4537 : 1000000015047466219876688855040.0));\n    if (_4579 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4595 = (fa_world_pos + (d * _4579)) - posw.xyz;\n    float3 _4600;\n    if (dot(_4595, _4595) > 1.0000000133514319600180897396058e-10)\n    {\n        _4600 = fast::normalize(_4595);\n    }\n    else\n    {\n        _4600 = d;\n    }\n    return _4600;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4275;\n    if (lv == 0)\n    {\n        _4275 = 0.0;\n    }\n    else\n    {\n        _4275 = res + 2.0;\n    }\n    float _4285;\n    if (lv == 0)\n    {\n        _4285 = 0.0;\n    }\n    else\n    {\n        _4285 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4275, _4285)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4331;\n    if (res > 64.5)\n    {\n        _4331 = 5.0;\n    }\n    else\n    {\n        _4331 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4346 = fast::clamp(rough, 0.0, 1.0) * (_4331 - 1.0);\n    int _4353 = int(fast::min(floor(_4346), _4331 - 2.0));\n    float _4358 = _4346 - float(_4353);\n    float3 param = d;\n    float2 _4362 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4353;\n    float2 param_4 = _4362;\n    float3 _4372 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4358 < 0.00200000009499490261077880859375)\n    {\n        return _4372;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4353 + 1;\n    float2 param_8 = _4362;\n    return mix(_4372, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4358));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _731, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4626 = (1.0 - _731.fa_rpa_tile.w) - _731.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4630 = _4626 > 0.0005000000237487256526947021484375;\n    bool _4637;\n    if (_4630)\n    {\n        _4637 = _731.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4637 = _4630;\n    }\n    if (_4637)\n    {\n        float _4643 = rough * rough;\n        float _4674 = 0.60000002384185791015625 * _4643;\n        outc = mix(mix(_731.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_731.fa_env_horizon.xyz, _731.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4643)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4674, 0.0500000007450580596923828125 + _4674, d.y))), ((_731.fa_env_sky.xyz + _731.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4643 * 0.60000002384185791015625)) * _4626;\n    }\n    float4 _4738;\n    float4 _4759;\n    float4 _4773;\n    float4 _4787;\n    float4 _4801;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _731.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4626;\n        bool _4728;\n        if (_4630)\n        {\n            _4728 = _731.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4728 = _4630;\n        }\n        bool run = _4728;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4738 = _731.fa_rpa_tile;\n            }\n            else\n            {\n                _4738 = _731.fa_rpb_tile;\n            }\n            origin = _4738.xy;\n            res = _4738.z;\n            wgt = _4738.w;\n            run = _4738.w > 0.0;\n            if (t == 1)\n            {\n                _4759 = _731.fa_rpa_pos;\n            }\n            else\n            {\n                _4759 = _731.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4773 = _731.fa_rpa_bx;\n            }\n            else\n            {\n                _4773 = _731.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4787 = _731.fa_rpa_by;\n            }\n            else\n            {\n                _4787 = _731.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4801 = _731.fa_rpa_bz;\n            }\n            else\n            {\n                _4801 = _731.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4759;\n                float4 param_2 = _4773;\n                float4 param_3 = _4787;\n                float4 param_4 = _4801;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_731);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _731, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5570 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5570, _5570) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5570), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5598;\n            if (L.aniso >= 0.0)\n            {\n                _5598 = L.b;\n            }\n            else\n            {\n                _5598 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5598, v), _5598), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5629 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5629.x) + (float3(L.f90) * _5629.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5699 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5699.x) + _5699.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _731, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _731)\n{\n    return fast::max(floor(_731.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _731)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _731).y;\n    }\n    return float2(_731.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _731, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6567 = fa_xm_size(param, _731);\n    int param_1 = k;\n    float2 _6571 = fa_xm_origin(param_1, _731);\n    float2 _6577 = (uv * _6567) - float2(0.5);\n    float2 _6580 = fract(_6577);\n    float2 _6583 = floor(_6577);\n    float2 param_2 = _6567;\n    float2 param_3 = _6571;\n    float2 param_4 = _6583;\n    float2 param_5 = _6567;\n    float2 param_6 = _6571;\n    float2 param_7 = _6583 + float2(1.0, 0.0);\n    float2 param_8 = _6567;\n    float2 param_9 = _6571;\n    float2 param_10 = _6583 + float2(0.0, 1.0);\n    float2 param_11 = _6567;\n    float2 param_12 = _6571;\n    float2 param_13 = _6583 + float2(1.0);\n    float3 _6625 = float3(_6580.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6625), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6625), float3(_6580.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _731, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6644 = fast::max(_731.fa_tr_b.w - 1.0, 0.0);\n    float _6648 = fast::clamp(lod, 0.0, _6644);\n    int _6652 = int(floor(_6648));\n    int param = _6652;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _731, fa_shadow_smp, fa_screen_tex);\n    float _6662 = float(_6652);\n    float _6663 = _6648 - _6662;\n    bool _6665 = _6663 > 0.001000000047497451305389404296875;\n    bool _6672;\n    if (_6665)\n    {\n        _6672 = _6662 < _6644;\n    }\n    else\n    {\n        _6672 = _6665;\n    }\n    if (_6672)\n    {\n        int param_2 = _6652 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _731, fa_shadow_smp, fa_screen_tex), float3(_6663));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _731, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6698 = fa_env_brdf(param, param_1);\n    float3 _6722 = ((float3(1.0) - fast::clamp((f0 * _6698.x) + (float3(f90) * _6698.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6722;\n    float _6728 = fast::max(s.thickness, 0.0);\n    bool _6733 = _6728 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6733)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6728);\n    }\n    bool _6758 = _731.fa_tr_a.w > 1.5;\n    bool _6764;\n    if (_6758)\n    {\n        _6764 = _731.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6764 = _6758;\n    }\n    bool _6771;\n    if (!_6764)\n    {\n        _6771 = _731.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6771 = _6764;\n    }\n    if (_6771)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6786 = float4(fa_world_pos, 1.0);\n    float _6791 = dot(_731.fa_ct_vpw, _6786);\n    float2 uv0 = float2(0.5);\n    if (_6791 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6809 = float2(dot(_731.fa_ct_vpx, _6786), dot(_731.fa_ct_vpy, _6786)) / float2(_6791);\n        float _6817;\n        if (_731.fa_ct_a.y > 0.5)\n        {\n            _6817 = (_6809.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6817 = 0.5 - (_6809.y * 0.5);\n        }\n        uv0 = float2((_6809.x * 0.5) + 0.5, _6817);\n    }\n    if (_731.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6838 = fa_xm_size(param_2, _731);\n        float2 _6846 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6838);\n        if (fa_screen_tex.read(uint2(int2(_6846)), 0).w > 0.5)\n        {\n            int _6866 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6889 = abs(dx) > _6866;\n                    bool _6897;\n                    if (!_6889)\n                    {\n                        _6897 = abs(dy) > _6866;\n                    }\n                    else\n                    {\n                        _6897 = _6889;\n                    }\n                    if (_6897)\n                    {\n                        continue;\n                    }\n                    float4 _6918 = fa_screen_tex.read(uint2(int2(fast::clamp(_6846 + float2(float(dx), float(dy)), float2(0.0), _6838 - float2(1.0)))), 0);\n                    if (_6918.w > 0.5)\n                    {\n                        acc += _6918.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6722 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6733)\n    {\n        float4 _6966 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6728), 1.0);\n        float _6971 = dot(_731.fa_ct_vpw, _6966);\n        uv = float2(0.5);\n        if (_6971 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6988 = float2(dot(_731.fa_ct_vpx, _6966), dot(_731.fa_ct_vpy, _6966)) / float2(_6971);\n            float _6996;\n            if (_731.fa_ct_a.y > 0.5)\n            {\n                _6996 = (_6988.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6996 = 0.5 - (_6988.y * 0.5);\n            }\n            uv = float2((_6988.x * 0.5) + 0.5, _6996);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_731.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _731, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2425)\n{\n    if (_2425.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3384 = int(_2425.fa_shadow_cfg.x + 0.5);\n    float _3394 = dot(world - _2425.fa_shadow_eye.xyz, _2425.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3399 = _3384 > 0;\n    bool _3408;\n    if (_3399)\n    {\n        int param = _3384 - 1;\n        _3408 = _3394 <= fa_shadow_split_at(param, _2425);\n    }\n    else\n    {\n        _3408 = _3399;\n    }\n    if (_3408)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3414 = _3384 > 1;\n        bool _3421;\n        if (_3414)\n        {\n            _3421 = _3394 > _2425.fa_shadow_split.x;\n        }\n        else\n        {\n            _3421 = _3414;\n        }\n        if (_3421)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3427 = _3384 > 2;\n        bool _3434;\n        if (_3427)\n        {\n            _3434 = _3394 > _2425.fa_shadow_split.y;\n        }\n        else\n        {\n            _3434 = _3427;\n        }\n        if (_3434)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3440 = _3384 > 3;\n        bool _3447;\n        if (_3440)\n        {\n            _3447 = _3394 > _2425.fa_shadow_split.z;\n        }\n        else\n        {\n            _3447 = _3440;\n        }\n        if (_3447)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8362 = int2(frag) & int2(3);\n    int _8365 = _8362.x;\n    int _8368 = _8362.y;\n    int _8369 = _8368 & 1;\n    int _8382 = _8368 >> 1;\n    return (float((4 * ((2 * ((_8365 & 1) ^ _8369)) + _8369)) + ((2 * ((_8365 >> 1) ^ _8382)) + _8382)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _731, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8405 = _731.fa_retro.z > 0.5;\n    if (_8405)\n    {\n        float3 param = c;\n        float3 _8410 = fa_linear_to_srgb(param);\n        c = _8410;\n    }\n    float _8415 = exp2(_731.fa_retro.x) - 1.0;\n    float _8420;\n    if (_731.fa_retro.y > 0.5)\n    {\n        float _8430;\n        if (gl_FragCoord.x >= _731.fa_stereo_px.x)\n        {\n            _8430 = _731.fa_stereo_px.x;\n        }\n        else\n        {\n            _8430 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8430, 0.0);\n        _8420 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8420 = 0.5;\n    }\n    c = floor((c * _8415) + float3(_8420)) / float3(_8415);\n    if (_8405)\n    {\n        float3 param_2 = c;\n        float3 _8460 = fa_srgb_to_linear(param_2);\n        c = _8460;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _731 [[buffer(1)]], constant fa_material& _8278 [[buffer(5)]], constant fa_shadows& _2425 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11137 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11137 = -_11137;\n    }\n    float2 param = in.fa_uv;\n    float2 _10277 = fa_retro_uv(param, _731, gl_FragCoord);\n    bool _10284 = _731.fa_stereo_px.x > 0.0;\n    bool _10292;\n    if (_10284)\n    {\n        _10292 = gl_FragCoord.x >= _731.fa_stereo_px.x;\n    }\n    else\n    {\n        _10292 = _10284;\n    }\n    float4 _10293;\n    if (_10292)\n    {\n        _10293 = _731.fa_camera_pos_r;\n    }\n    else\n    {\n        _10293 = _731.fa_camera_pos;\n    }\n    float3 _10305 = fast::normalize(_10293.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _731, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11137, in.fa_world_tangent, _10277, in.fa_vertex_color, _10305, short(gl_FrontFacing) };\n    Surface _10313 = fa_standard_surface(param_2, _731, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11168 = _10313.albedo;\n    float _11169 = _10313.alpha;\n    float3 _11170 = _10313.normal;\n    float _11171 = _10313.metallic;\n    float _11172 = _10313.roughness;\n    float _11173 = _10313.occlusion;\n    float3 _11174 = _10313.emission;\n    float _11175 = _10313.clearcoat;\n    float _11176 = _10313.clearcoat_roughness;\n    float3 _11177 = _10313.sheen_color;\n    float _11178 = _10313.sheen_roughness;\n    float _11179 = _10313.anisotropy;\n    float _11180 = _10313.anisotropy_rotation;\n    float _11181 = _10313.specular;\n    float _11182 = _10313.ior;\n    float3 _11183 = _10313.specular_color;\n    float _11184 = _10313.transmission;\n    float _11185 = _10313.thickness;\n    float3 _11186 = _10313.attenuation_color;\n    float _11187 = _10313.attenuation_distance;\n    float _11188 = _10313.hair;\n    float _11189 = _10313.hair_shift;\n    float _11190 = _10313.hair_secondary_shift;\n    float3 _11191 = _10313.hair_secondary_color;\n    float _11192 = _10313.hair_wrap;\n    float2 _11193 = _10313.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11137, in.fa_world_tangent, _10277, in.fa_vertex_color, _10305, short(gl_FrontFacing) };\n    Surface param_4 = _10313;\n    surface(param_3, param_4, tint, _8278);\n    _11168 = param_4.albedo;\n    _11169 = param_4.alpha;\n    _11170 = param_4.normal;\n    _11171 = param_4.metallic;\n    _11172 = param_4.roughness;\n    _11173 = param_4.occlusion;\n    _11174 = param_4.emission;\n    _11175 = param_4.clearcoat;\n    _11176 = param_4.clearcoat_roughness;\n    _11177 = param_4.sheen_color;\n    _11178 = param_4.sheen_roughness;\n    _11179 = param_4.anisotropy;\n    _11180 = param_4.anisotropy_rotation;\n    _11181 = param_4.specular;\n    _11182 = param_4.ior;\n    _11183 = param_4.specular_color;\n    _11184 = param_4.transmission;\n    _11185 = param_4.thickness;\n    _11186 = param_4.attenuation_color;\n    _11187 = param_4.attenuation_distance;\n    _11188 = param_4.hair;\n    _11189 = param_4.hair_shift;\n    _11190 = param_4.hair_secondary_shift;\n    _11191 = param_4.hair_secondary_color;\n    _11192 = param_4.hair_wrap;\n    _11193 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _11137;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _731, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11168 = param_7;\n    _11170 = param_8;\n    if (_731.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193 };\n        float3 param_10 = _11137;\n        fa_apply_weather(param_9, param_10, fa_footprint, _731, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11168 = param_9.albedo;\n        _11169 = param_9.alpha;\n        _11170 = param_9.normal;\n        _11171 = param_9.metallic;\n        _11172 = param_9.roughness;\n        _11173 = param_9.occlusion;\n        _11174 = param_9.emission;\n        _11175 = param_9.clearcoat;\n        _11176 = param_9.clearcoat_roughness;\n        _11177 = param_9.sheen_color;\n        _11178 = param_9.sheen_roughness;\n        _11179 = param_9.anisotropy;\n        _11180 = param_9.anisotropy_rotation;\n        _11181 = param_9.specular;\n        _11182 = param_9.ior;\n        _11183 = param_9.specular_color;\n        _11184 = param_9.transmission;\n        _11185 = param_9.thickness;\n        _11186 = param_9.attenuation_color;\n        _11187 = param_9.attenuation_distance;\n        _11188 = param_9.hair;\n        _11189 = param_9.hair_shift;\n        _11190 = param_9.hair_secondary_shift;\n        _11191 = param_9.hair_secondary_color;\n        _11192 = param_9.hair_wrap;\n        _11193 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_731.fa_emissive.w > 0.5)\n    {\n        result = _11168;\n    }\n    else\n    {\n        float3 _10365 = fast::normalize(_11170);\n        float _10372 = fast::clamp(_11171, 0.0, 1.0);\n        float _10376 = fast::clamp(_11172, 0.0500000007450580596923828125, 1.0);\n        float _10380 = _10376 * _10376;\n        float _10384 = _10380 * _10380;\n        float _10389 = fast::max(dot(_10365, _10305), 9.9999997473787516355514526367188e-05);\n        float _10395 = 1.0 - _10372;\n        float _10396 = fast::clamp(_11184, 0.0, 1.0) * _10395;\n        float3 _10405 = (_11168 * _10395) * (1.0 - _10396);\n        float3 _10412 = mix(float3(0.039999999105930328369140625), _11168, float3(_10372));\n        float3 f0 = _10412;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _11137, in.fa_world_tangent, _10277, in.fa_vertex_color, _10305, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193 };\n        float3 param_13 = _10365;\n        float3 param_14 = _10305;\n        float param_15 = _10372;\n        float param_16 = _10376;\n        float3 param_17 = _10412;\n        FaLayers _10428 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10365;\n        float3 lit = (fa_indirect_diffuse(param_18, _731, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10405) * _11173;\n        if (_10428.on)\n        {\n            lit *= _10428.base_scale;\n        }\n        int _10450 = fa_cl_ndir + fa_cl_local;\n        float _10538;\n        for (int ln = 0; ln < _10450; ln++)\n        {\n            int param_19 = ln;\n            int _10463 = fa_cl_light(param_19, _731, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10463;\n            if (fa_baked_keep(param_20, _731, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _11137;\n            bool _10476 = _731.fa_leaf_a.x > 0.0;\n            bool _10483;\n            if (_10476)\n            {\n                int param_21 = _10463;\n                _10483 = fa_light_type(param_21, _731, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _10483 = _10476;\n            }\n            if (_10483)\n            {\n                int param_22 = _10463;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _11137;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24, _731, fa_light_tex, fa_shadow_smp);\n            }\n            int param_25 = _10463;\n            float3 param_26 = in.fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _10502 = fa_light_shadowed(param_25, param_26, param_27, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _731, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2425, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _10509 = dot(_10365, _10502.direction);\n            float _10510 = fast::max(_10509, 0.0);\n            float _10516 = _10502.attenuation * _10502.shadow;\n            float3 _10521 = fast::normalize(_10502.direction + _10305);\n            float _10526 = fast::max(dot(_10365, _10521), 0.0);\n            float _10531 = fast::max(dot(_10305, _10521), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10428.on)\n                {\n                    _10538 = _10428.f90;\n                }\n                else\n                {\n                    _10538 = 1.0;\n                }\n                int param_28 = _10463;\n                float3 param_29 = in.fa_world_pos;\n                float3 param_30 = _10365;\n                float3 param_31 = _10305;\n                float3 param_32 = _10405;\n                float3 param_33 = f0;\n                float param_34 = _10538;\n                float param_35 = _10376;\n                float param_36 = _10389;\n                float param_37 = _10516;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, _731, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10428.on)\n                {\n                    FaLayers param_38 = _10428;\n                    float3 param_39 = area;\n                    int param_40 = _10463;\n                    float3 param_41 = _10365;\n                    float3 param_42 = _10305;\n                    float3 param_43 = _10502.direction;\n                    float param_44 = _10389;\n                    float param_45 = _10516;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, _731, fa_light_tex, fa_shadow_smp);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10428.on)\n                {\n                    FaLayers param_46 = _10428;\n                    float3 param_47 = _10405;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10365;\n                    float3 param_50 = _10305;\n                    float3 param_51 = _10502.direction;\n                    float3 param_52 = _10521;\n                    float param_53 = _10510;\n                    float param_54 = _10389;\n                    float param_55 = _10526;\n                    float param_56 = _10531;\n                    float param_57 = _10380;\n                    float param_58 = _10384;\n                    int param_59 = _10463;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59, _731, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10516));\n                }\n                else\n                {\n                    float _10642 = ((_10526 * _10526) * (_10384 - 1.0)) + 1.0;\n                    int param_60 = _10463;\n                    lit += (((_10405 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10531, 5.0))) * (((_10384 / ((3.1415927410125732421875 * _10642) * _10642)) * (0.5 / fast::max(mix((2.0 * _10510) * _10389, _10510 + _10389, _10380), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10510))) * (fa_light_rgb(param_60, _731, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10510 * _10516));\n                }\n            }\n            if (_10476 && (!fa_light_is_area))\n            {\n                float _10710 = fast::clamp(-_10509, 0.0, 1.0);\n                if (_10710 > 0.0)\n                {\n                    int param_61 = _10463;\n                    lit += (((_10405 * _731.fa_leaf_b.xyz) * (fa_light_rgb(param_61, _731, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_10516 * _10710) * powr(fast::clamp(dot(_10305, -_10502.direction), 9.9999997473787516355514526367188e-05, 1.0), _731.fa_leaf_a.y)) * _731.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10428;\n        float3 param_63 = _10365;\n        float3 param_64 = _10305;\n        float3 param_65 = f0;\n        float param_66 = _10376;\n        float param_67 = _11173;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67, _731, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10396 > 0.0)\n        {\n            float _10771;\n            if (_10428.on)\n            {\n                _10771 = _10428.f90;\n            }\n            else\n            {\n                _10771 = 1.0;\n            }\n            float _10779;\n            if (_10428.on)\n            {\n                _10779 = _10428.base_scale;\n            }\n            else\n            {\n                _10779 = 1.0;\n            }\n            Surface param_68 = Surface{ _11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193 };\n            float3 param_69 = _10365;\n            float3 param_70 = _10305;\n            float param_71 = _10376;\n            float3 param_72 = f0;\n            float param_73 = _10771;\n            float param_74 = _10779;\n            float param_75 = _10396;\n            float param_76 = fa_tr_blend;\n            float3 _10803 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, _731, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_76;\n            lit += _10803;\n        }\n        result = lit;\n    }\n    float3 _10810 = result;\n    float3 _10811 = _10810 + _11174;\n    result = _10811;\n    float3 param_77 = _10811;\n    float3 param_78 = in.fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78, _2425);\n    bool _10820 = _731.fa_fog.w > 0.0;\n    bool _10827;\n    if (!_10820)\n    {\n        _10827 = _731.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10827 = _10820;\n    }\n    if (_10827)\n    {\n        bool _10843;\n        if (_10284)\n        {\n            _10843 = gl_FragCoord.x >= _731.fa_stereo_px.x;\n        }\n        else\n        {\n            _10843 = _10284;\n        }\n        float4 _10844;\n        if (_10843)\n        {\n            _10844 = _731.fa_camera_pos_r;\n        }\n        else\n        {\n            _10844 = _731.fa_camera_pos;\n        }\n        float3 _10854 = in.fa_world_pos - _10844.xyz;\n        float _10860 = dot(_10854, _731.fa_fog_c.xyz);\n        bool _10864 = _731.fa_fog_c.w > 0.5;\n        float _10865;\n        if (_10864)\n        {\n            _10865 = _10860;\n        }\n        else\n        {\n            _10865 = length(_10854);\n        }\n        float _10877 = _10865 - _731.fa_fog_b.x;\n        if (_10877 > 0.0)\n        {\n            float _10886 = _731.fa_fog.w * _10877;\n            float tau = _10886 * _10886;\n            if (_731.fa_fog_b.y > 0.0)\n            {\n                float _10902;\n                if (_10864)\n                {\n                    _10902 = in.fa_world_pos.y - (_731.fa_fog_c.y * _10860);\n                }\n                else\n                {\n                    bool _10922;\n                    if (_10284)\n                    {\n                        _10922 = gl_FragCoord.x >= _731.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10922 = _10284;\n                    }\n                    float4 _10923;\n                    if (_10922)\n                    {\n                        _10923 = _731.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10923 = _731.fa_camera_pos;\n                    }\n                    _10902 = _10923.y;\n                }\n                float _10942 = mix(_10902, in.fa_world_pos.y, fast::clamp(_731.fa_fog_b.x / _10865, 0.0, 1.0));\n                float _10946 = in.fa_world_pos.y - _10942;\n                float _10951 = _10942 - _731.fa_fog_b.z;\n                float _10956 = in.fa_world_pos.y - _731.fa_fog_b.z;\n                bool _10959 = _10951 <= 0.0;\n                bool _10960 = !_10959;\n                bool _10966;\n                if (_10960)\n                {\n                    _10966 = _731.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10966 = _10959;\n                }\n                float _10967;\n                if (_10966)\n                {\n                    _10967 = _731.fa_fog_b.y;\n                }\n                else\n                {\n                    _10967 = _731.fa_fog_b.y * exp(-fast::min(_731.fa_fog_b.w * _10951, 80.0));\n                }\n                bool _10994;\n                if (_10960)\n                {\n                    _10994 = _731.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10994 = _10959;\n                }\n                float _10995;\n                if (_10994)\n                {\n                    _10995 = _731.fa_fog_b.y * _10951;\n                }\n                else\n                {\n                    _10995 = (_731.fa_fog_b.y * (1.0 - exp(-fast::min(_731.fa_fog_b.w * _10951, 80.0)))) / _731.fa_fog_b.w;\n                }\n                bool _11020 = _10956 <= 0.0;\n                bool _11027;\n                if (!_11020)\n                {\n                    _11027 = _731.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11027 = _11020;\n                }\n                float _11028;\n                if (_11027)\n                {\n                    _11028 = _731.fa_fog_b.y * _10956;\n                }\n                else\n                {\n                    _11028 = (_731.fa_fog_b.y * (1.0 - exp(-fast::min(_731.fa_fog_b.w * _10956, 80.0)))) / _731.fa_fog_b.w;\n                }\n                float _11055;\n                if (abs(_10946) < 0.001000000047497451305389404296875)\n                {\n                    _11055 = _10967;\n                }\n                else\n                {\n                    _11055 = (_11028 - _10995) / _10946;\n                }\n                tau += (_10877 * fast::max(_11055, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_731.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10865 - _731.fa_retro_b.x) / fast::max(_731.fa_retro_b.y - _731.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _731.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11108 = 1.0 - fa_tr_blend;\n        result /= float3(_11108);\n        _11169 *= _11108;\n    }\n    if (_731.fa_retro.x > 0.0)\n    {\n        float3 param_79 = result;\n        float3 _11125 = fa_retro_depth(param_79, _731, gl_FragCoord);\n        result = _11125;\n    }\n    out.fa_frag_color = float4(result, _11169);\n    return out;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_68",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_731",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2425",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8278",
            "msl_buffer_n": 5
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _211 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_211 >> 16) & 255), float((_211 >> 8) & 255), float(_211 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _386)\n{\n    int _389 = int(_386.fa_skin_info.y);\n    return (_389 == (-2)) ? fa_anim_header : _389;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _386, thread uint& gl_VertexIndex)\n{\n    int _399 = fa_morph_header(fa_anim_header, _386);\n    if (_399 < 0)\n    {\n        return;\n    }\n    int param = _399;\n    float4 _408 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _414 = min(int(_408.x), 64);\n    int _418 = int(_408.y);\n    int _423 = max(int(_408.z), 1);\n    int _427 = int(_408.w);\n    int _430 = _427 & 1;\n    int _431 = 1 + _430;\n    int _435 = _431 + ((_427 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _418)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _474;\n    for (int i = 0; i < _414; i++)\n    {\n        int param_1 = (_399 + 1) + (i >> 1);\n        float4 _469 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _474 = _469.xy;\n        }\n        else\n        {\n            _474 = _469.zw;\n        }\n        int _492 = ((int(_474.x) * _418) + int(gl_VertexIndex)) * _435;\n        int param_2 = _492;\n        int param_3 = _423;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _474.y);\n        if (shading)\n        {\n            if (_430 != 0)\n            {\n                int param_4 = _492 + 1;\n                int param_5 = _423;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _474.y);\n            }\n            if ((_427 & 2) != 0)\n            {\n                int param_6 = _492 + _431;\n                int param_7 = _423;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _474.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _551 = tangent;\n    float3 _553 = _551.xyz + dt;\n    tangent.x = _553.x;\n    tangent.y = _553.y;\n    tangent.z = _553.z;\n    bool _567;\n    if (shading)\n    {\n        _567 = int(_386.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _567 = shading;\n    }\n    if (_567)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_427 & 2) != 0)\n        {\n            float4 _583 = tangent;\n            float4 _585 = tangent;\n            float4 _590 = tangent;\n            float3 _592 = _590.xyz * rsqrt(fast::max(dot(_583.xyz, _585.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _592.x;\n            tangent.y = _592.y;\n            tangent.z = _592.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _386, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _386, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _104)\n{\n    float3 _271 = cross(model[1].xyz, model[2].xyz);\n    float _275 = (dot(model[0].xyz, _271) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_271 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _275, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _275), texcoord0 * _104.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _104, thread uint& gl_InstanceIndex)\n{\n    bool _112 = _104.fa_stereo.x > 0.5;\n    bool _122;\n    if (_112)\n    {\n        _122 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _122 = _112;\n    }\n    float4x4 _124;\n    if (_122)\n    {\n        _124 = _104.fa_view_proj_r;\n    }\n    else\n    {\n        _124 = _104.fa_view_proj;\n    }\n    return _124;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _104)\n{\n    bool _141 = _104.fa_retro.x > 0.0;\n    bool _148;\n    if (_141)\n    {\n        _148 = p.w > 0.0;\n    }\n    else\n    {\n        _148 = _141;\n    }\n    if (_148)\n    {\n        float2 _161 = float2(_104.fa_retro.x * _104.fa_retro.y, _104.fa_retro.x) * 0.5;\n        float4 _162 = p;\n        float _165 = p.w;\n        float _176 = p.w;\n        float2 _177 = (floor(((_162.xy / float2(_165)) * _161) + float2(0.5)) / _161) * _176;\n        p.x = _177.x;\n        p.y = _177.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _104)\n{\n    float2 _189;\n    if (_104.fa_retro.z > 0.5)\n    {\n        _189 = uv * p.w;\n    }\n    else\n    {\n        _189 = uv;\n    }\n    return _189;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _104, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _624 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _104);\n    float2 _829 = _624.uv;\n    VertexData param_6 = _624;\n    vertex0(param_6, raise);\n    _829 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _653 = fa_view_proj_eye(_104, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _653;\n    float4 param_7 = _653;\n    float4 _656 = fa_retro_snap(param_7, _104);\n    clip = _656;\n    float2 param_8 = _829;\n    float4 param_9 = _656;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _104);\n    float inside = 1.0;\n    if (_104.fa_stereo.x > 0.5)\n    {\n        float _675 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _859 = clip;\n        inside = _859.w + (_675 * _859.x);\n        _859.x = (0.5 * _859.x) + ((0.5 * _675) * _859.w);\n        clip = _859;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _104 [[buffer(0)]], constant fa_skin& _386 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _386, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _104, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_357",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_731",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2425",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8278",
            "msl_buffer_n": 5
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _201 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_201 >> 16) & 255), float((_201 >> 8) & 255), float(_201 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _364 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _364) & 65535u);\n    return float((weights[i >> 1] >> _364) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _398)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_398.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _411 = int(_398.fa_skin_layout.x);\n    if (_411 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _428 = as_type<float>(weights[i]);\n            int _441 = base + ((int(joints[i]) + ((_428 < 0.0) ? 256 : 0)) * 3);\n            float _444 = abs(_428);\n            int param = _441;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _444);\n            int param_1 = _441 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _444);\n            int param_2 = _441 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _444);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _411)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _495 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_495 == 0.0)\n            {\n                break;\n            }\n            int _506 = base + (param_6 * 3);\n            total += _495;\n            int param_7 = _506;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _495);\n            int param_8 = _506 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _495);\n            int param_9 = _506 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _495);\n        }\n        if ((_411 < 8) && (total > 0.0))\n        {\n            float4 _544 = float4(total);\n            r0 /= _544;\n            r1 /= _544;\n            r2 /= _544;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _95)\n{\n    float3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * _95.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _95, thread uint& gl_InstanceIndex)\n{\n    bool _102 = _95.fa_stereo.x > 0.5;\n    bool _112;\n    if (_102)\n    {\n        _112 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _112 = _102;\n    }\n    float4x4 _114;\n    if (_112)\n    {\n        _114 = _95.fa_view_proj_r;\n    }\n    else\n    {\n        _114 = _95.fa_view_proj;\n    }\n    return _114;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _95)\n{\n    bool _131 = _95.fa_retro.x > 0.0;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        float2 _151 = float2(_95.fa_retro.x * _95.fa_retro.y, _95.fa_retro.x) * 0.5;\n        float4 _152 = p;\n        float _155 = p.w;\n        float _166 = p.w;\n        float2 _167 = (floor(((_152.xy / float2(_155)) * _151) + float2(0.5)) / _151) * _166;\n        p.x = _167.x;\n        p.y = _167.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _95)\n{\n    float2 _179;\n    if (_95.fa_retro.z > 0.5)\n    {\n        _179 = uv * p.w;\n    }\n    else\n    {\n        _179 = uv;\n    }\n    return _179;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _95, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _618 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _95);\n    float2 _817 = _618.uv;\n    VertexData param_6 = _618;\n    vertex0(param_6, raise);\n    _817 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _647 = fa_view_proj_eye(_95, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _647;\n    float4 param_7 = _647;\n    float4 _650 = fa_retro_snap(param_7, _95);\n    clip = _650;\n    float2 param_8 = _817;\n    float4 param_9 = _650;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _95);\n    float inside = 1.0;\n    if (_95.fa_stereo.x > 0.5)\n    {\n        float _669 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _851 = clip;\n        inside = _851.w + (_669 * _851.x);\n        _851.x = (0.5 * _851.x) + ((0.5 * _669) * _851.w);\n        clip = _851;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _95 [[buffer(0)]], constant fa_skin& _398 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _775 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _398);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _775;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _95, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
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
            "inst_name": "_90",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_368",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_731",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2425",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8278",
            "msl_buffer_n": 5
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _423)\n{\n    int _648 = int(_423.fa_skin_info.y);\n    return (_648 == (-2)) ? fa_anim_header : _648;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _423, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _658 = fa_morph_header(fa_anim_header, _423);\n    if (_658 < 0)\n    {\n        return;\n    }\n    int param = _658;\n    float4 _667 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _673 = min(int(_667.x), 64);\n    int _677 = int(_667.y);\n    int _682 = max(int(_667.z), 1);\n    int _686 = int(_667.w);\n    int _689 = _686 & 1;\n    int _690 = 1 + _689;\n    int _694 = _690 + ((_686 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _677)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _733;\n    for (int i = 0; i < _673; i++)\n    {\n        int param_1 = (_658 + 1) + (i >> 1);\n        float4 _728 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _733 = _728.xy;\n        }\n        else\n        {\n            _733 = _728.zw;\n        }\n        int _751 = ((int(_733.x) * _677) + int(gl_VertexIndex)) * _694;\n        int param_2 = _751;\n        int param_3 = _682;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _733.y);\n        if (shading)\n        {\n            if (_689 != 0)\n            {\n                int param_4 = _751 + 1;\n                int param_5 = _682;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _733.y);\n            }\n            if ((_686 & 2) != 0)\n            {\n                int param_6 = _751 + _690;\n                int param_7 = _682;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _733.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _810 = tangent;\n    float3 _812 = _810.xyz + dt;\n    tangent.x = _812.x;\n    tangent.y = _812.y;\n    tangent.z = _812.z;\n    bool _826;\n    if (shading)\n    {\n        _826 = int(_423.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _826 = shading;\n    }\n    if (_826)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_686 & 2) != 0)\n        {\n            float4 _842 = tangent;\n            float4 _844 = tangent;\n            float4 _849 = tangent;\n            float3 _851 = _849.xyz * rsqrt(fast::max(dot(_842.xyz, _844.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _851.x;\n            tangent.y = _851.y;\n            tangent.z = _851.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _423, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _423, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _389 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _389) & 65535u);\n    return float((weights[i >> 1] >> _389) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _423)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_423.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _436 = int(_423.fa_skin_layout.x);\n    if (_436 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _453 = as_type<float>(weights[i]);\n            int _466 = base + ((int(joints[i]) + ((_453 < 0.0) ? 256 : 0)) * 3);\n            float _469 = abs(_453);\n            int param = _466;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _469);\n            int param_1 = _466 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _469);\n            int param_2 = _466 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _469);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _436)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _520 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_520 == 0.0)\n            {\n                break;\n            }\n            int _531 = base + (param_6 * 3);\n            total += _520;\n            int param_7 = _531;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _520);\n            int param_8 = _531 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _520);\n            int param_9 = _531 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _520);\n        }\n        if ((_436 < 8) && (total > 0.0))\n        {\n            float4 _569 = float4(total);\n            r0 /= _569;\n            r1 /= _569;\n            r2 /= _569;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120)\n{\n    float3 _286 = cross(model[1].xyz, model[2].xyz);\n    float _290 = (dot(model[0].xyz, _286) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_286 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _290, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _290), texcoord0 * _120.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex)\n{\n    bool _127 = _120.fa_stereo.x > 0.5;\n    bool _137;\n    if (_127)\n    {\n        _137 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _120.fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _120.fa_view_proj;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _120)\n{\n    bool _156 = _120.fa_retro.x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120.fa_retro.x * _120.fa_retro.y, _120.fa_retro.x) * 0.5;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / float2(_180)) * _176) + float2(0.5)) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _120)\n{\n    float2 _204;\n    if (_120.fa_retro.z > 0.5)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _883 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _120);\n    float2 _1097 = _883.uv;\n    VertexData param_6 = _883;\n    vertex0(param_6, raise);\n    _1097 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _912 = fa_view_proj_eye(_120, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _912;\n    float4 param_7 = _912;\n    float4 _915 = fa_retro_snap(param_7, _120);\n    clip = _915;\n    float2 param_8 = _1097;\n    float4 param_9 = _915;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _120);\n    float inside = 1.0;\n    if (_120.fa_stereo.x > 0.5)\n    {\n        float _934 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1139 = clip;\n        inside = _1139.w + (_934 * _1139.x);\n        _1139.x = (0.5 * _1139.x) + ((0.5 * _934) * _1139.w);\n        clip = _1139;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _120 [[buffer(0)]], constant fa_skin& _423 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _423, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1060 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _423);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1060;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _120, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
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
            "inst_name": "_116",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_394",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_731",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2425",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8278",
            "msl_buffer_n": 5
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _197 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_197 >> 16) & 255), float((_197 >> 8) & 255), float(_197 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _89)\n{\n    return _89.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _262 = cross(model[1].xyz, model[2].xyz);\n    float _266 = (dot(model[0].xyz, _262) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_262 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _266, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _266), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex)\n{\n    bool _98 = _89.fa_stereo.x > 0.5;\n    bool _108;\n    if (_98)\n    {\n        _108 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _108 = _98;\n    }\n    float4x4 _110;\n    if (_108)\n    {\n        _110 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _110 = _89.fa_view_proj;\n    }\n    return _110;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _126 = _89.fa_retro.x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _146 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _147 = p;\n        float _150 = p.w;\n        float _161 = p.w;\n        float2 _162 = (floor(((_147.xy / float2(_150)) * _146) + float2(0.5)) / _146) * _161;\n        p.x = _162.x;\n        p.y = _162.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _174;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _174 = uv * p.w;\n    }\n    else\n    {\n        _174 = uv;\n    }\n    return _174;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex, thread float& raise, constant fa_vel_params& _393, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _397;\n    if (has_prev)\n    {\n        _397 = _393.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _397 = has_prev;\n    }\n    fa_vtime = fa_time_now(_89);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _412 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float3 _678 = _412.world_pos;\n    float2 _681 = _412.uv;\n    VertexData param_6 = _412;\n    vertex0(param_6, raise);\n    _678 = param_6.world_pos;\n    _681 = param_6.uv;\n    float4 _426 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _444 = fa_view_proj_eye(_89, gl_InstanceIndex) * _426;\n    float4 clip = _444;\n    float4 param_7 = _444;\n    float4 _450 = fa_retro_snap(param_7, _89);\n    clip = _450;\n    float2 param_8 = _681;\n    float4 param_9 = _450;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _89);\n    fa_pre_depth = -(_89.fa_light_vp * float4(_678, 1.0)).z;\n    fa_pre_r0 = float3(_89.fa_light_vp[0].x, _89.fa_light_vp[1].x, _89.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_89.fa_light_vp[0].y, _89.fa_light_vp[1].y, _89.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_89.fa_light_vp[0].z, _89.fa_light_vp[1].z, _89.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_397)\n    {\n        fa_vtime.x = _393.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _89);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_393.fa_vel_vp * _426).xyw);\n        fa_vel_prev = float3((_393.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_vel_params& _393 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _89, gl_InstanceIndex, raise, _393, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _238, thread float4& gl_FragCoord)\n{\n    float2 _243;\n    if (_238.fa_retro_b.z > 0.5)\n    {\n        _243 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _243 = uv;\n    }\n    return _243;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _221 = fa_linear_to_srgb(param);\n        c = _221;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _230 = fa_srgb_to_linear(param_1);\n            c = _230;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _74;\n    if (bool(i.front_facing))\n    {\n        _74 = i.world_normal;\n    }\n    else\n    {\n        _74 = -i.world_normal;\n    }\n    float3 _98 = fast::normalize(i.world_tangent.xyz - (_74 * dot(_74, i.world_tangent.xyz)));\n    float3 _126 = fast::normalize(((_98 * m.x) + ((cross(_74, _98) * i.world_tangent.w) * m.y)) + (_74 * m.z));\n    float3 _129;\n    if (bool(i.front_facing))\n    {\n        _129 = _126;\n    }\n    else\n    {\n        _129 = -_126;\n    }\n    return _129;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _238, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_238.fa_env_horizon.w));\n    float param = _238.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _295 = fa_tex_fix(param_2, param_3);\n    float4 _1006 = base_t;\n    _1006.x = _295.x;\n    _1006.y = _295.y;\n    _1006.z = _295.z;\n    base_t = _1006;\n    float4 _311 = (_1006 * _238.fa_base_color) * i.vertex_color;\n    float3 _949 = i.world_normal;\n    float2 _972 = float2(0.0);\n    if (_238.fa_maps.z > 0.5)\n    {\n        float param_4 = _238.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_238.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _349 = fa_tex_fix(param_6, param_7);\n        float3 m = (_349 * 2.0) - float3(1.0);\n        bool _357 = _238.fa_layers_f.w > 0.5;\n        bool _364;\n        if (_357)\n        {\n            _364 = _238.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _364 = _357;\n        }\n        if (_364)\n        {\n            _972 = m.xy;\n        }\n        else\n        {\n            float3 _373 = m;\n            float2 _375 = _373.xy * _238.fa_maps.x;\n            float3 _1014 = _373;\n            _1014.x = _375.x;\n            _1014.y = _375.y;\n            m = _1014;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1014;\n            _949 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_238.fa_env_horizon.w));\n    float param_10 = _238.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _406 = fa_tex_fix(param_12, param_13);\n    float4 _1017 = mrt;\n    _1017.x = _406.x;\n    _1017.y = _406.y;\n    _1017.z = _406.z;\n    mrt = _1017;\n    float4 _438 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_238.fa_env_horizon.w));\n    float param_14 = _238.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _438.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _450 = fa_tex_fix(param_16, param_17);\n    float param_18 = _238.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_238.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _482 = fa_tex_fix(param_20, param_21);\n    float _954 = _238.fa_layers_a.x;\n    float _955 = _238.fa_layers_a.y;\n    float _958 = _238.fa_layers_a.z;\n    float _957 = _238.fa_layers_b.w;\n    float _960 = _238.fa_layers_c.x;\n    if (_238.fa_layers_c.z > 0.5)\n    {\n        if (mod(_238.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _954 *= _450.y;\n            _955 *= _450.z;\n            _957 *= _438.w;\n        }\n        if (_238.fa_layers_c.z > 1.5)\n        {\n            _958 *= mrt.x;\n            _960 *= mrt.w;\n        }\n    }\n    return Surface{ _311.xyz, _311.w, _949, fast::clamp(_238.fa_pbr.x * _406.z, 0.0, 1.0), fast::clamp(_238.fa_pbr.y * _406.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_238.fa_maps.y * (_450.x - 1.0)), _238.fa_emissive.xyz + (_238.fa_model_emissive.xyz * _482), _954, _955, _238.fa_layers_b.xyz, _957, _958, _238.fa_layers_a.w, _960, _238.fa_layers_c.y, _238.fa_layers_d.xyz, _238.fa_tr_a.x, _238.fa_tr_a.y, _238.fa_tr_b.xyz, _238.fa_tr_a.z, _238.fa_layers_e.x, _238.fa_layers_e.y, _238.fa_layers_e.z, _238.fa_layers_f.xyz, _238.fa_layers_e.w, _972 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _152)\n{\n    s.emission += ((tint.xyz * tint.w) * _152.boost);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _238 [[buffer(1)]], constant fa_material& _152 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _820 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _820 = -_820;\n    }\n    float2 param = in.fa_uv;\n    float2 _652 = fa_retro_uv(param, _238, gl_FragCoord);\n    bool _660 = _238.fa_stereo_px.x > 0.0;\n    bool _668;\n    if (_660)\n    {\n        _668 = gl_FragCoord.x >= _238.fa_stereo_px.x;\n    }\n    else\n    {\n        _668 = _660;\n    }\n    float4 _669;\n    if (_668)\n    {\n        _669 = _238.fa_camera_pos_r;\n    }\n    else\n    {\n        _669 = _238.fa_camera_pos;\n    }\n    float3 _682 = fast::normalize(_669.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _820, in.fa_world_tangent, _652, in.fa_vertex_color, _682, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _820, in.fa_world_tangent, _652, in.fa_vertex_color, _682, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _238, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, tint, _152);\n    float3 _697 = fast::normalize(param_3.normal);\n    float3 _712 = fast::normalize(float3(dot(in.fa_pre_r0, _697), dot(in.fa_pre_r1, _697), dot(in.fa_pre_r2, _697)));\n    float _724 = _712.z;\n    float2 e = _712.xy / float2((abs(_712.x) + abs(_712.y)) + abs(_724));\n    if (_724 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _767 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _774;\n    if (_767)\n    {\n        _774 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _774 = _767;\n    }\n    if (_774)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 13,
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
            "inst_name": "_86",
            "msl_buffer_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_364",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_152",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _232 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_232 >> 16) & 255), float((_232 >> 8) & 255), float(_232 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _410)\n{\n    int _413 = int(_410.fa_skin_info.y);\n    return (_413 == (-2)) ? fa_anim_header : _413;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex)\n{\n    int _423 = fa_morph_header(fa_anim_header, _410);\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _442)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + int(gl_VertexIndex)) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_410.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(fast::max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _126)\n{\n    return _126.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _126)\n{\n    float3 _297 = cross(model[1].xyz, model[2].xyz);\n    float _301 = (dot(model[0].xyz, _297) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_297 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _301, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _301), texcoord0 * _126.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _126, thread uint& gl_InstanceIndex)\n{\n    bool _134 = _126.fa_stereo.x > 0.5;\n    bool _144;\n    if (_134)\n    {\n        _144 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _144 = _134;\n    }\n    float4x4 _146;\n    if (_144)\n    {\n        _146 = _126.fa_view_proj_r;\n    }\n    else\n    {\n        _146 = _126.fa_view_proj;\n    }\n    return _146;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _126)\n{\n    bool _162 = _126.fa_retro.x > 0.0;\n    bool _169;\n    if (_162)\n    {\n        _169 = p.w > 0.0;\n    }\n    else\n    {\n        _169 = _162;\n    }\n    if (_169)\n    {\n        float2 _182 = float2(_126.fa_retro.x * _126.fa_retro.y, _126.fa_retro.x) * 0.5;\n        float4 _183 = p;\n        float _186 = p.w;\n        float _197 = p.w;\n        float2 _198 = (floor(((_183.xy / float2(_186)) * _182) + float2(0.5)) / _182) * _197;\n        p.x = _198.x;\n        p.y = _198.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _126)\n{\n    float2 _210;\n    if (_126.fa_retro.z > 0.5)\n    {\n        _210 = uv * p.w;\n    }\n    else\n    {\n        _210 = uv;\n    }\n    return _210;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _652)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + int(gl_VertexIndex)) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _700.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex)\n{\n    int _736 = int(_410.fa_skin_info.z);\n    int hp = _736;\n    if (_736 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _410);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _126, thread uint& gl_InstanceIndex, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex, constant fa_vel_params& _845, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _849;\n    if (has_prev)\n    {\n        _849 = _845.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _849 = has_prev;\n    }\n    fa_vtime = fa_time_now(_126);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _864 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _126);\n    float3 _1152 = _864.world_pos;\n    float2 _1155 = _864.uv;\n    VertexData param_6 = _864;\n    vertex0(param_6, raise);\n    _1152 = param_6.world_pos;\n    _1155 = param_6.uv;\n    float4 _878 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _896 = fa_view_proj_eye(_126, gl_InstanceIndex) * _878;\n    float4 clip = _896;\n    float4 param_7 = _896;\n    float4 _902 = fa_retro_snap(param_7, _126);\n    clip = _902;\n    float2 param_8 = _1155;\n    float4 param_9 = _902;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _126);\n    fa_pre_depth = -(_126.fa_light_vp * float4(_1152, 1.0)).z;\n    fa_pre_r0 = float3(_126.fa_light_vp[0].x, _126.fa_light_vp[1].x, _126.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_126.fa_light_vp[0].y, _126.fa_light_vp[1].y, _126.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_126.fa_light_vp[0].z, _126.fa_light_vp[1].z, _126.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_849)\n    {\n        fa_vtime.x = _845.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _126);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_845.fa_vel_vp * _878).xyw);\n        fa_vel_prev = float3((_845.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _126 [[buffer(0)]], constant fa_vel_params& _845 [[buffer(2)]], constant fa_skin& _410 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _126, gl_InstanceIndex, raise, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex, _845, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 13,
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
            "inst_name": "_123",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_382",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_818",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_152",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _390 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _390) & 65535u);\n    return float((weights[i >> 1] >> _390) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _424)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_424.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _436 = int(_424.fa_skin_layout.x);\n    if (_436 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _453 = as_type<float>(weights[i]);\n            int _466 = base + ((int(joints[i]) + ((_453 < 0.0) ? 256 : 0)) * 3);\n            float _469 = abs(_453);\n            int param = _466;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _469);\n            int param_1 = _466 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _469);\n            int param_2 = _466 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _469);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _436)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _520 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_520 == 0.0)\n            {\n                break;\n            }\n            int _531 = base + (param_6 * 3);\n            total += _520;\n            int param_7 = _531;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _520);\n            int param_8 = _531 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _520);\n            int param_9 = _531 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _520);\n        }\n        if ((_436 < 8) && (total > 0.0))\n        {\n            float4 _569 = float4(total);\n            r0 /= _569;\n            r1 /= _569;\n            r2 /= _569;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _289 = cross(model[1].xyz, model[2].xyz);\n    float _293 = (dot(model[0].xyz, _289) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_289 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _293, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _293), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _126 = _119.fa_stereo.x > 0.5;\n    bool _136;\n    if (_126)\n    {\n        _136 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119.fa_view_proj;\n    }\n    return _138;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _154 = _119.fa_retro.x > 0.0;\n    bool _161;\n    if (_154)\n    {\n        _161 = p.w > 0.0;\n    }\n    else\n    {\n        _161 = _154;\n    }\n    if (_161)\n    {\n        float2 _174 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _175 = p;\n        float _178 = p.w;\n        float _189 = p.w;\n        float2 _190 = (floor(((_175.xy / float2(_178)) * _174) + float2(0.5)) / _174) * _189;\n        p.x = _190.x;\n        p.y = _190.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _202;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _202 = uv * p.w;\n    }\n    else\n    {\n        _202 = uv;\n    }\n    return _202;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_424.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _654 = int(_424.fa_skin_layout.x);\n    if (_654 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _671 = as_type<float>(weights[i]);\n            int _683 = base + ((int(joints[i]) + ((_671 < 0.0) ? 256 : 0)) * 3);\n            float _686 = abs(_671);\n            int param = _683;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _686);\n            int param_1 = _683 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _686);\n            int param_2 = _683 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _686);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _654)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _737 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_737 == 0.0)\n            {\n                break;\n            }\n            int _748 = base + (param_6 * 3);\n            total += _737;\n            int param_7 = _748;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _737);\n            int param_8 = _748 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _737);\n            int param_9 = _748 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _737);\n        }\n        if ((_654 < 8) && (total > 0.0))\n        {\n            float4 _786 = float4(total);\n            r0 /= _786;\n            r1 /= _786;\n            r2 /= _786;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1113 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _424, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1113;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, thread float& raise, sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _904, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _908;\n    if (has_prev)\n    {\n        _908 = _904.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _908 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _923 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1215 = _923.world_pos;\n    float2 _1218 = _923.uv;\n    VertexData param_6 = _923;\n    vertex0(param_6, raise);\n    _1215 = param_6.world_pos;\n    _1218 = param_6.uv;\n    float4 _937 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _955 = fa_view_proj_eye(_119, gl_InstanceIndex) * _937;\n    float4 clip = _955;\n    float4 param_7 = _955;\n    float4 _961 = fa_retro_snap(param_7, _119);\n    clip = _961;\n    float2 param_8 = _1218;\n    float4 param_9 = _961;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _119);\n    fa_pre_depth = -(_119.fa_light_vp * float4(_1215, 1.0)).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_908)\n    {\n        fa_vtime.x = _904.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _424, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _119);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_904.fa_vel_vp * _937).xyw);\n        fa_vel_prev = float3((_904.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _904 [[buffer(2)]], constant fa_skin& _424 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1173 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _424);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1173;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _119, gl_InstanceIndex, raise, fa_pal_smp, _424, fa_prev_pal_tex, _904, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 15,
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
            "inst_name": "_116",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_396",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_876",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_152",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
            "texture": {
              "slot": 29,
              "stage": "vertex",
              "name": "fa_prev_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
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
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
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
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _255 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_255 >> 16) & 255), float((_255 >> 8) & 255), float(_255 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _455)\n{\n    int _896 = int(_455.fa_skin_info.y);\n    return (_896 == (-2)) ? fa_anim_header : _896;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _906 = fa_morph_header(fa_anim_header, _455);\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _925)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + int(gl_VertexIndex)) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_455.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(fast::max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _455, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _421 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _421) & 65535u);\n    return float((weights[i >> 1] >> _421) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_455.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _467 = int(_455.fa_skin_layout.x);\n    if (_467 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _484 = as_type<float>(weights[i]);\n            int _497 = base + ((int(joints[i]) + ((_484 < 0.0) ? 256 : 0)) * 3);\n            float _500 = abs(_484);\n            int param = _497;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _500);\n            int param_1 = _497 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _500);\n            int param_2 = _497 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _500);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _467)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _551 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_551 == 0.0)\n            {\n                break;\n            }\n            int _562 = base + (param_6 * 3);\n            total += _551;\n            int param_7 = _562;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _551);\n            int param_8 = _562 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _551);\n            int param_9 = _562 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _551);\n        }\n        if ((_467 < 8) && (total > 0.0))\n        {\n            float4 _600 = float4(total);\n            r0 /= _600;\n            r1 /= _600;\n            r2 /= _600;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _150)\n{\n    return _150.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _150)\n{\n    float3 _320 = cross(model[1].xyz, model[2].xyz);\n    float _324 = (dot(model[0].xyz, _320) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_320 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _324, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _324), texcoord0 * _150.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _150, thread uint& gl_InstanceIndex)\n{\n    bool _157 = _150.fa_stereo.x > 0.5;\n    bool _167;\n    if (_157)\n    {\n        _167 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _167 = _157;\n    }\n    float4x4 _169;\n    if (_167)\n    {\n        _169 = _150.fa_view_proj_r;\n    }\n    else\n    {\n        _169 = _150.fa_view_proj;\n    }\n    return _169;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _150)\n{\n    bool _185 = _150.fa_retro.x > 0.0;\n    bool _192;\n    if (_185)\n    {\n        _192 = p.w > 0.0;\n    }\n    else\n    {\n        _192 = _185;\n    }\n    if (_192)\n    {\n        float2 _205 = float2(_150.fa_retro.x * _150.fa_retro.y, _150.fa_retro.x) * 0.5;\n        float4 _206 = p;\n        float _209 = p.w;\n        float _220 = p.w;\n        float2 _221 = (floor(((_206.xy / float2(_209)) * _205) + float2(0.5)) / _205) * _220;\n        p.x = _221.x;\n        p.y = _221.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _150)\n{\n    float2 _233;\n    if (_150.fa_retro.z > 0.5)\n    {\n        _233 = uv * p.w;\n    }\n    else\n    {\n        _233 = uv;\n    }\n    return _233;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_455.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _685 = int(_455.fa_skin_layout.x);\n    if (_685 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _702 = as_type<float>(weights[i]);\n            int _714 = base + ((int(joints[i]) + ((_702 < 0.0) ? 256 : 0)) * 3);\n            float _717 = abs(_702);\n            int param = _714;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _717);\n            int param_1 = _714 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _717);\n            int param_2 = _714 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _717);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _685)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _768 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_768 == 0.0)\n            {\n                break;\n            }\n            int _779 = base + (param_6 * 3);\n            total += _768;\n            int param_7 = _779;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _768);\n            int param_8 = _779 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _768);\n            int param_9 = _779 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _768);\n        }\n        if ((_685 < 8) && (total > 0.0))\n        {\n            float4 _817 = float4(total);\n            r0 /= _817;\n            r1 /= _817;\n            r2 /= _817;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1135)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + int(gl_VertexIndex)) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1183.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1219 = int(_455.fa_skin_info.z);\n    int hp = _1219;\n    if (_1219 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _455);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1531 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _455, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1531) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _455, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _150, thread uint& gl_InstanceIndex, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1323, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1327;\n    if (has_prev)\n    {\n        _1327 = _1323.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1327 = has_prev;\n    }\n    fa_vtime = fa_time_now(_150);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1342 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _150);\n    float3 _1651 = _1342.world_pos;\n    float2 _1654 = _1342.uv;\n    VertexData param_6 = _1342;\n    vertex0(param_6, raise);\n    _1651 = param_6.world_pos;\n    _1654 = param_6.uv;\n    float4 _1356 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1374 = fa_view_proj_eye(_150, gl_InstanceIndex) * _1356;\n    float4 clip = _1374;\n    float4 param_7 = _1374;\n    float4 _1380 = fa_retro_snap(param_7, _150);\n    clip = _1380;\n    float2 param_8 = _1654;\n    float4 param_9 = _1380;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _150);\n    fa_pre_depth = -(_150.fa_light_vp * float4(_1651, 1.0)).z;\n    fa_pre_r0 = float3(_150.fa_light_vp[0].x, _150.fa_light_vp[1].x, _150.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_150.fa_light_vp[0].y, _150.fa_light_vp[1].y, _150.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_150.fa_light_vp[0].z, _150.fa_light_vp[1].z, _150.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1327)\n    {\n        fa_vtime.x = _1323.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _455, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _150);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_1323.fa_vel_vp * _1356).xyw);\n        fa_vel_prev = float3((_1323.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _150 [[buffer(0)]], constant fa_vel_params& _1323 [[buffer(2)]], constant fa_skin& _455 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _455, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1613 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _455);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1613;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _150, gl_InstanceIndex, raise, fa_pal_tex, fa_pal_smp, _455, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1323, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 15,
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
            "inst_name": "_147",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_427",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1296",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_152",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
            "texture": {
              "slot": 29,
              "stage": "vertex",
              "name": "fa_prev_pal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 0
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
              "msl_texture_n": 1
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
              "msl_texture_n": 2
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
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _62 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_62 >> 16) & 255), float((_62 >> 8) & 255), float(_62 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _184)\n{\n    float3 _126 = cross(model[1].xyz, model[2].xyz);\n    float _131 = (dot(model[0].xyz, _126) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_126 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _131, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _131), texcoord0 * _184.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _184 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _184);\n    vertex0(param_6, raise);\n    out.gl_Position = _184.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_184",
            "msl_buffer_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _92 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_92 >> 16) & 255), float((_92 >> 8) & 255), float(_92 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _279)\n{\n    int _283 = int(_279.fa_skin_info.y);\n    return (_283 == (-2)) ? fa_anim_header : _283;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _279, thread uint& gl_VertexIndex)\n{\n    int _293 = fa_morph_header(fa_anim_header, _279);\n    if (_293 < 0)\n    {\n        return;\n    }\n    int param = _293;\n    float4 _302 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _308 = min(int(_302.x), 64);\n    int _312 = int(_302.y);\n    int _317 = max(int(_302.z), 1);\n    int _321 = int(_302.w);\n    int _324 = _321 & 1;\n    int _325 = 1 + _324;\n    int _329 = _325 + ((_321 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _312)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _369;\n    for (int i = 0; i < _308; i++)\n    {\n        int param_1 = (_293 + 1) + (i >> 1);\n        float4 _364 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _369 = _364.xy;\n        }\n        else\n        {\n            _369 = _364.zw;\n        }\n        int _387 = ((int(_369.x) * _312) + int(gl_VertexIndex)) * _329;\n        int param_2 = _387;\n        int param_3 = _317;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _369.y);\n        if (shading)\n        {\n            if (_324 != 0)\n            {\n                int param_4 = _387 + 1;\n                int param_5 = _317;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _369.y);\n            }\n            if ((_321 & 2) != 0)\n            {\n                int param_6 = _387 + _325;\n                int param_7 = _317;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _369.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _446 = tangent;\n    float3 _448 = _446.xyz + dt;\n    tangent.x = _448.x;\n    tangent.y = _448.y;\n    tangent.z = _448.z;\n    bool _462;\n    if (shading)\n    {\n        _462 = int(_279.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _462 = shading;\n    }\n    if (_462)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_321 & 2) != 0)\n        {\n            float4 _478 = tangent;\n            float4 _480 = tangent;\n            float4 _485 = tangent;\n            float3 _487 = _485.xyz * rsqrt(fast::max(dot(_478.xyz, _480.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _487.x;\n            tangent.y = _487.y;\n            tangent.z = _487.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _279, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _279, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _214)\n{\n    float3 _156 = cross(model[1].xyz, model[2].xyz);\n    float _161 = (dot(model[0].xyz, _156) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_156 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _161, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _161), texcoord0 * _214.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _214 [[buffer(0)]], constant fa_skin& _279 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _279, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _214);\n    vertex0(param_9, raise);\n    out.gl_Position = _214.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_214",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_279",
            "msl_buffer_n": 3
          }
        ],
        "views": [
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _256 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _256) & 65535u);\n    return float((weights[i >> 1] >> _256) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _290)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_290.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _304 = int(_290.fa_skin_layout.x);\n    if (_304 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _321 = as_type<float>(weights[i]);\n            int _334 = base + ((int(joints[i]) + ((_321 < 0.0) ? 256 : 0)) * 3);\n            float _337 = abs(_321);\n            int param = _334;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _337);\n            int param_1 = _334 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _337);\n            int param_2 = _334 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _337);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _304)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _388 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_388 == 0.0)\n            {\n                break;\n            }\n            int _399 = base + (param_6 * 3);\n            total += _388;\n            int param_7 = _399;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _388);\n            int param_8 = _399 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _388);\n            int param_9 = _399 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _388);\n        }\n        if ((_304 < 8) && (total > 0.0))\n        {\n            float4 _437 = float4(total);\n            r0 /= _437;\n            r1 /= _437;\n            r2 /= _437;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _82 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_82 >> 16) & 255), float((_82 >> 8) & 255), float(_82 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _203)\n{\n    float3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * _203.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _203 [[buffer(0)]], constant fa_skin& _290 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _573 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _290);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _573;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _203);\n    vertex0(param_9, raise);\n    out.gl_Position = _203.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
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
            "inst_name": "_203",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_290",
            "msl_buffer_n": 3
          }
        ],
        "views": [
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _282 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _282) & 65535u);\n    return float((weights[i >> 1] >> _282) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _316)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_316.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _330 = int(_316.fa_skin_layout.x);\n    if (_330 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _347 = as_type<float>(weights[i]);\n            int _360 = base + ((int(joints[i]) + ((_347 < 0.0) ? 256 : 0)) * 3);\n            float _363 = abs(_347);\n            int param = _360;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _363);\n            int param_1 = _360 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _363);\n            int param_2 = _360 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _363);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _330)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _414 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_414 == 0.0)\n            {\n                break;\n            }\n            int _425 = base + (param_6 * 3);\n            total += _414;\n            int param_7 = _425;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _414);\n            int param_8 = _425 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _414);\n            int param_9 = _425 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _414);\n        }\n        if ((_330 < 8) && (total > 0.0))\n        {\n            float4 _463 = float4(total);\n            r0 /= _463;\n            r1 /= _463;\n            r2 /= _463;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _108 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_108 >> 16) & 255), float((_108 >> 8) & 255), float(_108 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _316)\n{\n    int _542 = int(_316.fa_skin_info.y);\n    return (_542 == (-2)) ? fa_anim_header : _542;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _316, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _552 = fa_morph_header(fa_anim_header, _316);\n    if (_552 < 0)\n    {\n        return;\n    }\n    int param = _552;\n    float4 _561 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _567 = min(int(_561.x), 64);\n    int _571 = int(_561.y);\n    int _576 = max(int(_561.z), 1);\n    int _580 = int(_561.w);\n    int _583 = _580 & 1;\n    int _584 = 1 + _583;\n    int _588 = _584 + ((_580 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _571)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _628;\n    for (int i = 0; i < _567; i++)\n    {\n        int param_1 = (_552 + 1) + (i >> 1);\n        float4 _623 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _628 = _623.xy;\n        }\n        else\n        {\n            _628 = _623.zw;\n        }\n        int _646 = ((int(_628.x) * _571) + int(gl_VertexIndex)) * _588;\n        int param_2 = _646;\n        int param_3 = _576;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _628.y);\n        if (shading)\n        {\n            if (_583 != 0)\n            {\n                int param_4 = _646 + 1;\n                int param_5 = _576;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _628.y);\n            }\n            if ((_580 & 2) != 0)\n            {\n                int param_6 = _646 + _584;\n                int param_7 = _576;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _628.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _705 = tangent;\n    float3 _707 = _705.xyz + dt;\n    tangent.x = _707.x;\n    tangent.y = _707.y;\n    tangent.z = _707.z;\n    bool _721;\n    if (shading)\n    {\n        _721 = int(_316.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _721 = shading;\n    }\n    if (_721)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_580 & 2) != 0)\n        {\n            float4 _737 = tangent;\n            float4 _739 = tangent;\n            float4 _744 = tangent;\n            float3 _746 = _744.xyz * rsqrt(fast::max(dot(_737.xyz, _739.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _746.x;\n            tangent.y = _746.y;\n            tangent.z = _746.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _316, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _316, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _229)\n{\n    float3 _171 = cross(model[1].xyz, model[2].xyz);\n    float _176 = (dot(model[0].xyz, _171) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_171 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _176, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _176), texcoord0 * _229.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _229 [[buffer(0)]], constant fa_skin& _316 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _840 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _316);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _316, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _840;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _229);\n    vertex0(param_12, raise);\n    out.gl_Position = _229.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 12,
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
            "inst_name": "_229",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_316",
            "msl_buffer_n": 3
          }
        ],
        "views": [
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
