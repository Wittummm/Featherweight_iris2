#ifndef ssbo_main_glsl
#define ssbo_main_glsl

layout(std430, binding = 0) buffer mainSSBO {
	vec3 solarIrradiance;
	float sceneLuminance;
	float exposure;
	vec3 lunarIrradiance;
	vec3 solarRadiance;
	vec3 lunarRadiance;
	vec3 lightIrradiance;
	
	vec3 skyAverageRadiance;
	vec3 radianceCoefficients[9];
	vec3 skySHCoefficients[9];

	vec3 baseFogColor;
	float lightCompensation; 
	vec3 groundIrradiance;
	mat3 viewToWorldNormalMatrix;
};

#endif