shader_type canvas_item;
render_mode blend_sub; // Subtracts this sprite's values from the canvas underneath it

uniform vec4 darkness_color: source_color;

void fragment() {
    // Fetch the texture of the light sprite
    vec4 tex_color = texture(TEXTURE, UV);
    
    // OUTPUT WHITE: Subtracting 1.0 (white) creates transparency (a hole)
    // The alpha channel ensures the hole matches the exact shape of your sprite
    COLOR = vec4(1.0, 1.0, 1.0, tex_color.a);
	
	//COLOR = vec4(
		//shadow_color.r - tex_color.r, 
		//shadow_color.g - tex_color.g, 
		//shadow_color.b - tex_color.b, 
		//shadow_color.a - tex_color.a
	//);
}
