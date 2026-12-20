/*
You might wonder why there are 2 versions of this file. Well this file is optimized and the other one isn't. The orignal is kept as a base to work off as this optimized file culls a lot of detail and functions.
So what do I mean by optimized? This uses values precomputed rather than computing for every pixel, whether that be from cpu or gpu.
*/
/* Sources:
 [1] https://cgg.mff.cuni.cz/projects/SkylightModelling/HosekWilkie_SkylightModel_SIGGRAPH2012_Preprint_lowres.pdf, hosek wlikie paper
 [2] "https://github.com/ebruneton/clear-sky-models/blob/master/atmosphere/model/hosek" implementation as reference, and also took the lut from there, but thats in another file
 [x] https://www.shadertoy.com/view/wslfD7, Used as reference(not copied).
*/
#ifndef sky_hosek_wilkie
#define sky_hosek_wilkie

#include "/includes/settings/sky_hosek_wilkie.glsl"
#include "/includes/settings/fog.glsl"
#include "/includes/func/getGroundDistance.glsl"
#include "/includes/func/fog/applyFog.glsl"

/*
[1] (section 5.4 paragraph 3) States that the lut is a 4d and 3d lut
[1] (section 5.4 paragraph 4) States that since the Albedo and Turbidity are ints, you can sample the adjacent closest integers and interpolate the float range.
*/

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
	vec3 H = coefficients[8]; // Is swapped for some reason, see: https://www.shadertoy.com/view/wslfD7
	vec3 I = coefficients[7];
	
	float cosGamma2 = cosGamma*cosGamma;
	vec3 invSqrtDenom = inversesqrt((H*H - 2.0*cosGamma*H) + 1.0);
	vec3 chi = (1.0 + cosGamma2) * invSqrtDenom * invSqrtDenom * invSqrtDenom; 
	
	return (
		(1.0 + A * exp(B / (cosTheta + 0.01))) *
		(C + D*exp(E*acos(cosGamma)) + F*cosGamma2 + G*chi + I*sqrt(cosTheta))
	);
}

// [1] (equation 8, 10) F
vec3 radiance(float cosTheta, float cosGamma) { 
	return distribution(cosTheta, cosGamma, radianceCoefficients); 
}

// Average Radiance
// [1] (section 5.5, equation 10) Lmx
vec3 averageRadiance(float t, vec3 controls[6]) {
	return evaluateQuinticBezier(controls, t);
}

// output Radiance
vec3 hosekWilkieSky(float cosTheta, float cosGamma) {
	return radiance(cosTheta, cosGamma) * skyAverageRadiance * lightCompensation;
}

vec3 calcSky(float cosTheta, float cosGamma) {
	return hosekWilkieSky(max(remap(fakeCurvature, 1, 0, 1, cosTheta), 0), cosGamma);
}

vec3 calcSky(float viewDirY) {
	return calcSky(viewDirY, 0); 
}
vec3 calcSky(vec3 viewDir) {
	return calcSky(viewDir.y, dot(lightDirectionWorld, viewDir)); 
}

// Kinda repeats code in shade.csh, but it doesnt need to as this only needs an approximation
vec3 calcSkySH(float cosTheta, float cosGamma) {
	vec3 color = calcSky(cosTheta, cosGamma);
	if (cosTheta >= fakeCurvature) return color;
	
	/* NOTE: This is the more "correct" option, but border fog is inherently wrong, thus this also looks wrong. At least according to 4 votes lol. https://discord.com/channels/237199950235041794/286649185468678144/1584080166668345415
	if (BorderFog == On) {
		float dist = getGroundDistance(cameraPosition.y, cosTheta, seaLevel);
		
		float alpha = calcBorderFog(dist*oneOverRenderDistance);
		
		return lerp((color+baseFogColor)*0.5, groundIrradiance, alpha); 
	}*/
	
	if (BorderFog == On || AtmosphericFog == On) {
		float dist = getGroundDistance(cameraPosition.y, cosTheta, seaLevel);
		return lerp(color, groundIrradiance, calcAtmosphericFog(dist, cosTheta));
	}
	
	return groundIrradiance;
}

vec3 calcSkySH(float viewDirY) {
	return calcSkySH(viewDirY, 0); 
}
vec3 calcSkySH(vec3 viewDir) {
	return calcSkySH(viewDir.y, dot(lightDirectionWorld, viewDir)); 
}

#include "/includes/lib/sky/_hosek_wilkie_solar.glsl"

#endif