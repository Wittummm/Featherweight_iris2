/* Sources:
[1] https://www.elopezr.com/temporal-aa-and-the-quest-for-the-holy-trail/ TAA Basics
[2] https://alextardif.com/TAA.html TAA Details
[3] https://developer.download.nvidia.com/gameworks/events/GDC2016/msalvi_temporal_supersampling.pdf Variance clipping
*/
#include "/includes/shared/version.glsl"
layout (local_size_x = 16, local_size_y = 16) in;

#include "/includes/settings/pbr.glsl"
#include "/includes/settings/taa.glsl"
#include "/includes/func/depthToPosView.glsl"
#include "/includes/lib/space_conversion.glsl"

layout (SCENE_FORMAT) uniform image2D sceneImg;

// todo: put in separate file
// ATTRIBUTION: Below is Licensed as MIT, as taken from https://github.com/playdeadgames/temporal/blob/master/Assets/Shaders/TemporalReprojection.shader
vec3 RGBToYCC(vec3 c) {
    return vec3(
        c.x/4.0 + c.y/2.0 + c.z/4.0,
        c.x/2.0 - c.z/2.0,
        -c.x/4.0 + c.y/2.0 - c.z/4.0
    );
}

vec3 YCCToRGB(vec3 c) {
    return vec3(
            c.x + c.y - c.z,
            c.x + c.z,
            c.x - c.y - c.z
    );
}

vec3 clipAABB(vec3 aabb_min, vec3 aabb_max, vec3 q) { // p is current, q is last color
    // note: only clips towards aabb center (but fast!)
    vec3 p_clip = 0.5 * (aabb_max + aabb_min);
    vec3 e_clip = 0.5 * (aabb_max - aabb_min) + EPSILON;

    vec3 v_clip = q - p_clip;
    vec3 v_unit = v_clip.xyz / e_clip;
    vec3 a_unit = abs(v_unit);
    float ma_unit = max(a_unit.x, max(a_unit.y, a_unit.z));

    if (ma_unit > 1.0) {
        return p_clip + v_clip / ma_unit;
    } else {
        return q;
    }
}
// END OF MIT LICENSE //
void main() {
    ivec2 pixelPos = ivec2(gl_GlobalInvocationID.xy);
    if (any(greaterThanEqual(pixelPos, ivec2(screenSize)))) return;
    vec3 color = readScene(loadSceneTex(pixelPos).rgb);

    // Reprojection. [1]
    vec2 uv = (pixelPos + 0.5) * oneOverScreenSize;
    float depth = loadDepthTex(pixelPos).r;
    vec3 posView = depthToPosView(uv, depth);
    vec3 posCamera = viewToCamera(posView);

    vec3 cameraDelta = (depth*2.0 - 1.0 > MC_HAND_DEPTH) ? cameraPosition - previousCameraPosition : -gbufferModelViewInverse[3].xyz;
    // cameraDelta *= float(depth*2.0 - 1.0 > MC_HAND_DEPTH); // Dont apply camera movement to hand as it sticks to camera

    vec3 lastPosView = mul(gbufferPreviousModelView, vec4(posCamera + cameraDelta, 1.0)).xyz;
    vec4 lastPosClip = mul(gbufferPreviousProjection, vec4(lastPosView, 1));
    vec3 lastPosNDC = lastPosClip.xyz/lastPosClip.w;
    vec3 lastPosScreen = lastPosNDC*0.5 + 0.5;
    vec2 lastUV = lastPosScreen.xy;

    bool inBounds = lastPosClip.w > 0.0 && lastUV == clamp(lastUV, vec2(0), vec2(1));
    // Neighborhood. [2]
    vec3 minColor = vec3(99999999), maxColor = vec3(-99999999);
    vec3 m1 = vec3(0), m2 = vec3(0);

    for(int x = -1; x <= 1; ++x)
    {
        for(int y = -1; y <= 1; ++y)
        {
            vec3 neighbor = (x == 0 && y == 0) ? RGBToYCC(color) : RGBToYCC(readScene(loadSceneTex(pixelPos + ivec2(x, y))));
            // Color 
            minColor = min(minColor, neighbor);
            maxColor = max(maxColor, neighbor);

            // Variance
            m1 += neighbor;
            m2 += neighbor * neighbor;
        }
    }

    const float oneDividedBySampleCount = 1.0 / 9.0; // 9 cuz 9 taps search
    const float gamma = 1.0;
    vec3 mu = m1 * oneDividedBySampleCount;
    vec3 sigma = sqrt(abs((m2 * oneDividedBySampleCount) - mu*mu));
    vec3 minClip = mu - gamma * sigma;
    vec3 maxClip = mu + gamma * sigma;
    ///
    vec3 lastColor = RGBToYCC(readScene(sampleSceneAccumTex(lastUV).rgb)); // Using YCoCg makes it less smearing, cuz better AABB
    lastColor = clipAABB(minClip, maxClip, lastColor); // Variance Clipping
    lastColor = clamp(lastColor, minColor, maxColor); // Color clamping    
    lastColor = YCCToRGB(lastColor);

    float alpha = inBounds ? AccumulationBlend : 1.0;
    color = lerp(lastColor, color, alpha);

    imageStore(sceneImg, pixelPos, vec4(writeScene(color), 1.0)); // Write to scene, then defer writing to last scene in next pass cuz cannot read/write same fbo with differing pixels
}
