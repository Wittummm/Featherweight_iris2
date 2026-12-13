#ifndef applySun_glsl
#define applySun_glsl

void applySun(inout vec3 color, vec3 dirWorld) {
	float SdotN = dot(dirWorld, sunDirectionWorld);
	if (SdotN > cosSunRadiusRadians) {
		float width = max(smoothstep(-0.003, 0.1, max(sunDirectionWorld.y, 0))*24.0, 16.0); // Sun is darker at horizon so we need to compensate
		float alpha = clamp((SdotN - cosSunRadiusRadians)*screenSize.x/(sinSunRadiusRadians*fov.x*width), 0, 1); // Anti aliasing
	
	    color = lerp(color, color + solarRadiance, alpha*alpha); // Arbitrary curve to AA, cuz real accurate AA wont work as sun is super bright thus even a fraction is bright.
	}
}

#endif