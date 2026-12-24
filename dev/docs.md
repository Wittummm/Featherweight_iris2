Featherweight is written in the (fake) core profile, final code is actually compatiblity. The shader has a patcher that patches core to compat.
This shader is meant to be lightweight, as in the name. So every texture sample, memory acess, frame buffer format/size is carefully considered.

### Units
Sun & Sky = cd/m2
Ground/Objects = lm/m2
Eye = nits = cd/m2

### Resources
#### FBOs
- `scene` R11 G11 B10
- `light` RG8, local light, sky light(indirect)
- `gbuffers` R32UI / RG32UI, semi/ full PBR
- `sceneAccumulation` same as `scene` but for taa accumulation
- `shadowColor` RGB565, stores transmitted rgb(premultiplied)

### Shader programs
Names listed here are final(iris facing) program names
- `setup10-12` build sky luts
- `prepare10a-d`, prepare sky values
- `prepare10_e`, prepare sky sh
- `deferred20`, shade pass
- `composite70` sunrays screen space
- `composite85` build luminance histogram
- `composite86` resolve luminance histogram
- `composite90`, tonemap, expose, srgb conversion (everything after should be non hdr and in srgb)
- `composite95`, debug program
- `final.csh` update last values

### Defines
`filename_ext` marks that the file has been included and exists in the file. The casing is exact one to one match with file name.

settings

### Personal Naming Conventions
- **Casing**
	- Constants, `UPPER_SNAKE_CASE`
	- Dynamic(uniforms, varyings, settings, etc), `PascalCase`
	- Local Variables, `camelCase`
- Out buffers = PascalCase
- Light level = [0, 1]
- Light Brightness = [0, ∞) adjusted for brightness
- "Light" with no context refers to directional light ie sun/moon light
- To avoid ambiguity we should avoid naming things with vague relation **especially** for objects. Examples:
(Object) `playerPosition` could be intepreted likely as "position of the player" or unlikely "player space position". (Non-Object)`worldPosition` could be intepreted likely as "the position in the world" or unlikely "position of the world"(this is the unlikely case as we cant *usually* move worlds but objects such as players are moveable)
  Instead we should name things like `posPlayer`, `posWorld` meaning "position in player (space)" and "position in world (space)".

### Comment Tags
- Crediting(usu. for specific person, not public domain info)
  - `CREDIT: someName (someLink)`
  - `ACKNOWLEDGEMENT: someName (someLink)` More important/significant than CREDIT
  - `ACKNOWLEDGED: someName (someLink)` same as `ACKNOWLEDGEMENT` but is acknowledge in front page
  - `SOURCE:` or `SOURCES:` refers to original source code
  - `ATTRIBUTE:` or `ATTRIBUTED:` means it requires legal attribution somewhere distinct
  - `LICENSE_REQUIRE_ACTION:` means i need to do something about the license
- `POINT` a weak "NOTICE"
- `TODO` to do
- `TODOMAYBE` maybe do
- `TODONOW` ongoing code
- `TODOLATER` to do in the foreseeable future
- `TODONOWBUTLATER` should do at the end of the session/feature.
- `TODOEVENTUALLY` should do eventually
- `NOTE` a note for readers, including oneself
- `NOTE_PERF` note relating to performance
- `PIN` likely will come back to, usually to edit/add features
- `CODE: xxx` a random code(literally button mash) 
- `REMOVE` to remove for some reason
- `CONFIGTODO` to add this config to user accessible settings.
- `AP_ISSUE` an issue/bug with aperture
- `TEMP` temporary
- `AI_HUMAN_REVIEWED_xxx` where xxx is 0-100%. This states its ai code but reviewed by a human where 100% is each line is reviewed and read by a human. 
- `SHOULD_CPU` should be implemented on cpu instead, but usually due to restrictions of Optifine pipeline which has limited cpu control, it is not possible.

### File Structure
    - `func` folder should contain **pipeline agnostic** code, meaning its pure glsl and not tied to any platform or pipeline. Name should follow function in file 1:1, if multiple functions exist then we can depart and use snake_case like normal.
    - `lib` folder usually contains functions relating to one category/field. Not required to be platform agnostic

### Shader Settings
As this shader is built to (hopefully, easily) support Aperture in the future. It leans more into Aperture than actual Iris. Settings that can be made into realtime will be `PascalCase` but non-realtime will still be `UPPER_SNAKE_CASE`. Note that a setting may have both casing as one is real time and other is not. For example: `ShadowsEnabled` and `SHADOWS_ENABLED` as it is still realtime, but if you reload it will recompile to optimize.