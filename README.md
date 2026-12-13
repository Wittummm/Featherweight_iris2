# Featherweight_iris2
Featherweight for Iris 2nd attempt

## Mod Support/Integration
 - Requires Iris 1.8+. Written on Latest Iris Vulkan.
	 - **Optifine** support is not considered at all, don't expect it to work.

## For Developers
I highly recommend reading docs.md as it overviews how this shader is written. There is A LOT of proprietary styles/code, because Featherweight has a shader-defined patcher(just #defines), which adds "custom" behavior. This is used to abstract away from the Optifine/Iris pipeline. Notably `version.glsl` and `custom_pipeline.glsl`. I aim to make this pack as independant from the Optifine pipeline as possible.

## Performance
Featherweight is intended to be lightweight and performant but still provide features to enable if you have the compute to do so. This shader is built around performance first, quality later. The visuals just need to look acceptable, not the best.

## AI/LLM Usage
Featherweight does make light use of some LLM(AI) tools. It is, however, not a substantial amount.
This shader utilizes AI to do quick research, code formatting/autocompletion, debugging, reviews and suggestions. This shader does not utilize AI to vibe code, do agentic coding, or any substantial amount of code writing. It aims to document any substantial use of AI in the code.

## License
Featherweight is currently licensed under ARR(All Rights Reserved). This may change in the future, but is not the case currently as the shader and my own direction is not clear yet. The code is still published on code viewing platforms like GitHub for reading and studying. I personally would like to use a more permissive license, but concerns about bad actors, AI vibecoding and other matters prevent me from doing so currently.

## Acknowlegdments
- @jakemichie97, jbritian(@joshtheb), Null(@null511), Balint(@balintcsala), belmu: For always helping me in the ShaderLABS discord
### Attributions
- (WIP) see "shaders/includes/func/color/scotopicVision.glsl"