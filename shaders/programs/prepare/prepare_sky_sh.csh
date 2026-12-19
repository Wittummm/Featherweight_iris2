/* Sources:
 [1] https://seblagarde.wordpress.com/2012/01/08/pi-or-not-to-pi-in-game-lighting-equation/
 [x] https://www.ppsloan.org/publications/StupidSH36.pdf
*/
#include "/includes/shared/version.glsl"

#define THREAD_COUNT 64
layout(local_size_x = THREAD_COUNT) in;

#include "/includes/lib/sky/sky_hosek_wilkie.glsl"

const float COSINE_WEIGHTS[] = {
    PI, 2.0 * PI/3.0, 2.0 * PI/3.0, 2.0 * PI/3.0,
    PI/4.0, PI/4.0, PI/4.0, PI/4.0, PI/4.0
};

vec3 fibonacciDirection(float index, float oneOverCount) {
    float y = 1.0 - (index*2.0 + 1.0) * oneOverCount;
    float r = sqrt(max(0.0, 1.0 - y * y));
    float angle = GOLDEN_ANGLE * index;
    return vec3(cos(angle) * r, y, sin(angle) * r);
}

void addSH(inout vec3 buckets[9], vec3 dir, vec3 value) {
    float x = dir.x;
    float y = dir.y;
    float z = dir.z;

    buckets[0] += 0.282095 * value;
    buckets[1] += -0.488603 * y * value;
    buckets[2] += 0.488603 * z * value;
    buckets[3] += -0.488603 * x * value;
    buckets[4] += 1.092548 * x * y * value;
    buckets[5] += -1.092548 * y * z * value;
    buckets[6] += 0.315392 * (3.0 * z * z - 1.0) * value;
    buckets[7] += -1.092548 * x * z * value;
    buckets[8] += 0.546274 * (x * x - y * y) * value;
}

shared vec3 sharedBuckets[THREAD_COUNT][9];

#define SkySHSampleCount 24 // [4 8 16 20 24 28 32 40 48 54 64 72 84 96 108 120]

void main() {
	// TODOEVENTUALLY: Could optimize by only updating on change, but it seems negligeble so im too lazy rn
    uint id = gl_LocalInvocationIndex;

    vec3 buckets[9];
    for (int i = 0; i < 9; ++i) buckets[i] = vec3(0.0);

	// Sum local buckets
    for (uint i = id; i < SkySHSampleCount; i += THREAD_COUNT) {
        vec3 dir = fibonacciDirection(float(i), OneOverSkySHSampleCount);
        addSH(buckets, dir, calcSkySH(dir));
    }

	// Write buckets to global
    for (int b = 0; b < 9; ++b) sharedBuckets[id][b] = buckets[b];
    barrier();

    if (id == 0) {
        for (int b = 0; b < 9; ++b) {
            vec3 total = vec3(0.0);
			// Sum this bucket from partial sums
            for (int t = 0; t < THREAD_COUNT; ++t) total += sharedBuckets[t][b];
            skySHCoefficients[b] = total * COSINE_WEIGHTS[b] * SkySHSampleArea;
        }
    }
}