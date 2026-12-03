#ifndef ssbo_histogram_glsl
#define ssbo_histogram_glsl

layout(std430, binding = 1) buffer histogramSSBO {
	uint histogram[];
};

#endif