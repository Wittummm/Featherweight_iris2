Todo:
- add sky lighting instead of just from lightmap, maybe use spherical harmonics pre compute
- add sun/moon reflections

- add back sunrays

- add simple dithering post process option to mitigate banding
	- Fullscreen, Lightmap only, Lightmap + Sky
- Rework gbuffers data
	- Make Off, Reduced, Full PBR work
	- see notes, 48 bit gbuffer instead of 64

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
- biome dependant fog
	- Change visibility distance, fog tint, etc based on biome color
- More (Auto) Exposure control
	- Manual Exposure mode
- exponential height fog
- soft shadows
	- soft shadow algo other than pcf, as pcf isnt cheap especially for large radius
	- pcss/variable penumbra shadows
	- add PCF colored lighting which does a single/fewer color tap, where full does tap per pcf sample
- Implement hillaire sky & atmosphere
- (After real bloom pass) add "fake" bloom to sun and moon when real bloom is off
- Currently forward rendered objects dont sctually need to write to gbuffers as it isnt used, ao can remove to improve performance


todo after all port:
- custom moon path(not practical in Iris)
- clouds
	- Normal, and simple volumetric
- Reflective shadow maps, provides single bounce indirect lighting
	- Store (position), normals, color as extra info on shadowmap
- (Cascaded) Light propagation volumes

issues:
- ISSUE: ridhe, Vanilla AO is baked into skylight. Side effects: Has AO even if directly lit. But to fix thos we would need to add 8 bit channel to gbuffers, plus another float from vert to frag stage, so for now we just accept this as it is.
- white horse spots glow for some reason
- shadow light leaks in caves and stuff
- hosek wiklie sun radiance can be negative near sunset, currently we clamp as a bandaid solution so maybe find the bug or fix it better

Notes:
- You dont need porosity data in deferred as youd just modify obr and albedo data in gbuffers