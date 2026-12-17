#include "/includes/shared/version.glsl"

/*
const int colortex1Format = RGB8;
*/
/*
const vec4 colortex1ClearColor = vec4(0, 0, 0, 0);
*/

layout(location = 0) out vec4 FinalScene;

void main() {
    FinalScene.rgb = loadSceneTex(ivec2(gl_FragCoord.xy)).rgb;
}