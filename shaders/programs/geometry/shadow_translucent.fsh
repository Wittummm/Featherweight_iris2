#if SHADOW_COLOR == On

#include "/includes/shared/version.glsl"
#include "/includes/func/color/srgb_conversion.glsl"
#include "/includes/settings/shadows.glsl"

in vec3 vertColor;
in vec2 texCoord;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 Color;

void main() {
	vec4 albedo = srgbToLinear(vec4(vertColor, 1.0) * texture(albedoAtlas, texCoord));
	
	Color.rgb = lerp(vec3(1.0), albedo.rgb, albedo.a);
}

#else
#include "/programs/geometry/shadow.fsh"
#endif