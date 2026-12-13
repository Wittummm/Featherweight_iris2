/* Sources:
 [1] "Adding a Solar-Radiance Function to the Hošek-Wilkie Skylight Model" 
 [x] https://github.com/ebruneton/clear-sky-models/tree/master/atmosphere/model/hosek, used for studying, none of this code is viewed when writing my code
*/

/* 
Performance Notes:
Performance can actually be better theoritically if we align the image to cache structure by flattening it into a 1d image where order(k) is fastest so cache also caches the next nearby orders
However, in practice, we only do like 4 samples to solar radiance lut per frame so its negligeble and not worth optimizing.

4 texture samples per directSolarRadiance()
directSolarRadiance() per frame
*/

/*
Function below calculates [1] page 49, right side's equation, the direct radiance
find i-1: i = (2*Xi*PI)^1/3 * 45 | [1] pg 49 of paper, left equation
calculate xi-1: xi = (pi/2) * (i/45)^1/3
evaluate polynomial: sigma (elevation - xi-1)k, where k = 0-3 ie a1 + a2x + a3x^2 + a4x^3

coefficient is m lambda, T, i, k which translates to coefficient of wavelength/channel, turbidity, elevation, order. We can omit channel as we just store rgb per coefficient.
so just turbidity, elevation, order
*/

#ifndef hosek_solar_glsl
#define hosek_solar_glsl

const float pieces = 45;
const int order = 4;

/* Kept for reference
vec3 directSolarRadiance(int turbidity, uint elevationIndex, float originalX) {
	vec3 result = vec3(0.0);
	float x = 1.0;
	for (int k = 0; k < order; ++k) {
		vec3 coefficient = texelFetch(hosekWilkieSolarRadianceLUTTex, ivec3(k, elevationIndex, turbidity), 0).rgb;
		
		result += x * coefficient; 
		x *= originalX;
	}
	
	return result;
}
*/

// Hardcoded unrolled 4th order polynomial eval
vec3 directSolarRadiance(int turbidity, int elevationIndex, float x) {
	ivec2 index = ivec2(elevationIndex, turbidity);
	vec3 c0 = texelFetch(hosekWilkieSolarRadianceLUTTex, ivec3(0, index), 0).rgb;
	vec3 c1 = texelFetch(hosekWilkieSolarRadianceLUTTex, ivec3(1, index), 0).rgb;
	vec3 c2 = texelFetch(hosekWilkieSolarRadianceLUTTex, ivec3(2, index), 0).rgb;
	vec3 c3 = texelFetch(hosekWilkieSolarRadianceLUTTex, ivec3(3, index), 0).rgb;

	// Horner's method
	return ((c3*x + c2)*x + c1)*x+ c0;
}

/* Unoptimized version, we compute this on cpu so this overload is unneeded but kept in case
vec3 directSolarRadiance(int turbidity, float elevation) {
	float normalizedSunElevation = normalizeSunElevation(elevation); // e
	int previousInterval = int(normalizedSunElevation * pieces); // i-1
	float boundary = PI*0.5 * pow(previousInterval/pieces, 1.0/3.0); // xi-1
	float x = elevation - boundary; // e - xi-1
	
	return directSolarRadiance(turbidity, previousInterval+1, x);
}*/


/* Unused as effect is very negligeble, even when solar disk is giant
// Limb Darkening
//#include "/programs/setup/sky_hosek_wilkie_solar_radiance.header"

vec3 limbDarkening(float cosGamma, float sinSunRadius2) {
	float sinGamma2 = 1.0 - cosGamma * cosGamma;
	float cosPsi = sqrt(1.0 - sinGamma2/sinSunRadius2); // [1] pg 48, left side equation
	
	vec3 c0 = limb[0];
	vec3 c1 = limb[1];
	vec3 c2 = limb[2];
	vec3 c3 = limb[3];
	vec3 c4 = limb[4];
	vec3 c5 = limb[5];

	return ((((c5 * cosPsi + c4) * cosPsi + c3) * cosPsi + c2) * cosPsi + c1) * cosPsi + c0;
	//return ((c3*cosPsi + c2)*cosPsi + c1)*cosPsi+ c0;
}*/

#endif