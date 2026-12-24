#ifndef internal_samplers_glsl
#define internal_samplers_glsl

#include "/includes/lib/noise.glsl"

// NOTE: This doesnt include atlss textures cuz im too lazy + aperture will likely mess em up

float sampleDepthTex(vec2 coord) {
	return texture(depthTex, coord).r;
}
float loadDepthTex(ivec2 pos) {
	return texelFetch(depthTex, pos, 0).r;
}
vec4 gatherDepthTex(vec2 coord) {
	return textureGather(depthTex, coord);
}

float sampleOpaqueDepthTex(vec2 coord) {
	return texture(opaqueDepthTex, coord).r;
}
float loadOpaqueDepthTex(ivec2 pos) {
	return texelFetch(opaqueDepthTex, pos, 0).r;
}
vec4 gatherOpaqueDepthTex(vec2 coord) {
	return textureGather(opaqueDepthTex, coord);
}

float sampleOpaqueWorldDepthTex(vec2 coord) {
	return texture(opaqueWorldDepthTex, coord).r;
}
float loadOpaqueWorldDepthTex(ivec2 pos) {
	return texelFetch(opaqueWorldDepthTex, pos, 0).r;
}
vec4 gatherOpaqueWorldDepthTex(vec2 coord) {
	return textureGather(opaqueWorldDepthTex, coord);
}

#include "/includes/func/buffers/readWriteScene.glsl"
vec3 sampleSceneTex(vec2 coord) {
	return texture(sceneTex, coord).rgb;
}
vec3 loadSceneTex(ivec2 pos) {
	return texelFetch(sceneTex, pos, 0).rgb;
}
vec3 loadSceneTex(ivec2 pos, int lod) {
	return texelFetch(sceneTex, pos, lod).rgb;
}
vec3 sampleSceneAccumTex(vec2 coord) {
	return texture(sceneAccumTex, coord).rgb;
}
vec3 loadSceneAccumTex(ivec2 pos) {
	return texelFetch(sceneAccumTex, pos, 0).rgb;
}
vec3 loadSceneAccumTex(ivec2 pos, int lod) {
	return texelFetch(sceneAccumTex, pos, lod).rgb;
}

#include "/includes/func/buffers/readWriteGBuffer.glsl"
void sampleGBufferTex(vec2 coord, out vec4 gbuffer0, out vec4 gbuffer1) {
	readGBuffer(texture(gbufferTex, coord), gbuffer0, gbuffer1);
}
void loadGBufferTex(ivec2 pos, out vec4 gbuffer0, out vec4 gbuffer1) {
	readGBuffer(texelFetch(gbufferTex, pos, 0), gbuffer0, gbuffer1);
}

vec2 writeLight(vec2 coord, vec2 pixelPos) {
	return sqrt(coord) + ign1(pixelPos)/255.0 - 0.5/255.0;
}
vec4 sampleLightTex(vec2 coord) {
	vec2 light = texture(lightTex, coord).rg;
	return (light*light).rggg;
}
vec4 loadLightTex(ivec2 pos) {
	vec2 light = texelFetch(lightTex, pos, 0).rg;
	return (light*light).rggg;
}

vec2 remapLight(vec2 light) { // Remap into range (Stylization)
	return light * light * light;
}

vec4 sampleShadowColorTex(vec2 coord, int cascade) {
	return texture(shadowColorTex, coord);
}
vec4 loadShadowColorTex(ivec2 pos, int cascade) {
	return texelFetch(shadowColorTex, pos, 0);
}
#endif