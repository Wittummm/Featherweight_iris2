#ifndef applyMoon_glsl
#define applyMoon_glsl

void applyMoon(inout vec3 color, vec3 dirWorld) {
	float SdotN = dot(dirWorld, moonDirectionWorld);
	if (SdotN > cosMoonRadiusRadians) {
		float width = max(smoothstep(-0.003, 0.1, max(moonDirectionWorld.y, 0))*12.0, 3); // Sun is darker at horizon so we need to compensate
		float alpha = clamp((SdotN - cosMoonRadiusRadians)*screenSize.x/(sinMoonRadiusRadians*fov.x*width), 0, 1); // Anti aliasing
	
	    color = lerp(color, color + lunarRadiance, alpha*alpha); // Arbitrary curve to AA, cuz real accurate AA wont work as sun is super bright thus even a fraction is bright.
	}
}

#endif