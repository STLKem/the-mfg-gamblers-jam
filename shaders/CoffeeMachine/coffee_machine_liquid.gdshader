shader_type spatial;
render_mode cull_disabled, shadows_disabled;

// Layered liquid for the ingredient tube
// Based on this baller article by niceOnline: https://godotshaders.com/shader/liquid-in-mesh/

group_uniforms SetByScript;
uniform int layer_count = 0;
uniform vec4 layer_colors[4] : source_color;
uniform float fill_layers = 0.0;

group_uniforms Shape;
uniform float layer_height = 0.07;
uniform float tube_height = 0.28;

group_uniforms Visuals;
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float foam_line = 0.008;      // thickness of the foam band under the surface
uniform float foam_strength : hint_range(0.0, 1.0, 0.01) = 0.6;
uniform float boundary_blend = 0.004; // how softly one liquid meets the next
uniform float wave_intensity = 0.006;
uniform float wave_scale = 4.0;
uniform float wave_speed = 0.15;
uniform float glow : hint_range(0.0, 2.0, 0.01) = 0.25;
uniform sampler2D waves_noise;

varying vec3 pos;

void vertex() {
	pos = VERTEX;
}

void fragment() {
	// height above tube floor
	float height = pos.y + tube_height * 0.5;

	// Liquid line: fill amount plus waves
	float wave_noise_1 = texture(waves_noise, pos.xz * wave_scale + TIME * wave_speed * vec2(1.0, 1.0)).r;
	float wave_noise_2 = texture(waves_noise, pos.xz * wave_scale - TIME * wave_speed * vec2(1.0, 1.0)).g;
	float wave = wave_intensity * (wave_noise_1 - 0.5 + wave_noise_2 - 0.5);
	float liquid_line = fill_layers * layer_height + wave * smoothstep(0.0, 0.3, fill_layers);
	if (layer_count == 0 || height > liquid_line) discard; // Nothing above the liquid line

	// ehich liquid this height/layer belongs to
	float layer_pos = (height + wave * 0.5) / layer_height;
	int index = clamp(int(floor(layer_pos)), 0, layer_count - 1);
	vec3 color = layer_colors[index].rgb;
	if (index + 1 < layer_count) {
		float to_next = smoothstep(1.0 - boundary_blend / layer_height, 1.0, fract(layer_pos));
		color = mix(color, layer_colors[index + 1].rgb, to_next * 0.5);
	}

	if (FRONT_FACING) {
		float foam = smoothstep(liquid_line - foam_line, liquid_line, height);
		ALBEDO = mix(color, foam_color.rgb, foam * foam_strength);
	} else {
		// bein a lil cheeky with it innit
		int top = clamp(int(ceil(fill_layers)) - 1, 0, layer_count - 1);
		ALBEDO = mix(layer_colors[top].rgb, foam_color.rgb, foam_strength * 0.5);
		NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	}
	ROUGHNESS = 0.3;
	// Give off light so the shit's no pitch black
	EMISSION = ALBEDO * glow;
}
