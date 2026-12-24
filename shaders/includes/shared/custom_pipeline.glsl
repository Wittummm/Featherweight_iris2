#ifndef pipeline_defines_glsl
#define pipeline_defines_glsl

#include "/includes/shared/buffers/ssbo_main.glsl"
#include "/includes/shared/internal/slang_to_glsl.glsl"

// Specific to Featherweight
/*
const int colortex0Format = R11F_G11F_B10F;
*/
/*
const int colortex3Format = R11F_G11F_B10F;
const bool colortex3Clear = false;
*/
#define SCENE_FORMAT r11f_g11f_b10f  // Must be lowercase, or else will fail on some drivers // should find a better place to put this in

// Uniforms
/// POINT: Even though these are built in uniforms, they are put here as they are non static, the samplers require changing type according to texture format ie `usampler2D` and `sampler2D`
uniform sampler2D colortex0; // Scene
uniform sampler2D colortex1; // Lightmap
uniform usampler2D colortex2; // PBR data
uniform sampler2D colortex3; // Scene Accumulation 

uniform sampler3D hosekWilkieCoefficientLUTTex;
uniform sampler3D hosekWilkieRadianceLUTTex;
uniform sampler3D hosekWilkieSolarRadianceLUTTex;

uniform sampler2D shadowcolor0;
//// Custom Built In uniforms
uniform vec2 screenSize;
uniform vec2 oneOverScreenSize;

uniform float seaLevel;
uniform float cameraAltitude;

uniform vec3 lightPosition;
uniform vec3 moonDirection;
uniform vec3 sunDirection;
uniform vec3 lightDirection;
uniform vec3 upDirection;

uniform vec3 sunDirectionWorld;
uniform vec3 moonDirectionWorld;
uniform vec3 lightDirectionWorld;

uniform sampler2D lightMapTex;

uniform vec2 shadowMapSize;

uniform float renderDistance;
uniform float renderDistance2;
uniform float oneOverRenderDistance;
uniform float oneOverRenderDistance2;

uniform float nearPlane;
uniform float farPlane;
uniform vec2 fov;

uniform float smoothFrameTime;

uniform vec3 vanillaFogColor;
uniform float vanillaFogStart;
uniform float vanillaFogEnd;
uniform vec3 vanillaSkyColor;

uniform float cameraAltitude;
uniform vec2 cameraLightLevel;
/// Custom uniforms
uniform bool IsFirstFrame;
//// Changes
uniform bool SkyParamsChanged;
uniform bool SunZenithChanged;
uniform bool SunParamsChanged;
uniform bool MoonParamsChanged;

uniform float normalizedSunElevation;
uniform float previousSunElevationIndex;
uniform float sunElevationX;

uniform float normalizedMoonElevation;
uniform float previousMoonElevationIndex;
uniform float moonElevationX;

uniform vec3 groundAlbedo;
uniform vec3 FogExtinction;
uniform float SkyTurbidityTerm;

uniform float fakeCurvature;
uniform float SunBrightnessMult;
uniform float sunRadiusRadians;
uniform float sinSunRadiusRadians;
uniform float cosSunRadiusRadians;

uniform float moonIllumination;
uniform float MoonBrightnessMult;
uniform float moonRadiusRadians;
uniform float sinMoonRadiusRadians;
uniform float cosMoonRadiusRadians;

uniform float moonToSunRadianceRatio;

uniform float minLogLuminance;
uniform float logLuminanceRange;
uniform float oneOverLogLuminanceRange;

uniform float ExposureCompensationExp2;
uniform float LuminanceScale;

uniform float OneOverSkySHSampleCount;
uniform float SkySHSampleArea;

uniform int jitterIndex;
uniform vec2 pixelJitter;

// Custom behavior
#ifdef CUTOUT
    #define discardCutout(color) if (color.a < alphaTestRef) { discard; }
#else
    #define discardCutout(color)
#endif

/// Helper functions
float unlerp(float min, float max, float value) {
    return (value - min) / (min - max);
}

float remap(float inMin, float inMax, float outMin, float outMax, float value) {
    return lerp(outMin, outMax, (value - inMin) / (inMax - inMin));
}

float log10(float x) {
    return log2(x) / log2(10.0);
}
// Variables
#define sceneTex colortex0
#define sceneImg colorimg0
#define lightTex colortex1
#define lightImg colorimg1
#define gbufferTex colortex2
#define gbufferImg colorimg2
#define sceneAccumTex colortex3
#define sceneAccumImg colorimg3

