#include "/includes/shared/version.glsl"

#include "/includes/settings/shadows.glsl"
#include "/includes/func/shadows/distortShadow.glsl"

out vec3 vertColor;
out vec2 texCoord;

void main() {
	vec3 posView = mul(modelViewMatrix, vaPosition).xyz;
	vec4 posClip = mul(projectionMatrix, vec4(posView, 1));
	
	gl_Position.xyz = distortShadow(posClip.xyz);
	gl_Position.w = posClip.w;
	texCoord = vaUV;
	vertColor = vaColor.rgb;
}