#ifndef linearizeDepth_glsl
#define linearizeDepth_glsl

// Outputs in world unitd

float linearizeDepth(float depth, float n, float f) {
    return (n * f) / (depth * (n - f) + f);
}

vec4 linearizeDepth(vec4 depth, float n, float f) {
    return (n * f) / (depth * (n - f) + f);
}

#endif