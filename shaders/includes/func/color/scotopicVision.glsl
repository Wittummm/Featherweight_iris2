/*
Sources:
[x] https://arxiv.org/html/2609.24819v1, scotopic luminance weights (section 3.3 table 1)
[1] https://www.bipm.org/documents/20126/41749107/Principles+governing+photometry/8365350c-bf72-3cf2-bf03-324bf5c01b62
[2] https://www.tandfonline.com/doi/epdf/10.1080/15502724.2018.1557526?needAccess=true
*/

/*
Night vision is separate into 3 phases
1 Photopic(Day time)
2 Mesopic(Semi Night)
3 Scotopic(Night)
We can model this by an “s” factor, where it controls how strong the effect is. s should be higher when “targetLuminance > luminance” and weaker otherwise.
We need 2 color targets, Photopic which is usually our normal color output and Scotopic which is the hue shifted and desaturated version.

So need to figure out how to get scotopicFactor and scotopicColor

*/

#include "/includes/settings/night_vision.glsl"

// [1] (equation 6)
float luminanceScotopic(vec3 color) {
	return dot(color, vec3(0.007, 0.519, 0.474));
}

// [1] (section 6.4 equation 10 & 11)
float mesopicFactor(float lP, float lS, out float lE) {
	// Fast returns
	if (lP > 5.0 && lS > 5.0) {
		lE = lP;
		return 1.0;
	}
	if (lP < 0.005 && lS < 0.005) {
		lE = lS;
		return 0.0;
	}
	
	// Set to average point, then we do iterative
	float m = 0.5;
	lE = lP;
	
	for (int n = 0; n < 4; n++) { // 4-6 is a good count
		float t = (1.0 - m) * 0.402; // 0.402 is table 2, 555nm entry
		lE = max((m*lP + t*lS) / (m + t), 1e-6);
		m = clamp(0.767 + 0.3334*log10(lE), 0.0, 1.0);
	}
	float t = (1.0 - m) * 0.402;
	lE = (m*lP + t*lS) / (m + t);
	
	return m;
}

vec3 scotopicVision(vec3 color) {
	float lumP = luminance(color);
	float lumS = luminanceScotopic(color);
	
	float lumEff; // Combined luminance of rod and cones
	float m = mesopicFactor(lumP, lumS, lumEff);
	
	color.b += (1-m)*lumS*NightHueShift; // Hue shifts; Add signal bleeding from Rod to Short cones
	
	return lerp(vec3(lumEff), color * (lumEff/lumP), min(m * PhotopicBias, 1.0) );
}
