#include "/includes/shared/version.glsl"

layout (local_size_x = 32, local_size_y = 8) in; // We assume horizontal is more similar in code flow, so less divergence, because the horizon is horizontal

#include "/includes/settings/pbr.glsl"
#include "/includes/func/reconstructZ.glsl"
#include "/includes/func/depthToViewPos.glsl"
#include "/includes/lib/lighting.glsl"
#include "/includes/lib/material.glsl"
#include "/includes/lib/sky/sky_hosek_wilkie.glsl"
#include "/includes/lib/space_conversion.glsl"
#include "/includes/func/fog/applyFog.glsl"
#include "/includes/func/fog/calcFogColor.glsl"
#include "/includes/func/celestial/applySun.glsl"
#include "/includes/func/celestial/applyMoon.glsl"

layout (SCENE_FORMAT) uniform image2D sceneImg;

float getGroundDistance(vec3 rayOrigin, vec3 rayDir, float groundHeight) {
    return max((groundHeight - rayOrigin.y) / rayDir.y, 0.0);
}

void main() {
	if (_DebugPassIndex < DEFERRED_INDEX) return; // For debugging
	
	ivec2 pixelPos = ivec2(gl_GlobalInvocationID.xy);
    if (any(greaterThanEqual(pixelPos, ivec2(screenSize)))) return;
    vec2 fragCoord = vec2(pixelPos) * oneOverScreenSize;
    
    vec3 scene = vec3(0);

	float depth = loadOpaqueDepthTex(pixelPos);
    vec3 posView = depthToViewPos(fragCoord, depth);
    bool isSky = depth >= 1;
    
	vec3 posCamera = viewToCamera(posView);
	float dist = length(posCamera);
	vec3 dirWorld = posCamera/dist;
    
    if (!isSky) { // Render Object
	    // Prepare resources
	    scene = readScene(loadSceneTex(pixelPos));
       vec2 lightLevel = remapLight(loadLightTex(pixelPos).rg);

		vec4 gbuffer0 = gbuffer0Default; vec4 gbuffer1 = gbuffer1Default; 
		#ifdef PBR_ENABLED
		loadGBufferTex(pixelPos, gbuffer0, gbuffer1);
		#endif
		Material material = Mat(scene, gbuffer0, gbuffer1);

		// Shading
		RadianceOutput radianceOut;
		shade(scene, material, posView, lightLevel, radianceOut);
		
		// Fogging
		applyFog(scene, dist, calcFogColor(dirWorld, dist), dirWorld, lightLevel.y);
    } else {
    	// Horizon check
		if (dirWorld.y > fakeCurvature) { // Render Sky and Sun
		    scene = calcSky(dirWorld);
		    applySun(scene, dirWorld);
		    applyMoon(scene, dirWorld);
		} else { // Render Fog, dont fog sky as already included
			dist = getGroundDistance(cameraPosition, dirWorld, seaLevel); // Assume flat ground as earth curvature is so big its barely noticeable
			scene.rgb = lightIrradiance * groundAlbedo * max(dot(vec3(0,1,0), lightDirectionWorld), 0);
			
			applyFog(scene, dist, calcFogColor(dirWorld, dist), dirWorld);
		}
	}
	imageStore(sceneImg, pixelPos, writeScene(vec4(scene, 1.0))); 
    
}
