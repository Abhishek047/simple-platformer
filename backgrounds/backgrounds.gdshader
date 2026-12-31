shader_type canvas_item;

uniform vec2 player_position = vec2(160.0, 80.0);
uniform float near_distance = 40.0;
uniform float far_distance = 160.0;

uniform float near_brightness : hint_range(0.0, 1.0) = 0.75;
uniform float far_brightness : hint_range(0.0, 1.0) = 0.20;

uniform float near_saturation : hint_range(0.0, 1.0) = 0.80;
uniform float far_saturation : hint_range(0.0, 1.0) = 0.25;

uniform vec4 darkness_color : source_color = vec4(0.07, 0.06, 0.16, 1.0);

void fragment() {
	vec4 color = COLOR;
	float dist = distance(FRAGCOORD.xy, player_position);
	
	float factor = smoothstep(near_distance, far_distance, dist);
	
	float brightness = mix(near_brightness, far_brightness, factor);
	float saturation = mix(near_saturation, far_saturation, factor);
	
	float gray = dot(color.rgb, vec3(0.299, 0.587, 0.114));
	
	color.rgb = mix(vec3(gray), color.rgb, saturation);
	
	color.rgb *= brightness;
	
	color.rgb = mix(color.rgb, darkness_color.rgb, factor * 0.35);
	COLOR = color;
}