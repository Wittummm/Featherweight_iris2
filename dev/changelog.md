<!---
The shader developer should make use of Issues(bugs), Discussions(ideas), and Pull Requests(changes) especially when it is significant to do so and when not in a dev version.
-->

Version: v0.x.x.x.Dev (Refer to changelog as pre v1 is volatile)

### Version Phases
Major.Minor.Revision.Patch.Tag, pre v1 versions are highly volatile.
 - Dev - Unstable
 - Alpha - Core mechanics
 - Beta

### Branches
 - `main` stable releases
 - `dev` unstable releases
 - `v0.0.0.0_feature-some-feature` for working on features
 - `v0.0.0.0_patch-some-patch` for working on patches (Uncommon unless issue is hard to patch)

### Notes, Caution

### Change Logs Summary
- 0.1.0.0, 2026/10/8, Initial port from old Featherweight, most code is reviewed and core functions are rewritten.
	- Deferred opaques
	- LabPBR PBR Support
	- Hammon diffuse, GGX Specular, Simple skylight contribution
	- No sky currently
	- Nearest, Linear, PCF shadows
		- Shadow bias based on distort factor, some slope bias
	- Debug Mode
- 0.2.0.0, 2026/11/13, Building up features
	- Reworked shadow code so it is more scalable. Uses more broken down functions
	- Colored Shadows(RGB565), No proper blending, first render first color. Works properly with PCF
- 0.3.0.0, 2027/11/14-2027/12/3, Sky, Fog, Hdr, tonemap, auto exposure
	- Updated Readme. Added performance and ai point.
	- Fixed when shadows is disabled it becomes dark.
	- Fixed colored shadows not respecting vertex color(ie for water shadows).
	- Fixed shadows not fading. It was unadded.
	- Fixed shadow sample count not being consistent across various shadow distances.
	- Fixed shadow bias not scaling with shadow distance.
	- Added Border Fog + Atmospheric Fog(Exponential non-height fog)
	- Added Hosek-Wilkie Sky
		- Optimized redundant back and forth cos/acos calculations
		- ~54 linear texture samples per frame/sun move/property change
		- Doesnt handle darkness as is not practical even if you coild handle fog, you cannot handle the sky
	- HDR, Tonemap, Exposure
		- No auto exposure, only manual for now
		- Tonemappers: None, Reinhard, ACES(Unreal), Hejl, AgX
		- Changed to tonemap in composite so passes can write directly as sdr, ie for debugging passes
	- Sun, simple untextured Moon disks, day and night time sky
	- Auto Exposure
		- Histogram with optional trimming
		- Center weighing(optional)
		- Non full res histogram sampling(skip pixels, no mips/downsample)
- 0.3.1.0, 2027/12/3-2027/12/13, Adding desaturation and Purkinje effect when dark, day/night transition, sbdt tonemap, fixed sky coefficients, better fog
	- Optimized text rendering a bit, removed base support
	- Vanilla Ambient Occlusion strength
	- Moved to slang_to_glsl file for cleaner structure
	- Moon code is left as ai, as i cannot find source, should eventually humanize it
	- Made day/night transition smooth(there was no transition before)
	- Polished agx a bit
	- Added SBDT tonemap, removed aces, hejl.
	- Fixed swapped coefficients in Hosek-Wiklie Sky, for some reason 7th and 8th index is swapped.
	- Fixed being overly foggy in dark places by applying lighting.
	- Polished up Fog
		- Added lighting to it(with minimal artifacts)
		- More grounded fog color(less arbitrary) but still looks nice
		- Made baseFogColor a more realistic range/color
- 0.3.2.0, 2027/12/13-17 General changes
	- Optimize away sin/cos in pcf shadow loop
	- Made shadow sample manual, not automatic, as automatic was bad
	- Fixed not using sky light as shadowing factor too
	- Fix cave light leaks
	- Optimized Vertex to Fragment stage varyings to use less memory a tiny bit, but didnt do the most, no bit packing cuz didnt wanna premature optimize
	- Made AO work properly
- 0.4.0.0, 2027/12/17-19, Diffuse IBL
	- Added Spherical Harmonics Sky Indirect Diffuse lighting
		- No specular sky lighting yet(cuz its harder, split sun approximation)
	- Added area light support for sun/moon instead of assume point light 
		- SpecularQuality: 3 options, point, sphere simple, sphere better. sphere better does 87% more cycles than simple
- 0.4.1.0, 2027/12/19 Dithering, Fixed sh performance
	- Made Sky SH not use border fog even when border fog on as if looks worse
	- Improved performance of sh(it was running for whole screen before), and it is now hybrid real time option.
	- Added optional Dithering to full screen. Forced for lightmap.
- 0.5.0.0, 2027/12/20-24. TAA
	- Color Clamping
	- Variance Clipping
	- No Bicubic sampling as too expensive compared to tiny visual improvement
	- Too lazy to add CAS