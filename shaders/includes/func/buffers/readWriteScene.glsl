// Allows for intercepting values written to fbo.

#ifndef readWriteScene_glsl
#define readWriteScene_glsl

#define COMPRESSION_FACTOR (3 * LuminanceScale) // INTERNAL, dont edit. Get range of 65000 * x

vec3 readScene(vec3 compressed) {
    return compressed * COMPRESSION_FACTOR;
}
vec3 writeScene(vec3 linear) {
    return linear * (1.0/COMPRESSION_FACTOR);
}

vec4 readScene(vec4 compressed) {
    return vec4(readScene(compressed.rgb), compressed.a);
}
vec4 writeScene(vec4 linear) {
    return vec4(writeScene(linear.rgb), linear.a);
}

#endif