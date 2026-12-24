Todo:
- Do (dual kawase) bloom (runs after AA)
	- Should not accumulate or use TAA as bloom is already mostly stable


- (do this in pc cuz it requires lot of file switching) Rework gbuffers data
	- Seaprate albedo from scene fbo, gbuffers write albedo, then deferred reads albedo and writes to scene, then tonemap reads scene snd write back to albedo(cuz rgb8 has more precision)
	- Make Off, Reduced, Full PBR work
	- see notes, 48 bit gbuffer instead of 64

- do split sum specular for indirect sky lighting
	- after bloom cus require writing to "mips"

- add water/liquid rendering
- add back ssr 
	- compute low res reflected uv, dist/blur
	- resolve low res reflected uv and composite
	- possibly generate a low res depth map so more cache hits, possibly using compute shared mem to downsample
	- optimized searching

todo improve:
- (deferred because it has no basis, is arbitrary) add back sunrays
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
- TAA, CAS + look into storing a history length bufffer
	- https://discord.com/channels/237199950235041794/736928196162879510/1584787442680991795

todo after all port:
- lens flare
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