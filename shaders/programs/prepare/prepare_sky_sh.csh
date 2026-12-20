/* Sources:
 [1] https://seblagarde.wordpress.com/2012/01/08/pi-or-not-to-pi-in-game-lighting-equation/
 [x] https://www.ppsloan.org/publications/StupidSH36.pdf
*/
#include "/includes/shared/version.glsl"

#define SkySHSampleCount 48 // [4 8 16 20 24 28 32 40 48 54 64 72 84 96 108 120]

#if SkySHSampleCount <= 32
	#define THREAD_COUNT 32
#elif SkySHSampleCount <= 64
	#define THREAD_COUNT 64
#elif SkySHSampleCount <= 128
	#define THREAD_COUNT 128
#else
	#define THREAD_COUNT 256
#endif
layout(local_size_x = THREAD_COUNT) in;
const ivec3 workGroups = ivec3(1, 1, 1);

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

    buckets[0] = 0.282095 * value;
    buckets[1] = -0.488603 * y * value;
    buckets[2] = 0.488603 * z * value;
    buckets[3] = -0.488603 * x * value;
    buckets[4] = 1.092548 * x * y * value;
    buckets[5] = -1.092548 * y * z * value;
    buckets[6] = 0.315392 * (3.0 * z * z - 1.0) * value;
    buckets[7] = -1.092548 * x * z * value;
    buckets[8] = 0.546274 * (x * x - y * y) * value;
}

shared vec3 sharedBuckets[THREAD_COUNT][9];

void main() {
	// TODOEVENTUALLY: Could optimize by only updating on change, but it seems negligeble so im too lazy rn
    uint id = gl_LocalInvocationIndex;

	// Write buckets to global
	if (id < SkySHSampleCount) {
	    vec3 dir = fibonacciDirection(float(id), OneOverSkySHSampleCount);
	    addSH(sharedBuckets[id], dir, calcSkySH(dir));
    }
	barrier();
	
    if (id < 9) {
        vec3 total = vec3(0.0);
		// Sum this bucket from partial sums
        for (int t = 0; t < SkySHSampleCount; ++t) total += sharedBuckets[t][id];

        skySHCoefficients[id] = total * COSINE_WEIGHTS[id] * SkySHSampleArea;
    }
}