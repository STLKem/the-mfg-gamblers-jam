shader_type spatial;
render_mode blend_mix, depth_draw_opaque, depth_test_default, cull_back, diffuse_lambert, specular_schlick_ggx;

// same look as ShaderMain plus a window cut into the ingredient tube so the liquid inside shows.
uniform sampler2D Color : source_color, filter_nearest;
uniform sampler2D Data : source_color, filter_nearest;
uniform float FloatParameter = 4.0;

// Tube window
uniform vec3 tube_base = vec3(1.751, 1.725, -0.135); // centre of the tube floor
uniform float tube_radius = 0.17;                    // anything nearer the axis than this counts as tube wall
uniform float window_bottom = 0.012;                 // window start, above the tube floor
uniform float window_top = 0.285;                    // window end, above the tube floor
uniform vec2 window_dir = vec2(-0.83, 0.56);         // direction (x, z) the window faces
uniform float window_half_angle = 1.4;               // radians either side of window_dir

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 from_axis = world_pos.xz - tube_base.xz;
	float height = world_pos.y - tube_base.y;
	if (length(from_axis) < tube_radius && height > window_bottom && height < window_top) {
		if (dot(normalize(from_axis), normalize(window_dir)) > cos(window_half_angle)) {
			discard;
		}
	}

	vec4 color = texture(Color, UV);
	vec4 data = texture(Data, UV);
	ALBEDO = color.rgb;
	METALLIC = data.r;
	ROUGHNESS = clamp(data.g + 0.3, 0.0, 1.0);
	EMISSION = vec3(color.r * data.b * FloatParameter);
}
