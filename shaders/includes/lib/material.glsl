#ifndef material_glsl
#define material_glsl
#include "/includes/lib/pbr.glsl"
#include "/includes/lib/space_conversion.glsl"
#include "/includes/func/encodeDecodeNormals.glsl"

struct Material { //Note, order affects  memory
    vec3 albedo;
    float roughness;

    vec3 normals; // view space, gbuffers store in world space so its stable and doesnt change when camera rotates
    vec3 normalsWorld;
    float emission;

    vec3 f0;
    float metallic;

    float porosity; // Not physically based
    float sss; // Currently unimplemented
    float ao; // Currently unsupported
    float height; // Currently unsupported
};

// PIN: This parses the gbuffers into actual useable data
Material Mat(vec3 albedo, vec4 gbuffer0, vec4 gbuffer1) {
    float roughness = readRoughness(gbuffer0.r);
    float reflectance = gbuffer0.g;
    bool isPorosity = false;
    float porosity = readPorosity(gbuffer0.b, isPorosity);
    float emission = readEmission(gbuffer0.a);
    vec3 normals = decodeNormals(gbuffer1.rg);
    float ao = gbuffer1.b;
    float height = gbuffer1.a;
    

    return Material(
        albedo, 
        roughness, 

        worldToViewDir(normals),
        normals,
        emission,

        readReflectance(reflectance, albedo), 
        getMetallic(reflectance),

        isPorosity ? porosity : 0, // Porosity
        !isPorosity ? porosity : 0, // SSS
        ao, // AO
        height // Height
    );
}

#ifdef PBR_ENABLED
#ifdef readGBuffer_glsl
Material Mat(vec3 albedo, uvec4 gbuffer) {
    vec4 gbuffer0; vec4 gbuffer1; readGBuffer(gbuffer, gbuffer0, gbuffer1);
    return Mat(albedo, gbuffer0, gbuffer1);
}
Material Mat(vec3 albedo) {
    return Mat(albedo, gbuffer0Default, gbuffer1Default);
}
#endif
#endif


#endif