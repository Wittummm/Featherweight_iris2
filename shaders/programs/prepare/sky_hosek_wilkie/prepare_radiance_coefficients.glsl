// AI_HUMAN_REVIEWED_100: All lines reviewed
#include "/includes/shared/version.glsl"
layout(local_size_x = 54) in;
const ivec3 workGroups = ivec3(1, 1, 1);

#include "/includes/lib/sky/sky_hosek_wilkie.glsl"

shared vec3 controls[9][6]; // [coefficientIndex][controlIndex]

void main() {
	if (!(SunZenithChanged || SkyParamsChanged)) return;
    int id = int(gl_LocalInvocationIndex);
    
    uint coeffId = id / 6; // 0..8
    uint ctrlId = id % 6; // 0..5

    ivec3 pos = ivec3(
        coeffId*6 + ctrlId,
        SkyTurbidityTerm,
        SkyAlbedoTerm
    );
    controls[coeffId][ctrlId] = texture(hosekWilkieCoefficientLUTTex, (vec3(pos) + 0.5)/textureSize(hosekWilkieCoefficientLUTTex, 0)).rgb;
    
    barrier();

    // 9 threads each evaluate one quintic Bezier independently
    if (id < 9) {
        vec3 groupControls[6];
        for (int c = 0; c < 6; ++c) {
            groupControls[c] = controls[id][c];
        }
        radianceCoefficients[id] = evaluateQuinticBezier(groupControls, normalizedSunElevation);
    }
}
