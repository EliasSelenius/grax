
#include "../grax/shaders/common.glsl"

layout (local_size_x = 16, local_size_y = 16, local_size_z = 1) in;

layout (binding=0)          uniform sampler2D u_src_texture;
layout (binding=0, rgba16f) uniform writeonly image2D u_dst_image;

uniform int u_downsample;
uniform vec2 u_sample_spread = vec2(1.0);

vec4 dualkawase_downsample(sampler2D tex, vec2 uv) {
    vec2 p = vec2(1.0, -1.0);
    vec2 hp = 0.5 / textureSize(tex, 0) * u_sample_spread;

    vec4 sum = vec4(0.0);
    sum += texture(tex, uv) * 4.0;
    sum += texture(tex, uv + p.xx*hp);
    sum += texture(tex, uv + p.xy*hp);
    sum += texture(tex, uv + p.yx*hp);
    sum += texture(tex, uv + p.yy*hp);
    return sum * 0.125;
}

vec4 dualkawase_upsample(sampler2D tex, vec2 uv) {
    vec2 hp = 0.5 / textureSize(tex, 0) * u_sample_spread;

    vec4 sum = vec4(0.0);
    sum += texture(tex, uv + vec2(-2,  0)*hp);
    sum += texture(tex, uv + vec2(-1,  1)*hp) * 2.0;
    sum += texture(tex, uv + vec2( 0,  2)*hp);
    sum += texture(tex, uv + vec2( 1,  1)*hp) * 2.0;
    sum += texture(tex, uv + vec2( 2,  0)*hp);
    sum += texture(tex, uv + vec2( 1, -1)*hp) * 2.0;
    sum += texture(tex, uv + vec2( 0, -2)*hp);
    sum += texture(tex, uv + vec2(-1, -1)*hp) * 2.0;
    return sum / 12.0;
}

#ifdef Compute
void main() {
    ivec2 dst_coord = ivec2(gl_GlobalInvocationID.xy);
    ivec2 dst_size = imageSize(u_dst_image);

    if (any(greaterThanEqual(dst_coord, dst_size))) return;

    vec2 uv = (vec2(dst_coord) + 0.5) / vec2(dst_size);

    vec4 out_value;
    if (u_downsample == 0) {
        out_value = dualkawase_upsample(u_src_texture, uv);
    } else {
        out_value = dualkawase_downsample(u_src_texture, uv);
    }

    imageStore(u_dst_image, dst_coord, out_value);
}
#endif

