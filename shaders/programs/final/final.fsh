#include "/includes/shared/version.glsl"

/*
const int colortex1Format = RGB8;
*/
/*
const vec4 colortex1ClearColor = vec4(0, 0, 0, 0);
*/

layout(location = 0) out vec4 FinalScene;

void main() {
	vec2 pixelPos = gl_FragCoord.xy;
    FinalScene.rgb = loadSceneTex(ivec2(pixelPos)).rgb;
}