// SOURCES: https://bruop.github.io/exposure/, which is licensed under MIT
#include "/includes/shared/version.glsl"
layout (local_size_x = 16, local_size_y = 8) in;

#include "/includes/func/color/luminance.glsl"
#include "/includes/shared/buffers/ssbo_histogram.glsl"
#include "/includes/settings/camera.glsl"
#include "/includes/func/cameraWeighing.glsl"

const vec2 workGroupsRender = vec2(HistogramSampleScale, HistogramSampleScale);

shared uint localHistogram[128];

uint colorToBinIndex(vec3 color, float minLogLum, float inverseLogLumRange) {
  float lum = luminance(color);
  if (lum < EPSILON) return 0; // Log of 0 is undefined

  // Map from minLogLum - maxLogLum to 0 - 1
  float logLum = clamp((log2(lum) - minLogLum) * inverseLogLumRange, 0.0, 1.0);

  // Map to 0 - 127
  return uint(logLum * 127.0);
}

/*
each workgroup has a local histogram, that gets added to global histrogram at end of workgroup
each pixel dictates its bin and add itself to local histogram

output: a histogram where each entry stores amount of said log2 luminance
*/
void main() {
	uint workingBinIndex = gl_LocalInvocationIndex;
	
	// Init to zero
	localHistogram[workingBinIndex] = 0;
	barrier();
	
	// Add pixel’s luminance to bin
	ivec2 pixelPos = ivec2(gl_GlobalInvocationID.xy/workGroupsRender);
	if (all(lessThan(pixelPos, ivec2(screenSize)))) {
		vec3 color = readScene(loadSceneTex(pixelPos)).rgb;
		uint binIndex = colorToBinIndex(color, minLogLuminance, oneOverLogLuminanceRange);
		
		float weight = calcCameraWeighing(vec2(pixelPos)*oneOverScreenSize);

		atomicAdd(localHistogram[binIndex], uint(weight*FP_SCALE));
	}
	barrier();
	
	// Add local hisogram to global one
	atomicAdd(histogram[workingBinIndex], localHistogram[workingBinIndex]);
}