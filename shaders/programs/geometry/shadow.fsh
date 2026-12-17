#include "/includes/shared/version.glsl"

#ifdef CUTOUT
in vec2 texCoord;
#endif

void main() {
	discardCutout(texture(albedoAtlas, texCoord));
}