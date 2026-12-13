// This is the original, unoptimized version that doesnt reply on precomputing. More details on the other in-use file.
/* Sources:
 [1] https://cgg.mff.cuni.cz/projects/SkylightModelling/HosekWilkie_SkylightModel_SIGGRAPH2012_Preprint_lowres.pdf, hosek wlikie paper
 [2] "https://github.com/ebruneton/clear-sky-models/blob/master/atmosphere/model/hosek" implementation as reference, and also took the lut from there, but thats in another file
 [x] https://www.shadertoy.com/view/wslfD7, Used as reference(not copied).
*/
#ifndef sky_hosek_wilkie
#define sky_hosek_wilkie

/*
Performance notes:

radiance():
every sun move/param change: getCoefficients()
	9 x evaluateQuinticBezier()
	9 x getCoefficientControls()
		6 x lookupCoefficient()
every pixel: distribution()

averageRadiance():
every param change: getRadianceControls()
	6 x lookupRadiance()
every sun move: evaluateQuinticBezier()

when sun move:
	10 x evaluateQuinticBezier()
	9x6 x lookupCoefficient()
when param change:
	9 x evaluateQuinticBezier()
	9x6 x lookupCoefficient()
	6 x lookupRadiance()
every pixel: distribution()

*/

/*
[1] (section 5.4 paragraph 3) States that the lut is a 4d and 3d lut
[1] (section 5.4 paragraph 4) States that since the Albedo and Turbidity are ints, you can sample the adjacent closest integers and interpolate the float range.
*/

uniform sampler3D hosekWilkieCoefficientLUTTex;
uniform sampler3D hosekWilkieRadianceLUTTex;

vec3 evaluateQuinticBezier(vec3 control[6], float t) { // t is normalized sun elevation
	float t2 = t * t;
	float t3 = t2 * t;
	float t4 = t2 * t2;
	float t5 = t4 * t;
	
	float oneMinusT = 1.0 - t;
	float oneMinusT2 = oneMinusT * oneMinusT;
	float oneMinusT3 = oneMinusT2 * oneMinusT;
	float oneMinusT4 = oneMinusT2 * oneMinusT2;
	float oneMinusT5 = oneMinusT4 * oneMinusT;
		
	return // control is multiplied last cuz its vec3.
	    oneMinusT5 * control[0] +
	    (5.0 * t * oneMinusT4) * control[1] +
	    (10.0 * t2 * oneMinusT3) * control[2] +
	    (10.0 * t3 * oneMinusT2) * control[3] +
	    (5.0 * t4 * oneMinusT) * control[4] +
	    t5 * control[5];
}
// Radiance
vec3 distribution(float cosTheta, float cosGamma, vec3 coefficients[9]) {
	vec3 A = coefficients[0];
	vec3 B = coefficients[1];
	vec3 C = coefficients[2];
	vec3 D = coefficients[3];
	vec3 E = coefficients[4];
	vec3 F = coefficients[5];
	vec3 G = coefficients[6];
	vec3 H = coefficients[7];
	vec3 I = coefficients[8];
	
	float cosGamma2 = cosGamma*cosGamma;
	vec3 denom = (H*H - 2.0*cosGamma*H) + 1.0;
	vec3 chi = (1.0 + cosGamma2) / (denom*sqrt(denom)); // x^1.5 = x^1 * x^0.5
	
	return (
		(1.0 + A * exp(B / (cosTheta + 0.01))) *
		(C + D*exp(E*acos(cosGamma)) + F*cosGamma2 + G*chi + I*sqrt(cosTheta))
	);
}

vec3 lookupCoefficient(int albedo, int turbidity, int controlIndex, int coefficientIndex) {
	ivec3 pos = ivec3(controlIndex, turbidity, albedo * 9 + coefficientIndex);

	return texelFetch(hosekWilkieCoefficientLUTTex, pos, 0).rgb;  
}

