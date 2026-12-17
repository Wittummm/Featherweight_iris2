#ifndef math_const_glsl
#define math_const_glsl

#define PI 3.14159265359
#define ONE_OVER_PI 0.31830988618
#define GOLDEN_ANGLE 2.39996322972865332

#define EPSILON 0.00000001

// Source: http://www.brucelindbloom.com/index.html?Eqn_RGB_XYZ_Matrix.html
const mat3 XYZ_TO_RGB = mat3(
     3.2404542, -0.9692660,  0.0556434,
    -1.5371385,  1.8760108, -0.2040259,
    -0.4985314,  0.0415560,  1.0572252
);

#endif