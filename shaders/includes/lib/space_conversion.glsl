#ifndef space_conversion_glsl
#define space_conversion_glsl

// World <-> View
vec3 viewToWorld(vec3 p) {
    return mul(gbufferModelViewInverse, vec4(p, 1.0)).xyz + cameraPosition;
}
vec3 worldToView(vec3 p) {
    return mul(gbufferModelView, vec4(p - cameraPosition, 1.0)).xyz;
}
vec3 viewToWorldDir(vec3 p) {
    return mul(mat3(gbufferModelViewInverse), p);
}
vec3 worldToViewDir(vec3 p) {
    return mul(mat3(gbufferModelView), p);
}

// World <-> Camera(Player space), no direction as is world space directions
vec3 worldToCamera(vec3 p) {
	return p - cameraPosition;
}
vec3 cameraToWorld(vec3 p) {
	return p + cameraPosition;
}

vec3 viewToCamera(vec3 p) {
    return mul(gbufferModelViewInverse, vec4(p, 1.0)).xyz;
}
vec3 cameraToView(vec3 p) {
    return mul(gbufferModelView, vec4(p, 1.0)).xyz;
}

#endif