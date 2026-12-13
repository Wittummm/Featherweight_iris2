// Source: https://github.com/bevyengine/bevy/blob/main/crates/bevy_core_pipeline/src/tonemapping.wesl#L35, licensed under mit

const mat3 rgb_to_ycbcr = mat3(
        0.2126,  -0.1146,  0.5,
        0.7152,  -0.3854, -0.4542,
        0.0722,   0.5,    -0.0458
    );

// This is modified, not original
float tonemap_curve(float v) {
    // Large linear part in the lows, but compresses highs.
    float v2 = v*v;
    float c = v + v2 + 5*0.5*v2*v;
    return c / (1.0 + c);
}

vec3 tonemap_curve3(vec3 v) {
    return vec3(tonemap_curve(v.r), tonemap_curve(v.g), tonemap_curve(v.b));
}

vec3 sbdt(vec3 boring_color) {
    vec3 ycbcr = rgb_to_ycbcr * boring_color;

    float bt = tonemap_curve(length(ycbcr.yz) * 2.4);
    float desat = max((bt - 0.7) * 0.8, 0.0);
    desat *= desat;

    vec3 desat_col = mix(boring_color, ycbcr.xxx, desat);

    float tm_luma = tonemap_curve(ycbcr.x);
    vec3 tm0 = boring_color * max(0.0, tm_luma / max(1e-5, luminance(boring_color)));
    vec3 tm1 = tonemap_curve3(desat_col);

    boring_color = mix(tm0, tm1, bt * bt);

    return boring_color * 0.97;
}