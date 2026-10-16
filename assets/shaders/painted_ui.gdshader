shader_type canvas_item;
render_mode unshaded;
uniform sampler2D art : source_color, filter_linear_mipmap;
varying vec4 ink_modulate;
void vertex() { ink_modulate = COLOR; }
void fragment() { COLOR = texture(art, UV) * ink_modulate; }
