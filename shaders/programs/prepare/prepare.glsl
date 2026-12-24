#include "/includes/shared/version.glsl"
layout(local_size_x = 1) in;
const ivec3 workGroups = ivec3(1, 1, 1);

#include "/includes/lib/sky/sky_hosek_wilkie.glsl"
#include "/includes/func/color/scotopicVision.glsl"

void main() {
    baseFogColor = calcSky(remap(0, 5000, 0, 0.2, cameraAltitude)); // Arbitrary constants to change fog color as camera altitude changes
    
    lightCompensation = (lightIrradiance.x/((1.0 - cos(radians(0.25)))*2.0*PI*solarRadiance.x)); // Difference should only be luminance no rgb, so can safely assume any channel
    
    // NOTE: Cuz we cant change the shadow light direction, we have to fade it to night before it switches the shadow light from sun to moon, TODOIMPROCE: ideally it should switch when there is no more sun radiance left
    float t = clamp(sunDirectionWorld.y / 0.01, 0, 1);
    lightIrradiance = lerp(lunarIrradiance, solarIrradiance, t*t*t); // Artistic fading
    groundIrradiance = lightIrradiance * groundAlbedo * max(lightDirection.y, 0);
	viewToWorldNormalMatrix = mul(mat3(gbufferModelView), mat3(gbufferModelViewInverse)); // View to World
}
