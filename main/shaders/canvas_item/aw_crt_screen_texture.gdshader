// https://godotshaders.com/shader/animal-well-inspired-crt-effect/

shader_type canvas_item;

uniform bool crt_enabled;

uniform float scanLineFac = 0.1;
uniform float scanLineWidth = 0.25;
uniform float nearestFac = 0.0;
uniform float linearFac = 1.3;
uniform bool abberation_enabled = true;
const highp float abberationFac = 0.001;

const vec2 RESOLUTION = vec2(320,180);

uniform sampler2D screen_texture_linear : hint_screen_texture, filter_linear;
uniform sampler2D screen_texture_nearest : hint_screen_texture, filter_nearest;

void fragment() {
	if(crt_enabled){
		float fy = fract(UV * RESOLUTION).y;
		float scanLine = 0.0;
		float chromaticStrength = abberation_enabled? 1.0 : 0.0;
		if(fy < scanLineWidth || fy > 1.0 - scanLineWidth){
			scanLine = scanLineFac;
		}
		
		vec4 screen_color = texture(screen_texture_linear, SCREEN_UV);
		
		screen_color = vec4(0,0,0,1);
		screen_color.r += texture(screen_texture_linear, UV - vec2(chromaticStrength * abberationFac, 0.0)).r;
		screen_color.b += texture(screen_texture_linear, UV + vec2(chromaticStrength * abberationFac, 0.0)).b;
		screen_color.g += texture(screen_texture_linear, UV).g;
		COLOR = mix(screen_color * linearFac, vec4(0,0,0,1), scanLine);

		COLOR += texture(screen_texture_nearest, UV) * nearestFac;
	}
	else{
		COLOR = texture(screen_texture_nearest,UV);
	}
}