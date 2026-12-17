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

vec3 calcAtmosphericFog(float distance, vec3 viewDirectionWorld) {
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
void applyFog(inout vec3 color, float dist, vec3 fogColor, vec3 dirWorld, float light) {
	vec3 transmittance = vec3(-1);
	if (AtmosphericFog == On) {
		transmittance = calcAtmosphericFog(dist, dirWorld);
	}

	if (BorderFog == On) {
		float borderFog = calcBorderFog(dist*oneOverRenderDistance);
		transmittance *= borderFog;
	}
	if (transmittance.x == -1) return;

	fogColor = lerp(fogColor, fogColor*light, transmittance); // Account for lighting, but not in fogged areas because it looks wrong with vanilla AO.
	applyFog(color, transmittance, fogColor);
}
void applyFog(inout vec3 color, float dist, vec3 fogColor, vec3 dirWorld) {
	applyFog(color, dist, fogColor, dirWorld, 1.0);
}

#endif