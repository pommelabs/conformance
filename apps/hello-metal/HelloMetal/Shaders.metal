#include <metal_stdlib>
#include "ShaderTypes.h"
using namespace metal;

struct Varyings {
    float4 position [[position]];
    float4 color;
    float2 uv;
};

vertex Varyings triangle_vertex(uint vid [[vertex_id]],
                                constant HMVertex *vertices [[buffer(HMBufferVertices)]],
                                constant float &time [[buffer(HMBufferTime)]]) {
    float2 p = vertices[vid].position;
    float c = cos(time), s = sin(time);
    Varyings out;
    out.position = float4(c * p.x - s * p.y, s * p.x + c * p.y, 0, 1);
    out.color = vertices[vid].color;
    out.uv = p * 0.5 + 0.5;
    return out;
}

fragment float4 triangle_fragment(Varyings in [[stage_in]]) {
    // Soft stripes over the interpolated vertex colours.
    float stripes = 0.85 + 0.15 * step(0.5, fract(in.uv.x * 8.0));
    return float4(in.color.rgb * stripes, 1.0);
}

// Sums 1...n in parallel: each thread adds its index to the total.
kernel void sum_indices(device atomic_uint *total [[buffer(0)]],
                        uint i [[thread_position_in_grid]]) {
    atomic_fetch_add_explicit(total, i + 1, memory_order_relaxed);
}
