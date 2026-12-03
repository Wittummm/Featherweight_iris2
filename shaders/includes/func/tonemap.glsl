#ifndef tonemap_glsl
#define tonemap_glsl

#define REINHARD 1
#define AGX 2
#define HEJL 3
#define ACES_UNREAL 4
#define Tonemapper ACES_UNREAL // [None REINHARD AGX HEJL ACES_UNREAL]

#include "/includes/func/tonemaps/reinhard.glsl"
#include "/includes/func/tonemaps/aces_unreal.glsl"
#include "/includes/func/tonemaps/hejl.glsl"
#include "/includes/func/tonemaps/agx.glsl"

// Returns shouldGammaCorrect
bool tonemap(inout vec3 color, int tonemapper) {
    switch (tonemapper) {
	    case None: break;
        case 1: color = reinhardModified(color); break;
        case 2: color = agx(color); return false; break;
        case 3: color = hejl(color); break;
        case 4: color = aces_unreal(color); return false; break;
    }
    return true;
}

#endif 