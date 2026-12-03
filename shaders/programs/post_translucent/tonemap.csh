#include "/includes/shared/version.glsl"
#include "/includes/settings/pbr.glsl"
#include "/includes/func/color/srgb_conversion.glsl"
#include "/includes/func/tonemap.glsl"

layout (local_size_x = 16, local_size_y = 16) in;

layout (SCENE_FORMAT) uniform image2D sceneImg;

void main() {
	ivec2 pixelPos = ivec2(gl_GlobalInvocationID.xy);
    if (any(greaterThanEqual(pixelPos, ivec2(screenSize)))) return;
    
	vec3 color = exposure*readScene(loadSceneTex(pixelPos).rgb);

	bool shouldSRGB = tonemap(color, Tonemapper);
    if (shouldSRGB) color = linearToSRGB(color);
    
    imageStore(sceneImg, pixelPos, vec4(color, 1.0));
}