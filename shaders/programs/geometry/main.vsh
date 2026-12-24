#include "/includes/shared/version.glsl"

#include "/includes/settings/pbr.glsl"
#include "/includes/settings/taa.glsl"
#include "/includes/func/encodeDecodeNormals.glsl"
#include "/includes/lib/noise.glsl"

in vec4 at_tangent;

out vec2 texCoord;
out vec2 lightCoord;

#ifdef PROGRAM_GEOMETRY_BASIC
flat out vec3 vertColor;
#else
out vec3 vertColor;
#endif
out float ao;

flat out vec2 vertNormal;
#ifdef PBR_ENABLED
flat out vec4 tangent;
#endif

void main() {
	vec3 posView = mul(modelViewMatrix, vaPosition).xyz;
	vec4 posClip = mul(projectionMatrix, vec4(posView, 1));
	
	if (TAA) posClip.xy += pixelJitter;
	
	gl_Position = posClip;
	//////////
	#if !(defined PROGRAM_GEOMETRY_SKY_BASIC || defined PROGRAM_GEOMETRY_SKY_TEXTURED)
	lightCoord = vaLightLevel;
	ao = vaColor.a;
	#endif
	
	texCoord = vaUV;
	vertColor = vaColor.rgb;

	vertNormal = encodeNormals(mul(viewToWorldNormalMatrix, vaNormal));
	#ifdef PBR_ENABLED
		tangent.xyz = normalize(mul(viewToWorldNormalMatrix, at_tangent.xyz));
		tangent.w = at_tangent.w;
	#endif
}