#ifndef calcFog_glsl
#define calcFog_glsl

#include "/includes/settings/fog.glsl"

// PIN: Fog functions
vec3 calcAtmosphericFog(float distance, vec3 viewDirectionWorld, float eyeHeight, vec3 extinction) {
	float viewDirY = viewDirectionWorld.y;
	vec3 opticalDepth = distance * extinction;
	vec3 transmittance = exp(-opticalDepth);

	return transmittance;
}

vec3 calcAtmosphericFog(float distance, vec3 fogColor, vec3 viewDirectionWorld) {
	return calcAtmosphericFog(distance, viewDirectionWorld, cameraAltitude, FogExtinction*FogDensity);
}

float calcBorderFog(float distNormalized, float start, float end) {
	return 1-smoothstep(start, end, distNormalized);
}
float calcBorderFog(float distNormalized) {
	return calcBorderFog(distNormalized, BorderFogStart, max(BorderFogEnd, BorderFogStart));
}

void applyFog(inout vec3 color, vec3 transmittance, vec3 fogColor) {
    color = color*transmittance + fogColor*(1.0 - transmittance);
}
void applyFog(inout vec3 color, float dist, vec3 fogColor, vec3 dirWorld) {
	vec3 transmittance = vec3(1);
	if (AtmosphericFog == On) {
	transmittance = calcAtmosphericFog(dist, fogColor, dirWorld);
	}

	if (BorderFog == On) {
		transmittance *= calcBorderFog(dist*oneOverRenderDistance);
	}

	applyFog(color, transmittance, fogColor);
}

#endif