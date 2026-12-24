#ifndef debug_settings_glsl
#define debug_settings_glsl

#define _WhiteAlbedo Off // [Off On]

#define DebugEnabled Off // [Off On]
#define _DebugPassIndex 99999 // [99999 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 101] What index to visualize, 0-n

#define _ScreenEnabled Off // [Off On]
#define SPLIT 1
#define SLICE 2
#define _ScreenMode SPLIT // [SPLIT SLICE]
#define _DebugUIScale 2 // [0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2 2.1 2.2 2.3 2.4 2.5 2.6 2.7 2.8 2.9 3 3.1 3.2 3.3 3.4 3.5 3.6 3.7 3.8 3.9 4 4.1 4.2 4.3 4.4 4.5 4.6 4.7 4.8 4.9 5 5.1 5.2 5.3 5.4 5.5 5.6 5.7 5.8 5.9 6 6.1 6.2 6.3 6.4 6.5 6.6 6.7 6.8 6.9 7 7.1 7.2 7.3 7.4 7.5 7.6 7.7 7.8 7.9 8]

#define _DebugStats Off // [Off On]
#define _PrintFrameTime Off // [Off On]
#define _PrintNearFar Off // [Off On]
#define _PrintShadow Off // [Off On]
#define _PrintVision Off // [Off On]

#define Luminance 1
#define Illuminance 2
#define _PrintSunMoon None // [None Luminance Illuminance]

#define _DebugShadowCascadeIndex 0 // [0 1 2 3 4 5 6 7]
#define _ShowShadows Off // [Off On]
#define _ShowShadowCascades Off // [Off On]

#define SHOW_OFF -1
#define FULL 0
#define TOP_LEFT 1
#define TOP_RIGHT 2
#define BOTTOM_LEFT 3
#define BOTTOM_RIGHT 4
#define _ShowLightLevel SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowShadowMap SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowDepth SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowRoughness SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowReflectance SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowPorosity SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowEmission SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowNormals SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowAmbientOcclusion SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowHeight SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowShadowColor SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowCameraWeighing SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT]
#define _ShowSkyLUT SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT] Radiance LUT
#define _ShowSkyLUT2 SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT] Coefficient LUT
#define _ShowSkyLUT3 SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT] Solar LUT
#define _ShowSceneAccumulation SHOW_OFF // [SHOW_OFF FULL TOP_LEFT TOP_RIGHT BOTTOM_LEFT BOTTOM_RIGHT] 

#define _ZSlider 0 // [0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1] Slider for 3d textures

#define _DeferredEnabled
#define _TonemapEnabled
#ifdef _DeferredEnabled
#endif
#ifdef _TonemapEnabled
#endif

#endif