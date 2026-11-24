
#include "../grax/shaders/app.glsl"
#include "../grax/shaders/common.glsl"

#ifndef CAM_IMPL
#define CAM_IMPL

layout (std140) uniform Camera {
    mat4 view;
    mat4 projection;
    vec4 sun_dir;
    vec4 sun_radiance;
} camera;

// LightRay get_sun_lightray() {
    
// }

vec3 camera_ray(vec2 ndc) {

    // TODO: ...
    float fov = 90.0 * deg2rad;
    float near_plane = 0.1; // It does not matter what the near plane value is, p gets normalized

    float half_near_plane_height = near_plane / tan(Half_Pi - fov / 2.0);
    float half_near_plane_width = half_near_plane_height * (Width / Height);
    vec2 near_plane_size = vec2(half_near_plane_width, half_near_plane_height);

    vec3 p = vec3(ndc * near_plane_size, -near_plane);
    // return noz(p) * mat3(camera.view);
    return inverse(mat3(camera.view)) * noz(p);
}

// Possible optimization: https://iquilezles.org/articles/raypolys/
float get_fragdepth_from_view_space_point(vec3 view_point) {
    vec4 clip_pos = camera.projection * vec4(view_point, 1.0);
    vec3 clip = clip_pos.xyz / clip_pos.w;
    return (clip.z + 1.0) * 0.5;
}

float get_fragdepth_from_world_space_point(vec3 world_point) {
    vec3 view_point = (camera.view * vec4(world_point, 1.0)).xyz;
    return get_fragdepth_from_view_space_point(view_point);
}


#endif