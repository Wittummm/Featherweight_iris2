// SOURCES: @romainguy https://youtu.be/gbeN4lcjJDA?t=1083&si=wuaJR32YM5JbB1QB

vec3 aces_unreal(vec3 x) {
    // sRGB baked in! don't convert again
    return x / (x + 0.155) * 1.019;
}