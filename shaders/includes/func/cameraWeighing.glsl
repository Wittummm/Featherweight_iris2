#ifndef cameraWeighting_glsl
#define cameraWeighting_glsl

#include "/includes/settings/camera.glsl"

// Cheap curve by me, https://www.desmos.com/3d/28ri1blxmj
float calcCenterWeighing(vec2 fragCoord, float k) { 
	vec2 uv = fragCoord - 0.5;
	return 1.0/(dot(uv, uv)*k + 1.0);
}

float calcCameraWeighing(vec2 fragCoord) {
	if (CameraWeighingStrength <= 0.0) return 1.0;
	
	return calcCenterWeighing(fragCoord, CameraWeighingStrength);
}

#endif