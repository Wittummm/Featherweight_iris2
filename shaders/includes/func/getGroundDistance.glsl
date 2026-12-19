#ifndef getGroundDistance_glsl
#define getGroundDistance_glsl

float getGroundDistance(float rayHeight, float rayDirY, float groundHeight) {
    return max((groundHeight - rayHeight) / rayDirY, 0.0);
}

#endif