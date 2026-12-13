vec3 reinhard(vec3 color) {
    return color / (color + 1.0);
}

vec3 reinhardModified(vec3 x) {
    const vec3 L_white = vec3(2 );
    return (x * (1.0 + x / (L_white * L_white))) / (1.0 + x);
}

#include "/includes/func/color/luminance.glsl"

// https://64.github.io/tonemapping/
vec3 reinhardJodie(vec3 v) {
	float l = luminance(v);
    vec3 tv = v / (1.0f + v);
    return lerp(v / (1.0f + l), tv, tv);
}