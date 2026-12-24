shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec4 base_color : source_color = vec4(0.72, 0.08, 0.08, 1.0); // Crimson armour
uniform vec4 shadow_color : source_color = vec4(0.22, 0.03, 0.05, 1.0);
uniform vec4 rim_color : source_color = vec4(0.35, 0.85, 1.0, 1.0);
uniform float metallic_shine : hint_range(0.0, 1.0) = 0.75;
uniform float rim_power : hint_range(1.0, 8.0) = 3.5;
uniform float rim_strength : hint_range(0.0, 2.0) = 0.65;

void fragment() {
	ALBEDO = base_color.rgb;
	METALLIC = metallic_shine;
	ROUGHNESS = 0.25;
}

void light() {
	// Quantize lighting into 3 crisp cel bands
	float ndotl = dot(NORMAL, LIGHT);
	float cel = smoothstep(-0.05, 0.02, ndotl) * 0.65 + smoothstep(0.45, 0.52, ndotl) * 0.35;
	vec3 lit_color = mix(shadow_color.rgb, ALBEDO, cel);

	// Sharp comic-style specular highlight
	vec3 half_vec = normalize(VIEW + LIGHT);
	float spec = pow(max(dot(NORMAL, half_vec), 0.0), 36.0);
	float spec_band = smoothstep(0.45, 0.55, spec) * metallic_shine;

	// Fresnel rim light to pop silhouette against sky/canyons
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	vec3 rim = rim_color.rgb * fresnel * rim_strength * max(ndotl + 0.3, 0.0);

	DIFFUSE_LIGHT += (lit_color * LIGHT_COLOR * ATTENUATION) + rim;
	SPECULAR_LIGHT += vec3(spec_band) * LIGHT_COLOR * ATTENUATION;
}
