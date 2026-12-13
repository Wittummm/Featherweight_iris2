#ifndef tonemap_glsl
#define tonemap_glsl

#include "/includes/settings/tonemap.glsl"
#include "/includes/func/tonemaps/reinhard.glsl"
#include "/includes/func/tonemaps/agx.glsl"
#include "/includes/func/tonemaps/sbdt.glsl"

// Returns shouldGammaCorrect
bool tonemap(inout vec3 color, int tonemapper) {
    switch (tonemapper) {
	    case None: break;
        case 1: color = reinhardModified(color); break;
        case 2: color = sbdt(color); break;
        case 3: color = agx(color); return false; break;
    }
    return true;
}

#endif 