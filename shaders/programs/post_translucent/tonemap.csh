#include "/includes/shared/version.glsl"
layout (local_size_x = 16, local_size_y = 16) in;

#include "/includes/settings/pbr.glsl"
#include "/includes/func/color/srgb_conversion.glsl"
#include "/includes/func/color/luminance.glsl"
#include "/includes/func/tonemap.glsl"

#include "/includes/func/color/scotopicVision.glsl"
#include "/includes/settings/night_vision.glsl"

layout (SCENE_FORMAT) uniform image2D sceneImg;

void main() {
	ivec2 pixelPos = ivec2(gl_GlobalInvocationID.xy);
    if (any(greaterThanEqual(pixelPos, ivec2(screenSize)))) return;
    
	vec3 color = readScene(loadSceneTex(pixelPos).rgb);
	if (NightVision == On) color = scotopicVision(color);
	color *= exposure;
	
	bool shouldSRGB = tonemap(color, Tonemapper);
    if (shouldSRGB) color = linearToSRGB(color);
    
    imageStore(sceneImg, pixelPos, vec4(color, 1.0));
}