#define shadowMap shadowtex0
#define shadowMapFiltered shadowtex0HW
#define opaqueShadowMap shadowtex1
#define opaqueShadowMapFiltered shadowtex1HW
#define shadowMapSize vec2(shadowMapResolution, shadowMapResolution)
#define shadowColorTex shadowcolor0
#define shadowColorImg shadowcolorimg0

#define depthTex depthtex0
#define opaqueDepthTex depthtex1
#define opaqueWorldDepthTex depthtex2

#define albedoAtlas gtexture
#define normalsAtlas normals
#define specularAtlas specular

/* Convert "core" vars to compatiblity profile, always use compatibility profile!(at least for final code :3)
Short docs for this:
You can assume each of the defines below are "ghost" vertex attributes where you dont need to define the input vertex attribute and that it is magically patched in.
Note that these dont follow Iris core profile 1:1, but a custom one by Featherweight
*/
#define vaPosition gl_Vertex // vec4
#define modelViewMatrix gl_ModelViewMatrix // mat4
#define projectionMatrix gl_ProjectionMatrix // mat4
#define normalMatrix gl_NormalMatrix // mat3
#define vaColor gl_Color // vec4
#define vaNormal gl_Normal // vec3
#define vaUV gl_MultiTexCoord0.xy // vec2 fix rhis
// no vaUV1 for now cuz its behavior is bad in both core and compat(its a fake uniform)

#define vaLightLevel gl_MultiTexCoord1.xy/240.0 // Divide by 240 cuz we want 0 as minimum instead of 1/32 or whatever

#include "/includes/shared/math_const.glsl"
#include "/includes/shared/internal/samplers.glsl"
#include "/includes/settings/debug.glsl"

// Implementation of pass index as iris doesnt let you actually disable programs
#define DEFERRED_INDEX 55

#define disable(i) (_DebugPassIndex < i ? vec4(0) : gl_Vertex)

#ifdef PROGRAM_GEOMETRY_BASIC
	#define vaPosition disable(36)
#endif
#ifdef PROGRAM_GEOMETRY_LINE
	#define vaPosition disable(37)
#endif
#ifdef PROGRAM_GEOMETRY_TEXTURED
	#define vaPosition disable(38)
#endif
#ifdef PROGRAM_GEOMETRY_TEXTURED_LIT
	#define vaPosition disable(39)
#endif
#ifdef PROGRAM_GEOMETRY_PARTICLES
	#define vaPosition disable(40)
#endif
#ifdef PROGRAM_GEOMETRY_SKY_BASIC
	#define vaPosition disable(41)
#endif
#ifdef PROGRAM_GEOMETRY_SKY_TEXTURED
	#define vaPosition disable(42)
#endif
#ifdef PROGRAM_GEOMETRY_TERRAIN
	#define vaPosition disable(44)
#endif
#ifdef PROGRAM_GEOMETRY_TERRAIN_SOLID
	#define vaPosition disable(45)
#endif
#ifdef PROGRAM_GEOMETRY_TERRAIN_CUTOUT
	#define vaPosition disable(46)
#endif
#ifdef PROGRAM_GEOMETRY_DAMAGED_BLOCK
	#define vaPosition disable(47)
#endif
#ifdef PROGRAM_GEOMETRY_BLOCK_ENTITY
	#define vaPosition disable(48)
#endif
#ifdef PROGRAM_GEOMETRY_BEACON_BEAM
	#define vaPosition disable(49)
#endif
#ifdef PROGRAM_GEOMETRY_ENTITY
	#define vaPosition disable(50)
#endif
#ifdef PROGRAM_GEOMETRY_LIGHTING
	#define vaPosition disable(51)
#endif
#ifdef PROGRAM_GEOMETRY_GLINT
	#define vaPosition disable(52)
#endif
#ifdef PROGRAM_GEOMETRY_EYE
	#define vaPosition disable(53)
#endif
#ifdef PROGRAM_GEOMETRY_HAND
	#define vaPosition disable(54)
#endif

#ifdef PROGRAM_GEOMETRY_CLOUD
	#define vaPosition disable(DEFERRED_INDEX + 1)
#endif
#ifdef PROGRAM_GEOMETRY_TERRAIN_TRANSLUCENT
	#define vaPosition disable(DEFERRED_INDEX + 2)
#endif
#else

////
#endif
