// Shared between Shaders.metal and Swift (the bridging header), so both
// sides agree on the vertex layout and buffer indices.
#ifndef ShaderTypes_h
#define ShaderTypes_h

#include <simd/simd.h>

typedef struct {
    vector_float2 position;
    vector_float4 color;
} HMVertex;

typedef enum {
    HMBufferVertices = 0,
    HMBufferTime = 1,
} HMBufferIndex;

#endif
