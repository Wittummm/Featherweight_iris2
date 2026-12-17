#ifndef goldenDiskSample_glsl
#define goldenDiskSample_glsl

const float COS_GOLDEN_ANGLE = cos(GOLDEN_ANGLE);
const float SIN_GOLDEN_ANGLE = sin(GOLDEN_ANGLE);

vec2 nextGoldenDiskDirection(vec2 dir) {// Alternative that doesnt require sin/cos
    return vec2(
        dir.x * COS_GOLDEN_ANGLE - dir.y * SIN_GOLDEN_ANGLE,
        dir.y * COS_GOLDEN_ANGLE + dir.x * SIN_GOLDEN_ANGLE
    );
}

float goldenDiskRadius(float index, float oneOverCount) {
	return sqrt((index + 0.5) * oneOverCount);
}

vec2 goldenDiskSample(float index, float oneOverCount) {
    float theta = index * 2.4;
    float r = sqrt((index + 0.5) * oneOverCount);

    return r * vec2(cos(theta), sin(theta));
}

vec2 goldenDiskSample(float index, uint count) {
    return goldenDiskSample(index, 1.0/float(count));
}

#endif