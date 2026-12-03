#ifndef goldenDiskSample_glsl
#define goldenDiskSample_glsl

vec2 goldenDiskSample(float index, float oneOverCount) {
    float theta = index * 2.4;
    float r = sqrt((index + 0.5) * oneOverCount);

    return r * vec2(cos(theta), sin(theta));
}

vec2 goldenDiskSample(float index, uint count) {
    return goldenDiskSample(index, 1.0/float(count));
}

#endif