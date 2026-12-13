#ifndef depthToViewPos_glsl
#define depthToViewPos_glsl

vec3 depthToViewPos(vec2 fragCoord, float depth) {
    vec4 ndc = vec4(fragCoord, depth, 1) * 2.0 - 1.0;
    vec4 clipPos = mul(gbufferProjectionInverse, ndc);
    return clipPos.xyz / clipPos.w;
}

vec3 calcViewDir(vec2 fragCoord) {
    return normalize(depthToViewPos(fragCoord, -1));
}

#endif