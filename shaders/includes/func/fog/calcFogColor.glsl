#ifndef calcFogColor_glsl
#define calcFogColor_glsl

#include "/includes/lib/sky/sky_hosek_wilkie.glsl"

// NOTE: Below is super artistic and not realistic at all lol
vec3 calcFogColor(vec3 dirWorld, float dist) {
	float alpha = min(sqrt(sqrt(dist/FogVisibilityDistance)), 1);
	vec3 skyColor = calcSky(0, min(smoothstep(0, renderDistance*1.25, dist), 1)*dot(lightDirectionWorld, dirWorld)); // Should have sun influence when out of render distance, but flat color on geometry

	return lerp(baseFogColor, skyColor, alpha);
}

#endif