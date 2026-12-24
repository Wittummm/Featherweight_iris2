#ifndef depthToPosView_glsl
#define depthToPosView_glsl

vec3 depthToPosView(vec2 fragCoord, float depth) {
    vec4 ndc = vec4(fragCoord, depth, 1) * 2.0 - 1.0;
    vec4 clipPos = mul(gbufferProjectionInverse, ndc);
    return clipPos.xyz / clipPos.w;
}

vec3 calcViewDir(vec2 fragCoord) {
    return normalize(depthToPosView(fragCoord, -1));
}

#endif