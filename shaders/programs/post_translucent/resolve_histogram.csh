// SOURCES: https://bruop.github.io/exposure/, which is licensed under MIT
// [x] https://knarkowicz.wordpress.com/2016/01/09/automatic-exposure/
// [x] https://dev.epicgames.com/documentation/unreal-engine/auto-exposure-in-unreal-engine
#include "/includes/shared/version.glsl"
layout (local_size_x = 128) in;
const ivec3 workGroups = ivec3(1, 1, 1);

#include "/includes/shared/buffers/ssbo_histogram.glsl"
#include "/includes/settings/camera.glsl"

// Has 2 reductions cuz not all pixels have same weight, so we need to also compute the weight
// NOTICE: This might overflow the uint32 range, so maybe consider using floats, sacrificing precision but mitigating overflow
shared uint reducedHistogram[128]; // Stores the weights
shared uint localHistogram[128]; // Stores the luminance

/* Sources:
 [1] https://bruop.github.io/exposure/
 [2] https://google.github.io/filament/Filament.md.html#imagingpipeline/physicallybasedcamera
*/

const float sensorSensitivity = 100;
const float lightMeterCalibration = 12.5;
const float vignetteAttenuation = 0.65;

float calcExposure(float luminance) {
    float exp2ev100 = luminance*sensorSensitivity/lightMeterCalibration;

    float maxLuminance = (78.0/(vignetteAttenuation*sensorSensitivity)) * (exp2ev100/ExposureCompensationExp2);

    return 1.0/maxLuminance;
}

/*
average the histogram

output: (non log) luminance of scene
*/
void main() {
	uint binIndex = gl_LocalInvocationIndex;
	if (IsFirstFrame) { histogram[binIndex] = 0; return; } // First frame has garbage `histogram data` because we dont "setup" it. TODOEVENTUALLY: You can solve this by just "setup" the histogram to 0 on first frame, but im lazy rn
		
	uint binCount = histogram[binIndex];
	reducedHistogram[binIndex] = binCount;
	if (HistogramLowCut <= 0.0 && HistogramHighCut >= 1.0) {
		localHistogram[binIndex] = binCount * binIndex;
	} else {
		localHistogram[binIndex] = binCount;
	}
	barrier();

	// Reset for next frame
	histogram[binIndex] = 0;

	// Parallel reduction(halves each time) for the total weights
	for (uint cutoff = (128 >> 1); cutoff > 0; cutoff >>= 1) {
		if (binIndex < cutoff) {
			reducedHistogram[binIndex] += reducedHistogram[binIndex + cutoff];
			if (HistogramLowCut <= 0.0 && HistogramHighCut >= 1.0) {
				localHistogram[binIndex] += localHistogram[binIndex + cutoff];
			}
		}
		barrier();
	}

	if (binIndex == 0) {
		float totalWeight = max(reducedHistogram[0] - binCount, 1.0); // Dont weigh bin 0 because its dark and pulls doen average
		float totalWeightedLuminance = 0.0;
		
		if (HistogramLowCut <= 0.0 && HistogramHighCut >= 1.0) {
			totalWeightedLuminance = localHistogram[0];
		} else {
			// AI_HUMAN_REFIEWED_100: This loop is AI-Assisted code, but ive understood what it does, it drops lows and high weights to only keep the main scene to expose for, ignoring lows and highs
			float lowCut = HistogramLowCut * totalWeight;
			float highCut = HistogramHighCut * totalWeight;

			float startWeight = 0;
			totalWeight = 0.0; 
			totalWeightedLuminance = 0.0; 

			for (uint i = 0; i < 128; ++i) {
				float weight = localHistogram[i];
				float endWeight = startWeight + weight;

				// Clamp Em'
				float lowWeight = max(startWeight, lowCut); 
				float highWeight = min(endWeight, highCut);
				startWeight = endWeight;

				// If range is not fully trimmed out
				if (highWeight > lowWeight) {
					float weightLeft = highWeight - lowWeight; // Remaining weight
					totalWeight += weightLeft;
					totalWeightedLuminance += weightLeft * float(i);
				}
			}
		}
		////////

		float weightedLogAverage = (totalWeight > 0.0) ? (totalWeightedLuminance / totalWeight) : 0.0;
		// Log2 to linear
		float luminance = exp2(((1.0/127.0) * logLuminanceRange * weightedLogAverage) + minLogLuminance);
		
		float speed = luminance > sceneLuminance ? AutoExposureBrightenSpeed : AutoExposureDarkenSpeed; 
		sceneLuminance = mix(luminance, sceneLuminance, exp2(-frameTime*speed)); 
		exposure = calcExposure(sceneLuminance);
	}
}