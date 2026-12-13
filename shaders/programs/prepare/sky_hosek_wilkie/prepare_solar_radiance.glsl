// AI_HUMAN_REVIEWED_100: All lines reviewed
#include "/includes/shared/version.glsl"
layout(local_size_x = 4) in;
const ivec3 workGroups = ivec3(1, 1, 1);

#include "/includes/lib/sky/sky_hosek_wilkie.glsl"

shared vec3 coeffs[4];

void main() {
	if (!(SunZenithChanged || SkyParamsChanged || SunParamsChanged || MoonParamsChanged)) return;
    int id = int(gl_LocalInvocationIndex);

    coeffs[id] = texture(hosekWilkieSolarRadianceLUTTex, (vec3(id, previousSunElevationIndex, SkyTurbidityTerm) + 0.5)/textureSize(hosekWilkieSolarRadianceLUTTex, 0)).rgb;
    barrier();

    if (id == 0) {
        vec3 c3 = coeffs[0];
        vec3 c2 = coeffs[1];
        vec3 c1 = coeffs[2];
        vec3 c0 = coeffs[3];
        
        solarRadiance = MAX_LUMINOUS_EFFICACY*max(((c3*sunElevationX + c2)*sunElevationX + c1)*sunElevationX + c0, 0);
        
		 solarIrradiance = SunBrightnessMult*(1.0 - cosSunRadiusRadians)*2.0*PI*solarRadiance;
    }
}
