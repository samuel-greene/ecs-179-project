shader_type canvas_item;

uniform vec4 overlay_color : source_color = vec4(0.0, 0.0, 0.0, 0.65);
uniform vec4 highlight_rects[8];
uniform int highlight_count = 0;
uniform vec2 overlay_size = vec2(1280.0, 769.0);

void fragment() {
    vec2 pixel = UV * overlay_size;

    bool inside_highlight = false;

    for (int i = 0; i < highlight_count; i++) {
        vec4 rect = highlight_rects[i];

        if (
            pixel.x >= rect.x &&
            pixel.x <= rect.z &&
            pixel.y >= rect.y &&
            pixel.y <= rect.w
        ) {
            inside_highlight = true;
        }
    }

    if (inside_highlight) {
        COLOR = vec4(0.0);
    } else {
        COLOR = overlay_color;
    }
}