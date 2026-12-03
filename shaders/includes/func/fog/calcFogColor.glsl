#ifndef calcFogColor_glsl
#define calcFogColor_glsl

#include "/includes/lib/sky/sky_hosek_wilkie.glsl"

// NOTE: Below is super artistic and not realistic at all lol
vec3 calcFogColor(vec3 dirWorld, float dist) {
	float alpha = max(smoothstep(0, 0.7, -dirWorld.y), 1-smoothstep(1, 1.4, dist*oneOverRenderDistance));
	vec3 dir = normalize( vec3(dirWorld.x, remap(0, 5000, 0, 0.15, cameraAltitude), dirWorld.z) );
	vec3 skyColor = calcSky(dir.y, dot(dir, sunDirectionWorld) );
	
	return mix(skyColor, fogColor, alpha);
}

#endif