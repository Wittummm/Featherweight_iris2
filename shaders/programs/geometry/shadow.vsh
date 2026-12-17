#include "/includes/shared/version.glsl"

#include "/includes/settings/shadows.glsl"
#include "/includes/func/shadows/distortShadow.glsl"

#ifdef CUTOUT
out vec2 texCoord;
#endif

void main() {
	vec3 posView = mul(modelViewMatrix, vaPosition).xyz;
	vec4 posClip = mul(projectionMatrix, vec4(posView, 1));
	
	// CREDIT: @null for this idea. https://discord.com/channels/237199950235041794/286649185468678144/1577518412085858385
	vec3 normalsView = mul(mat3(modelViewMatrix), vaNormal);
	float distortFac = getDistortShadowBias(posClip.xyz);
	float NdotL = clamp(-normalsView.z, 0, 1);
	posClip.z -= 0.85*NdotL*distortFac/shadowMapResolution; 
	
	gl_Position.xyz = distortShadow(posClip.xyz);
	gl_Position.w = posClip.w;
	#ifdef CUTOUT
	texCoord = vaUV;
	#endif
}