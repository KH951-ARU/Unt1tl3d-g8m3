shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

uniform vec4 beam_color : source_color = vec4(1.0, 0.85, 0.15, 1.0);
uniform float emission_strength : hint_range(0.0, 10.0) = 3.5;
uniform float fade_exponent : hint_range(0.5, 5.0) = 2.2;
uniform float edge_softness : hint_range(0.5, 4.0) = 1.6;
uniform float scroll_speed : hint_range(0.0, 5.0) = 1.2;

void fragment() {
	// Godot's CylinderMesh side UVs run from V = 0.0 (top) to V = 1.0 (bottom)
	float vertical_fade = pow(clamp(UV.y, 0.0, 1.0), fade_exponent);

	// Soften the left/right edges of the cylinder using view-space Fresnel
	float fresnel = pow(abs(dot(NORMAL, VIEW)), edge_softness);

	// Subtle upward energy shimmer
	float shimmer = 0.85 + 0.15 * sin((UV.y * 18.0) + (TIME * scroll_speed * 6.0));

	float alpha = vertical_fade * fresnel * shimmer * beam_color.a;

	ALBEDO = beam_color.rgb * emission_strength;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
