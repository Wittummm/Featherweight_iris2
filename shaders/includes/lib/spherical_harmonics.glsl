#ifndef spherical_harmonics_glsl
#define spherical_harmonics_glsl


vec3 evaluateSH(vec3 coeff[9], vec3 n) {
    float x = n.x;
    float y = n.y;
    float z = n.z;

    float b0 = 0.282095;
    float b1 = -0.488603 * y;
    float b2 = 0.488603 * z;
    float b3 = -0.488603 * x;
    float b4 = 1.092548 * x * y;
    float b5 = -1.092548 * y * z;
    float b6 = 0.315392 * (3.0 * z * z - 1.0);
    float b7 = -1.092548 * x * z;
    float b8 = 0.546274 * (x * x - y * y);

    return
        coeff[0].rgb * b0 +
        coeff[1].rgb * b1 +
        coeff[2].rgb * b2 +
        coeff[3].rgb * b3 +
        coeff[4].rgb * b4 +
        coeff[5].rgb * b5 +
        coeff[6].rgb * b6 +
        coeff[7].rgb * b7 +
        coeff[8].rgb * b8;
}

#endif