void getCoefficientControls(int albedo, int turbidity, int coefficientIndex, out vec3 control[6]) {
	for (int i = 0; i < 6; ++i) control[i] = lookupCoefficient(albedo, turbidity, i, coefficientIndex);
}

void getCoefficients(int albedo, int turbidity, float t, out vec3 coefficients[9]) {
	for (int i = 0; i < 9; ++i) {
		vec3 control[6]; getCoefficientControls(albedo, turbidity, i, control);
		coefficients[i] = evaluateQuinticBezier(control, t); 
	}
}

// [1] (equation 8, 10) F
vec3 radiance(int albedo, int turbidity, float t, float cosTheta, float cosGamma) {
	vec3 coefficients[9]; getCoefficients(albedo, turbidity, t, coefficients); 
	return distribution(cosTheta, cosGamma, coefficients); 
}
vec3 radiance(int albedo, int turbidity, float t, float cosTheta, float cosGamma, vec3 coefficients[9]) {
	return distribution(cosTheta, cosGamma, coefficients); 
}

// Average Radiance
vec3 lookupRadiance(int albedo, int turbidity, int controlIndex) {
    ivec3 pos = ivec3(controlIndex, turbidity, albedo);

	return texelFetch(hosekWilkieRadianceLUTTex, pos, 0).rgb;  
}

void getRadianceControls(int albedo, int turbidity, out vec3 control[6]) {
	for (int i = 0; i < 6; ++i) control[i] = lookupRadiance(albedo, turbidity, i);
}
// [1] (section 5.5, equation 10) Lmx
vec3 averageRadiance(int albedo, int turbidity, float t) {
	vec3 control[6]; getRadianceControls(albedo, turbidity, control); 
	return evaluateQuinticBezier(control, t);
}
vec3 averageRadiance(int albedo, int turbidity, float t, control[6]) {
	return evaluateQuinticBezier(control, t);
}

// output Radiance

// [1] (section 5.4 paragraph 3)
float normalizeSunElevation(float elevation) { // NOTE: as elevation is uniform per frame, we compute this on cpu
	return pow(2.0*elevation*ONE_OVER_PI, 1.0/3.0);
}

vec3 hosekWilkieSky(int albedo, int turbidity, float cosTheta, float cosGamma, float t) {
	return radiance(albedo, turbidity, t, clampedCosTheta, cosGamma) * averageRadiance(albedo, turbidity, t);
}

vec3 calcSky(int albedo, int turbidity, float cosTheta, float cosGamma, float t) {
	float clampedCosTheta = max(cosTheta, 0);
	
	vec3 color = hosekWilkieSky(albedo, turbidity, clampedCosTheta, cosGamma, t)
	
	vec3 groundAlbedo = vec3(0); // TODONOWBUTLATER: make this change according to biome or sum
	return lerp(color, groundAlbedo, max(-cosTheta, 0));
}

vec3 calcSky(int albedo, int turbidity, vec3 sunDir, vec3 viewDir) {
	return calcSky(albedo, turbidity, viewDir.y, dot(viewDir, sunDir), normalizedSunElevation); 
}

// Neutral sky, intended for fog usage
vec3 calcSky(int albedo, int turbidity, vec3 sunDir, float viewDirY) {
	return calcSky(albedo, turbidity, viewDirY, 0, normalizedSunElevation); 
}

// TODONOWBUTLATER: make these into settings
// NOTE: we can make non integer settings for cheap, you just need to sample color lut 2 times instead of once per frame, so 54 vs 108 samples. 
#define AlbedoTerm 0 // 0-1
#define TurbidityTerm 2 // 0-9

vec3 calcSky(vec3 sunDir, float viewDirY) {
	return calcSky(AlbedoTerm, TurbidityTerm, sunDir, viewDirY); 
}

vec3 calcSky(vec3 sunDir, vec3 viewDir) {
	return calcSky(AlbedoTerm, TurbidityTerm, sunDir, viewDir); 
}

#include "/includes/lib/sky/_hosek_wilkie_solar.glsl"

#endif