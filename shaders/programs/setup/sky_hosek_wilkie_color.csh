#include "/includes/shared/version.glsl"
layout(local_size_x = 9, local_size_y = 10, local_size_z = 2) in;

#include "/programs/setup/sky_hosek_wilkie.header"

const ivec3 workGroups = ivec3(6, 1, 1);

layout (rgba16f) uniform writeonly image3D hosekWilkieCoefficientLUTImg;

void main() {
    ivec3 pos = ivec3(gl_GlobalInvocationID.xyz);

    int coefficient = pos.x / 6;
    int ctrl = pos.x % 6;
    int turbidity = pos.y;
    int albedo = pos.z;

    int index = albedo * 540 + turbidity * 54 + ctrl * 9 + coefficient;

    imageStore(
        hosekWilkieCoefficientLUTImg,
        pos,
        vec4(colorR[index], colorG[index], colorB[index], 0)
    );
}
