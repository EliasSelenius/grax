
#include "../grax/shaders/prelude.glsl"
#include "../grax/shaders/app.glsl"
#include "../grax/shaders/common.glsl"

struct UI_Widget {
    vec4 color;
    vec4 border_color;
    vec4 rect;
    vec4 cliprect;
    float rot;
    float roundness;  // [0..1] round corners
    float smoothness; // smooth color gradient from center to edge of rect/ellipse. Negative values reverses the color
    float border;
    // uint sprite_id;
};

layout (std430) readonly buffer UI_Widgets {
    UI_Widget widgets[];
};

#define IO_Data FragData {\
    vec2 uv;\
    vec4 vertex_tint;\
    vec2 pos;\
    flat UI_Widget widget;\
}\

uniform vec2  u_cam_pos = vec2(0.0);
uniform vec2  u_cam_scale = vec2(1.0);
uniform float u_cam_rot = 0;
uniform sampler2D u_texture;

uniform float u_roundness = 0.0;
uniform float u_border = 0.01;


#ifdef VertexShader /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
layout (location = 0) in vec2 a_Pos;
layout (location = 1) in vec2 a_Uv;
layout (location = 2) in vec4 a_Tint;

out IO_Data vs_output;

out gl_PerVertex {
    vec4 gl_Position;
    float gl_ClipDistance[];
};

void main() {
    uint instance_id = uint(gl_BaseInstanceARB) + uint(gl_InstanceID);
    UI_Widget widget = widgets[instance_id];

    vs_output.widget       = widget;
    vs_output.uv           = a_Uv;
    vs_output.vertex_tint  = a_Tint;

    int vertex_id = gl_VertexID % 4;

    vec2 arcndc = widget.rect.xy + a_Pos * widget.rect.zw;
    vs_output.pos = arcndc;

    mat3 camview = create_mat3_inv(u_cam_pos, u_cam_rot, u_cam_scale);
    vec3 v = vec3(arcndc, 1) * camview * vec3(Aspect, 1.0, 1.0);
    gl_Position = vec4(v.xy, 0.0, 1.0);

    gl_ClipDistance[0] = -sd_rect(widget.cliprect.xy - arcndc, widget.cliprect.zw);
}
#endif



#ifdef FragmentShader ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
in IO_Data fs_input;
out vec4 FragColor;

void main() {
    vec2 screen_uv = (vec2(gl_FragCoord.xy) + 0.5) / ViewportSize;
    vec2 arcndc = (gl_FragCoord.xy + 0.5) / Height;
    float px = 2.0 / Height;


    // float c = texture(u_texture, fs_input.uv).r;
    // float aaf = fwidth(c); // |dc/dx| + |dc/dy|
    // float alpha = smoothstep(0.5 - aaf, 0.5 + aaf, c);
    // FragColor = vec4(fs_input.tint.rgb, alpha);

    UI_Widget widget = fs_input.widget;
    vec2 pos = fs_input.pos;

    vec2 wipos  = widget.rect.xy;
    vec2 wisize = widget.rect.zw;
    float r = clamp(widget.roundness, 0,1) * min_axis(wisize);
    vec2 size = max(vec2(0.0), wisize - r);
    float d = sd_rect(pos - wipos, size/2.0) - r*0.5;


    // float alpha = d <= 0 ? 1.0 : 0.0;
    // float alpha = fract(d*60.0);

    float e = 0*px;
    float alpha = smoothstep(0.0, e, -d);
    vec4 mask = vec4(vec3(1.0), alpha);


    vec4 color_tex = texture(u_texture, fs_input.uv);
    vec4 color = color_tex * widget.color;

    // vec4 border_tint = widget.border_tint;
    // vec4 border_color = vec4(mix(color.rgb, border_tint.rgb, border_tint.a), color.a);
    vec4 border_color = widget.border_color;

    float border_edge = 0*px;
    float a = smoothstep(-border_edge, border_edge, d + widget.border);
    color = mix(color, border_color, a);

    // if (d + u_border > 0.0) {
    //     FragColor = mask * vertex_tint * border_color;
    // }

    vec4 vertex_tint = fs_input.vertex_tint;
    FragColor = mask * vertex_tint * color;

}
#endif

