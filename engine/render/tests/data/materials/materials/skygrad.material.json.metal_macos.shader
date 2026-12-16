{
  "format": "factoria.shader/1",
  "engine": "0.66.0",
  "template": "d71f1ae80c0276a6206a65b9c4863f4878e88f14cc1dae96ca2d79dd8cd9187e",
  "slang": "metal_macos",
  "params": [
    "ground",
    "zenith"
  ],
  "textures": [],
  "kind": "sky",
  "programs": {
    "sky": {
      "vs": "#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct sky_vs_params\n{\n    float4x4 inv_view_proj;\n    float4 cam_pos;\n};\n\nstruct main0_out\n{\n    float3 ray_dir [[user(locn0)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float2 pos [[attribute(0)]];\n};\n\nvertex main0_out main0(main0_in in [[stage_in]], constant sky_vs_params& _31 [[buffer(0)]])\n{\n    main0_out out = {};\n    float4 _23 = float4(in.pos, 1.0, 1.0);\n    out.gl_Position = _23;\n    float4 _39 = _31.inv_view_proj * _23;\n    out.ray_dir = (_39.xyz / float3(_39.w)) - _31.cam_pos.xyz;\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct SkyInput\n{\n    float3 dir;\n    float3 sun_dir;\n    float time;\n};\n\nstruct SkySurface\n{\n    float3 color;\n};\n\nstruct fa_material\n{\n    float4 ground;\n    float4 zenith;\n};\n\nstruct sky_fs_params\n{\n    float4 sky_color;\n    float4 horizon_color;\n    float4 fa_sun;\n    float4 fa_time;\n    float4 fa_cspace;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float4 frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 ray_dir [[user(locn0)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid sky(thread const SkyInput& i, thread SkySurface& s, constant fa_material& _22)\n{\n    s.color = mix(_22.ground.xyz, _22.zenith.xyz, float3(fast::clamp((i.dir.y * 0.5) + 0.5, 0.0, 1.0)));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant sky_fs_params& _64 [[buffer(1)]], constant fa_material& _22 [[buffer(5)]])\n{\n    main0_out out = {};\n    float3 _50 = fast::normalize(in.ray_dir);\n    SkyInput param = SkyInput{ _50, _64.fa_sun.xyz, _64.fa_time.x };\n    SkySurface param_1 = SkySurface{ mix(_64.horizon_color.xyz, _64.sky_color.xyz, float3(powr(fast::clamp(_50.y, 0.0, 1.0), 0.550000011920928955078125))) };\n    sky(param, param_1, _22);\n    out.frag_color = float4(param_1.color * (1.0 + (3.0 * fast::clamp(_64.fa_weather.z, 0.0, 1.0))), 1.0);\n    return out;\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 80,
            "struct_name": "sky_vs_params",
            "inst_name": "_31",
            "msl_buffer_n": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_22",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 112,
            "struct_name": "sky_fs_params",
            "inst_name": "_64",
            "msl_buffer_n": 1
          }
        ]
      }
    }
  }
}
