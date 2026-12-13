// Converts slang syntax to glsl

// AI_HUMAN_REVIEWED_50: Below is completed by AI, cuz its just labor

#define lerp(a,b,t) (mix(a,b,t))

vec2 mul(mat2 m, vec2 v) { return m * v; }
vec3 mul(mat3 m, vec3 v) { return m * v; }
vec4 mul(mat4 m, vec4 v) { return m * v; }

vec2 mul(vec2 v, mat2 m) { return v * m; }
vec3 mul(vec3 v, mat3 m) { return v * m; }
vec4 mul(vec4 v, mat4 m) { return v * m; }

mat2 mul(mat2 a, mat2 b) { return a * b; }
mat3 mul(mat3 a, mat3 b) { return a * b; }
mat4 mul(mat4 a, mat4 b) { return a * b; }

vec4 mul(mat3x4 m, vec3 v) { return m * v; }
vec3 mul(mat4x3 m, vec4 v) { return m * v; }
mat3 mul(mat4x3 a, mat3x4 b) { return a * b; }