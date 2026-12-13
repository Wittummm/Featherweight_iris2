#include "/includes/shared/version.glsl"
#include "/includes/settings/pbr.glsl"

in vec4 at_tangent;

out vec2 lightCoord;
out vec3 vertPosition;
#ifdef PROGRAM_GEOMETRY_BASIC
flat out vec3 vertColor;
#else
out vec3 vertColor;
#endif
flat out vec3 vertNormal;
#ifdef PBR_ENABLED
	flat out vec4 tangent;
#endif

out vec2 texCoord;

void main() {
	vec3 posView = mul(modelViewMatrix, vaPosition).xyz;
	vec4 posClip = mul(projectionMatrix, vec4(posView, 1));
	//////////
	#if !(defined PROGRAM_GEOMETRY_SKY_BASIC || defined PROGRAM_GEOMETRY_SKY_TEXTURED)
	lightCoord = vaLightLevel;
	#endif
	lightCoord.y *= remap(0, 1, 1.0 - VanillaAOStrength, 1, vaColor.a); // Apply AO to indirect lighting(the sky light)
	
	texCoord = vaUV;
	vertPosition = posView.xyz;
	gl_Position = posClip;
	vertNormal = vaNormal;
	#ifdef PBR_ENABLED
		tangent = at_tangent;
	#endif
	vertColor = vaColor.rgb;
}