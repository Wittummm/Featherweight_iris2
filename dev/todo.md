Todo:
- add auto exposure
	- add desat when dark
	- if still dark at night, could just arbitrarily make it expose it 
		- add exposure compensation curve(negative at dark, positive at bright)

- hosek wiklie sky
	- check the moon ai code
	- make day night transition smooth and "correct"
	- calculate custom moon path dir, moon phase(make this an optional setting)
	- Fix LUT data, think its broken cuz there shouldnt be green/red sun halos
	- (do last) Bake the luts offline/externally and bind as custom texture
- Tonemapping
	- uncharted2, khronos, (main tonemapper) agx(redo it, and make it have many dynamic parameters and presets)

- change goldendisksample to this https://share.gemini.google/OV3holqj0A6B optimize away sin cos
    - pcf samples drift as you keep adding to clip and not original clip, fix this later
- Fix cave light leaks from shadowmapping
	- Via (slop scale) biasing in vertex shadowmap, more perpendicular more pulling, more parallel less pulling(cuz itll cause more acne)
- fix text renderer being so laggy, maybe use s2h
- try to make unshadowed skylight match shadows(by remapping)
	- match skylighting to vanilla
- make all uniforms PascalCase
- optimize vertex to fragment stage varyings 
	- see https://www.icloud.com/notes/022S_92Ozu7vR7P-btVEaX2VQ
- add sky lighting instead of just from lightmap, maybe use spherical harmonics pre compute

- add back sunrays

- add simple dithering post process option to mitigate banding
	- Fullscreen, Lightmap only, Lightmap + Sky
- Implement fullscreen final pass **TAA**, mainly to learn filtering. so i can use it in the future on noise prone features.
	- Investigate and study TAA shaders to see how they work. 

- Do (dual kawase) bloom (runs after AA)
	- Should not accumulate or use TAA as bloom is already mostly stable

- add water/liquid rendering
- add back ssr 
	- compute low res reflected uv, dist/blur
	- resolve low res reflected uv and composite
	- possibly generate a low res depth map so more cache hits, possibly using compute shared mem to downsample
	- optimized searching

todo improve:
- More (Auto) Exposure control
	- Manual Exposure mode
	- Average based(sample points on mipped image) rather than histogram, for faster perf
- exponential height fog
- soft shadows
	- soft shadow algo other than pcf, as pcf isnt cheap especially for large radius
	- pcss/variable penumbra shadows
	- add PCF colored lighting which does a single/fewer color tap, where full does tap per pcf sample
- Implement hillaire sky & atmosphere
- (After real bloom pass) add "fake" blur to sun and moon when real blur is off


todo after all port:
- clouds
	- Normal, and simple volumetric
- Reflective shadow maps, provides single bounce indirect lighting
	- Store (position), normals, color as extra info on shadowmap
- (Cascaded) Light propagation volumes

issues:
- white horse spots glow for some reason
- shadow light leaks in caves and stuff