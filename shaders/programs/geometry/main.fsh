#include "/includes/shared/version.glsl"
#include "/includes/func/encodeDecodeNormals.glsl"
#include "/includes/func/reconstructZ.glsl"
#include "/includes/settings/pbr.glsl"
#include "/includes/lib/space_conversion.glsl"
#include "/includes/func/pixelize.glsl"
#include "/includes/lib/material.glsl"
#include "/includes/lib/lighting.glsl"
#include "/includes/func/color/srgb_conversion.glsl"
#include "/includes/func/fog/applyFog.glsl"
#include "/includes/func/fog/calcFogColor.glsl"
#include "/includes/settings/debug.glsl"

/*
New varyings

flat float uint flatData -> normals, tangent

vec2 texCoord x
vec2 lightLevel x
vec3 vertColor x
float ao x
*/

in vec2 texCoord;
in vec2 lightCoord;

#ifdef PROGRAM_GEOMETRY_BASIC
flat in vec3 vertColor;
#else
in vec3 vertColor;
in float ao;
#define HAS_AO
#endif

// TODOIMPROVE: can pack into a single uint: 16 bits, normal, 14bits tangent, 1 bit handiness
flat in vec2 vertNormal; 
#ifdef PBR_ENABLED
flat in vec4 tangent;
#endif


#ifdef PBR_ENABLED
/* RENDERTARGETS: 0,1,2 */
layout(location = 0) out vec4 Scene;
layout(location = 1) out vec2 LightLevel;
layout(location = 2) out uvec4 Gbuffer;
#else
/* RENDERTARGETS: 0,1 */
layout(location = 0) out vec4 Scene;
layout(location = 1) out vec2 LightLevel;
#endif

#ifdef PBR_ENABLED
mat3 tbnNormalTangent(vec3 normal, vec4 tangent) {
    mat3 tbnMatrix;
    tbnMatrix[0] = tangent.xyz;
    tbnMatrix[2] = normal;
    tbnMatrix[1] = cross(tbnMatrix[0], tbnMatrix[2]) * tangent.w;
    return tbnMatrix;
}
#endif

void main() {
	vec2 dx = dFdx(texCoord);
	vec2 dy = dFdy(texCoord);

    Scene = textureGrad(albedoAtlas, texCoord, dx, dy);
    discardCutout(Scene); // discard will trash derivatives but not ensure it will terminate, so we store derivatives beforehand.
    Scene = srgbToLinear(vec4(vertColor.rgb, 1) * Scene); // Linearize, as we work in linear rgb
    LightLevel = writeLight(lightCoord, gl_FragCoord.xy);
    
    #ifdef PBR_ENABLED
        mat3 tbn = tbnNormalTangent(decodeNormals(vertNormal), tangent);
        
        vec4 gbuffer0 = textureGrad(specularAtlas, texCoord, dx, dy);
        vec4 gbuffer1 = textureGrad(normalsAtlas, texCoord, dx, dy);
        
        vec2 normal = (gbuffer1.rg * 2.0) - 1.0;
        gbuffer1.rg = encodeNormals(tbn * reconstructZ(normal * NormalMapStrength)); // Remap normals from texture to view space
        #ifdef HAS_AO
        gbuffer1.b *= ao; // Add on vanilla AO
        #endif
        
        Gbuffer = writeGBuffer(gbuffer0, gbuffer1);
    #else
	    vec4 gbuffer0 = gbuffer0Default;
	    vec4 gbuffer1 = gbuffer1Default;
    #endif

	#ifdef FORWARD
		vec3 posNDC = gl_FragCoord.xyz * vec3(oneOverScreenSize*2.0, 2.0) - 1.0;
		vec4 posClip = mul(gbufferProjectionInverse, vec4(posNDC, 1)); 
		vec3 posView = posClip.xyz/posClip.w;
		vec3 posCamera = viewToCamera(posView);
		
		float dist = length(posCamera);
		vec3 dirWorld = posCamera/dist;
		vec2 lightLevel = remapLight(lightCoord);
	
		Material material = Mat(Scene.rgb, gbuffer0, gbuffer1);

		RadianceOutput radianceOut;
		shade(Scene.rgb, material, posView, lightLevel, radianceOut);

		applyFog(Scene.rgb, dist, calcFogColor(dirWorld, dist), dirWorld, lightLevel.y);
	#endif
	
	if (_WhiteAlbedo) Scene.rgb = vec3(1);
	Scene = writeScene(Scene);
}
