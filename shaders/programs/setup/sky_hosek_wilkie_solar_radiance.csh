#include "/includes/shared/version.glsl"
layout(local_size_x = 2, local_size_y = 45, local_size_z = 2) in; // order(k), elevation segment, turbidity

#include "/programs/setup/sky_hosek_wilkie_solar_radiance.header"

const ivec3 workGroups = ivec3(2, 1, 5);

layout (rgba32f) uniform writeonly image3D hosekWilkieSolarRadianceLUTImg; 

void main() {
	ivec3 pos = ivec3(gl_GlobalInvocationID.xyz);
	int index = pos.x + pos.y*4 + pos.z*180;
	
	imageStore(
		hosekWilkieSolarRadianceLUTImg,
		pos,
		vec4(solarR[index], solarG[index], solarB[index], 0)
	);
}
