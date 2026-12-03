#ifndef henyeyGreensteinPhase_glsl
#define henyeyGreensteinPhase_glsl

// Sources: [1] https://pbr-book.org/3ed-2018/Volume_Scattering/Phase_Functions, note sign is here Plus as their vectors are different, is Minus here instead
float henyeyGreensteinPhase(float cosTheta, float g) {
	float g2 = g*g;
	float denom = 1.0 + g2 - 2.0*g*cosTheta;
	
	return (1.0 - g2)/(4.0*PI*denom*sqrt(denom));
}

#endif