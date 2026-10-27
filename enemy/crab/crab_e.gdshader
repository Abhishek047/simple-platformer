shader_type canvas_item;
uniform float tint_strength : hint_range(0.0, 1.0) = 0.0;


void fragment() {
	vec4 current_color = texture(TEXTURE, UV);
	vec4 tinted_color = vec4(current_color.r * 1.5, current_color.g * 0.8, current_color.b * 0.8, current_color.a);

    COLOR = mix(current_color, tinted_color, tint_strength);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
