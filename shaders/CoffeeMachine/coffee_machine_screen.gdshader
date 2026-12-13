shader_type spatial;
render_mode unshaded;

uniform sampler2D tex : source_color;
// Above 1 zooms in on the logo in the middle of the icon.
uniform float zoom = 1.4;

void fragment() {
	// Throw away everything outside the circle.
	if (distance(UV, vec2(0.5)) > 0.5) {
		discard;
	}
	vec2 uv = (UV - vec2(0.5)) / zoom + vec2(0.5);
	ALBEDO = texture(tex, uv).rgb;
}
