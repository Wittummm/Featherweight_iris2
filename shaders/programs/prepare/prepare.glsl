#include "/includes/shared/version.glsl"
layout(local_size_x = 1) in;
const ivec3 workGroups = ivec3(1, 1, 1);

#include "/includes/lib/sky/sky_hosek_wilkie.glsl"

void main() {
    fogColor = calcSky(remap(0, 256, 0.02, 0.2, cameraAltitude)); // Arbitrary constants to change fog color as camera altitude changes
}
