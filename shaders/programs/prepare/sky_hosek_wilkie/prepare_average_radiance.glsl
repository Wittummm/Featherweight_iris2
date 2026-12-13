#include "/includes/shared/version.glsl"
layout(local_size_x = 6) in;
const ivec3 workGroups = ivec3(1, 1, 1);

#include "/includes/lib/sky/sky_hosek_wilkie.glsl"
shared vec3 sharedControls[6];

void main() {
	if (!(SunZenithChanged || SkyParamsChanged)) return;
    int id = int(gl_LocalInvocationIndex);
    
	sharedControls[id] = texture(
        hosekWilkieRadianceLUTTex,
        (vec3(id, SkyTurbidityTerm, SkyAlbedoTerm) + 0.5)/textureSize(hosekWilkieRadianceLUTTex, 0)
    ).rgb;

    barrier();

    if (id == 0) {
		skyAverageRadiance = MAX_LUMINOUS_EFFICACY*averageRadiance(normalizedSunElevation, sharedControls);
    }
}
