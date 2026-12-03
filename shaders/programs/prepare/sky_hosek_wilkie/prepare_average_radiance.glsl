#include "/includes/shared/version.glsl"
layout(local_size_x = 7) in;
const ivec3 workGroups = ivec3(1, 1, 1);

#include "/includes/lib/sky/sky_hosek_wilkie.glsl"
shared vec3 sharedControls[6];

void main() {
	if (!(SunZenithChanged || SkyParamsChanged)) return;
    int id = int(gl_LocalInvocationIndex);
    
    if (id < 6) {
	    sharedControls[id] = texture(
	        hosekWilkieRadianceLUTTex,
	        (vec3(id, SkyTurbidityTerm, SkyAlbedoTerm) + 0.5)/textureSize(hosekWilkieRadianceLUTTex, 0)
	    ).rgb;
    }
    barrier();

    if (id == 0) {
        for (int i = 0; i < 6; ++i) averageRadianceControls[i] = sharedControls[i];
    } else if (id == 6) {
		skyAverageRadiance = averageRadiance(normalizedSunElevation);
    }
}
