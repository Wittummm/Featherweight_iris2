#ifndef ssbo_main_glsl
#define ssbo_main_glsl

layout(std430, binding = 0) buffer mainSSBO {
	vec3 solarIrradiance;
	float sceneLuminance;
	float exposure;
	vec3 lunarIrradiance;
	vec3 solarRadiance;
	vec3 lunarRadiance;
	
	vec3 skyAverageRadiance;
	vec3 averageRadianceControls[6]; 
	vec3 radianceCoefficients[9];

	vec3 fogColor;
};

#define lightRadiance (isNight ? lunarIrradiance : solarIrradiance)

#endif