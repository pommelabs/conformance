// Shared between Shaders.metal and Swift (the bridging header), so both
// sides agree on the vertex layout and buffer indices.
#ifndef ShaderTypes_h
#define ShaderTypes_h

// Clang vector types, which Swift imports as SIMD2<Float> and SIMD4<Float>
// and Metal reads as float2 and float4 (the same types simd/simd.h
// declares, without needing that header on the Swift side).
typedef float hm_float2 __attribute__((ext_vector_type(2)));
typedef float hm_float4 __attribute__((ext_vector_type(4)));

typedef struct {
    hm_float2 position;
    hm_float4 color;
} HMVertex;

typedef enum {
    HMBufferVertices = 0,
    HMBufferTime = 1,
} HMBufferIndex;

#endif
