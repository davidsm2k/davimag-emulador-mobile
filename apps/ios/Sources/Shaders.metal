#include <metal_stdlib>
using namespace metal;
struct VSOut { float4 pos [[position]]; float2 uv; };
vertex VSOut v_main(uint vid [[vertex_id]], constant float4 *verts [[buffer(0)]]) {
  VSOut o;
  float4 v = verts[vid];      // x, y, u, v
  o.pos = float4(v.x, v.y, 0.0, 1.0);
  o.uv = float2(v.z, v.w);
  return o;
}
fragment float4 f_main(VSOut in [[stage_in]], texture2d<float> tex [[texture(0)]]) {
  constexpr sampler s(mag_filter::nearest, min_filter::linear, address::clamp_to_edge);
  return tex.sample(s, in.uv);
}
