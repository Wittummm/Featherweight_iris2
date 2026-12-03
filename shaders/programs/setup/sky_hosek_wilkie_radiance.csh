#include "/includes/shared/version.glsl"
layout(local_size_x = 6, local_size_y = 10, local_size_z = 2) in;

#include "/programs/setup/sky_hosek_wilkie.header"

const ivec3 workGroups = ivec3(1, 1, 1);

layout (rgba16f) uniform writeonly image3D hosekWilkieRadianceLUTImg; 

void main() {
	ivec3 pos = ivec3(gl_GlobalInvocationID.xyz);
	int index = pos.x + pos.y*6 + pos.z*60; 
	
	imageStore(
		hosekWilkieRadianceLUTImg,
		pos,
		vec4(radianceR[index], radianceG[index], radianceB[index], 0)
	);
}
