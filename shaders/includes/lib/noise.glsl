#ifndef noise_glsl
#define noise_glsl

// Number defines what dimension it outputs in

// https://blog.demofox.org/2022/02/01/two-low-discrepancy-grids-plus-shaped-sampling-ldg-and-r2-ldg/
const float g = 1.32471795724474602596;
const float a1 = 1.0 / g;
const float a2 = 1.0 / (g * g);
const vec2 vec2a = vec2(a1, a2);

float r1(vec2 pixelPos) {
    return fract(pixelPos.x * a1 + pixelPos.y * a2);
}

vec2 r2(float index) {
    return fract(index * vec2a);
}

// https://bartwronski.com/2016/10/30/dithering-part-three-real-world-2d-quantization-dithering/
float ign1(vec2 pixelPos) {
    return fract(52.9829189 * fract(pixelPos.x * 0.06711056 + pixelPos.y * 0.00583715));
}

#endif